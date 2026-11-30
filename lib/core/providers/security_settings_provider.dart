import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:servicebook/core/api/security_settings_api.dart';
import 'package:servicebook/core/models/security_settings_model.dart';

final securitySettingsProvider = StateNotifierProvider<SecuritySettingsNotifier, AsyncValue<SecuritySettings?>>(
  (ref) => SecuritySettingsNotifier(ref.read(securitySettingsApiProvider)),
);

class SecuritySettingsNotifier extends StateNotifier<AsyncValue<SecuritySettings?>> {
  final SecuritySettingsApi _api;

  SecuritySettingsNotifier(this._api) : super(const AsyncValue.data(null));

  Future<void> fetchSettings() async {
    state = const AsyncValue.loading();
    try {
      final data = await _api.fetchSettings();
      if (data != null) {
        state = AsyncValue.data(SecuritySettings.fromJson(data));
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> _updateField(String key, dynamic value) async {
    try {
      await _api.updateSettings({key: value});
      await fetchSettings();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Future<void> updateBiometric(bool enabled) =>
  //     _updateField('biometric_enabled', enabled);

  Future<void> updateTwoFactor(bool enabled) =>
      _updateField('two_factor_enabled', enabled);

  Future<void> updateSmsVerification(bool enabled) =>
      _updateField('sms_verification_enabled', enabled);

  Future<void> updateEmailVerification(bool enabled) =>
      _updateField('email_verification_enabled', enabled);

  Future<void> updateHideOrderHistory(bool enabled) =>
      _updateField('hide_order_history', enabled);

  Future<void> updateDataSharing(bool enabled) =>
      _updateField('data_sharing_enabled', enabled);

  Future<void> updateLocationServices(bool enabled) =>
      _updateField('location_services_enabled', enabled);

  Future<void> setAppLockPin(String hashedPin) async {
    try {
      await _api.setAppLockPin(hashedPin);
      await fetchSettings();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeAppLockPin() async {
    try {
      await _api.removeAppLockPin();
      await fetchSettings();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleAppLock(bool enabled) async {
    try {
      await _api.toggleAppLock(enabled);
      await fetchSettings();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deactivateAccount() async {
    try {
      await _api.deactivateAccount();
      await fetchSettings();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> changePassword(String newPassword) async {
    try {
      await _api.changePassword(newPassword);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
