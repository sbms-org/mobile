import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final securitySettingsApiProvider = Provider<SecuritySettingsApi>(
  (ref) => SecuritySettingsApi(Supabase.instance.client),
);

class SecuritySettingsApi {
  final SupabaseClient _supabase;

  SecuritySettingsApi(this._supabase);

  Future<Map<String, dynamic>?> fetchSettings() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final data = await _supabase
        .from('profiles')
        .select('''
          two_factor_enabled,
          sms_verification_enabled,
          email_verification_enabled,
          hide_order_history,
          data_sharing_enabled,
          location_services_enabled,
          app_lock_pin,
          app_lock_enabled,
          app_lock_set_at,
          is_active
        ''')
        .eq('id', user.id)
        .maybeSingle();
    return data;
  }

  Future<void> updateSettings(Map<String, dynamic> updates) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw 'Not authenticated';

    await _supabase
        .from('profiles')
        .update({
          ...updates,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', user.id);
  }

  Future<void> setAppLockPin(String hashedPin) async {
    await updateSettings({
      'app_lock_pin': hashedPin,
      'app_lock_enabled': true,
      'app_lock_set_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> removeAppLockPin() async {
    await updateSettings({
      'app_lock_pin': null,
      'app_lock_enabled': false,
      'app_lock_set_at': null,
    });
  }

  Future<void> toggleAppLock(bool enabled) async {
    await updateSettings({'app_lock_enabled': enabled});
  }

  Future<void> deactivateAccount() async {
    await updateSettings({'is_active': false});
  }

  Future<void> changePassword(String newPassword) async {
    await _supabase.auth.updateUser(UserAttributes(password: newPassword));
  }
}
