import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/profile_model.dart';
import '../constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';

class ProfileNotifier extends StateNotifier<AsyncValue<Profile?>> {
  final SupabaseClient _supabase;

  ProfileNotifier(this._supabase) : super(const AsyncValue.loading()) {
    Future.microtask(() => _init());
  }

  void _init() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.initialSession) {
        fetchProfile();
      } else if (event == AuthChangeEvent.signedOut) {
        state = const AsyncValue.data(null);
      }
    });

    if (_supabase.auth.currentSession != null) {
      fetchProfile();
    } else {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> fetchProfile({bool silent = false}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }

    if (!silent) {
      state = const AsyncValue.loading();
    }
    try {
      final profileData = await _supabase
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();

      if (profileData != null) {
        final role = profileData['role'] as String?;
        Seller? pharmacy;

        if (role == AppConstants.sellerRole) {
          final sellerData = await _supabase
              .from('sellers')
              .select('*')
              .eq('user_id', user.id)
              .maybeSingle();

          if (sellerData != null) {
            pharmacy = Seller.fromJson(sellerData);
          }
        }

        final profile = Profile.fromJson(
          profileData,
        ).copyWith(pharmacy: pharmacy);
        state = AsyncValue.data(profile);
      } else {
        // AUTO-FIX: Create profile record if missing for authenticated user
        final newProfile = {
          'id': user.id,
          'email': user.email ?? '',
          'role': AppConstants.customerRole,
          'created_at': DateTime.now().toIso8601String(),
        };
        await _supabase.from('profiles').insert(newProfile);

        state = AsyncValue.data(
          Profile(
            id: user.id,
            email: user.email ?? '',
            role: AppConstants.customerRole,
          ),
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profilePictureUrl,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final previousState = state;

    try {
      final updates = {
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
        if (profilePictureUrl != null) 'profile_picture_url': profilePictureUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('profiles').update(updates).eq('id', user.id);
      await fetchProfile(silent: true);
    } catch (e, st) {
      state = previousState;
      AppLogger.e('Error updating profile', e, st);
    }
  }

  Future<String?> uploadProfilePicture(String filePath, {List<int>? bytes}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final fileExt = filePath.split('.').last;
      final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final path = 'profiles/${user.id}/$fileName';

      AppLogger.i('Uploading profile picture to storage path: $path');

      if (bytes != null) {
        await _supabase.storage.from('profiles').uploadBinary(path, Uint8List.fromList(bytes));
      } else {
        final file = File(filePath);
        await _supabase.storage.from('profiles').upload(path, file);
      }

      final url = _supabase.storage.from('profiles').getPublicUrl(path);
      AppLogger.i('Profile picture URL: $url');
      await updateProfile(profilePictureUrl: url);
      return url;
    } catch (e) {
      AppLogger.e('Error uploading profile picture: $e');
      rethrow;
    }
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<Profile?>>((ref) {
      return ProfileNotifier(Supabase.instance.client);
    });
