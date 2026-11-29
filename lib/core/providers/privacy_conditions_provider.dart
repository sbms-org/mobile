import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PrivacyConditionsStatus {
  final bool accepted;
  final DateTime? acceptedAt;
  const PrivacyConditionsStatus({this.accepted = false, this.acceptedAt});
}

final privacyConditionsProvider = StateNotifierProvider<PrivacyConditionsNotifier, AsyncValue<PrivacyConditionsStatus>>((ref) {
  return PrivacyConditionsNotifier(Supabase.instance.client);
});

class PrivacyConditionsNotifier extends StateNotifier<AsyncValue<PrivacyConditionsStatus>> {
  final SupabaseClient _supabase;

  PrivacyConditionsNotifier(this._supabase) : super(const AsyncValue.data(PrivacyConditionsStatus()));

  Future<void> checkStatus() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      state = const AsyncValue.data(PrivacyConditionsStatus());
      return;
    }
    state = const AsyncValue.loading();
    try {
      final data = await _supabase
          .from('profiles')
          .select('privacy_conditions, privacy_conditions_accepted_at')
          .eq('id', user.id)
          .maybeSingle();
      final accepted = data?['privacy_conditions'] as bool? ?? false;
      DateTime? acceptedAt;
      if (data?['privacy_conditions_accepted_at'] != null) {
        acceptedAt = DateTime.parse(data!['privacy_conditions_accepted_at'] as String);
      }
      state = AsyncValue.data(PrivacyConditionsStatus(accepted: accepted, acceptedAt: acceptedAt));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> accept() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await _supabase.from('profiles').update({
        'privacy_conditions': true,
        'privacy_conditions_accepted_at': now,
      }).eq('id', user.id);
      state = AsyncValue.data(PrivacyConditionsStatus(accepted: true, acceptedAt: DateTime.now().toUtc()));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
