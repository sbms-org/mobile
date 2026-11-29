import 'dart:io' show File;
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

final profileApiProvider = Provider<ProfileApi>(
  (ref) => ProfileApi(Supabase.instance.client),
);

class ProfileApi {
  final SupabaseClient _supabase;

  ProfileApi(this._supabase);

  /// Fetch current user's profile
  Future<Map<String, dynamic>?> fetchProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final data = await _supabase
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update user's profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> updates) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final data = await _supabase
          .from('profiles')
          .update({
            ...updates,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id)
          .select()
          .single();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Upload and update profile picture
  Future<String> uploadProfilePicture(String filePath, {Uint8List? bytes}) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final fileExt = filePath.split('.').last;
      final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final path = 'profiles/${user.id}/$fileName';

      AppLogger.i('Uploading profile picture to: $path');

      // 1. Upload to storage
      if (bytes != null) {
        await _supabase.storage.from('profiles').uploadBinary(path, bytes);
      } else {
        await _supabase.storage.from('profiles').upload(path, File(filePath));
      }

      // 2. Get public URL
      final url = _supabase.storage.from('profiles').getPublicUrl(path);
      AppLogger.i('Profile picture public URL: $url');

      // 3. Update profile
      await updateProfile({'profile_picture_url': url});

      return url;
    } catch (e) {
      AppLogger.e('Error uploading profile picture', e);
      throw _handleError(e);
    }
  }

  /// Save FCM token
  Future<void> saveFcmToken(String token) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase
          .from('profiles')
          .update({'fcm_token': token})
          .eq('id', user.id);
    } catch (e) {
      // Non-critical failure
    }
  }

  String _handleError(Object e) {
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
