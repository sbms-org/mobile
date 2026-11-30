import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:servicebook/core/api/security_settings_api.dart';
import 'package:servicebook/core/models/security_settings_model.dart';

enum AppLockStatus { locked, unlocked, lockout }

class AppLockState {
  final AppLockStatus status;
  final int failedAttempts;
  final DateTime? lockoutUntil;

  const AppLockState({
    this.status = AppLockStatus.locked,
    this.failedAttempts = 0,
    this.lockoutUntil,
  });

  AppLockState copyWith({
    AppLockStatus? status,
    int? failedAttempts,
    DateTime? lockoutUntil,
  }) {
    return AppLockState(
      status: status ?? this.status,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockoutUntil: lockoutUntil ?? this.lockoutUntil,
    );
  }
}

final appLockProvider = StateNotifierProvider<AppLockNotifier, AppLockState>((ref) {
  return AppLockNotifier(ref.read(securitySettingsApiProvider));
});

class AppLockNotifier extends StateNotifier<AppLockState> {
  final SecuritySettingsApi _api;
  static const _storage = FlutterSecureStorage();
  static const _pinKey = 'app_lock_pin_hash';

  AppLockNotifier(this._api) : super(const AppLockState(status: AppLockStatus.locked));

  static Future<String> _hashPin(String pin) async {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Future<String?> _getLocalPin() async {
    return await _storage.read(key: _pinKey);
  }

  static Future<void> _saveLocalPin(String hashedPin) async {
    await _storage.write(key: _pinKey, value: hashedPin);
  }

  static Future<void> _clearLocalPin() async {
    await _storage.delete(key: _pinKey);
  }

  Future<bool> checkAndLock() async {
    try {
      final data = await _api.fetchSettings();
      if (data == null) {
        state = const AppLockState(status: AppLockStatus.unlocked);
        return false;
      }
      final settings = SecuritySettings.fromJson(data);
      if (settings.appLockPin != null && settings.appLockEnabled) {
        await _saveLocalPin(settings.appLockPin!);
        state = const AppLockState(status: AppLockStatus.locked);
        return true;
      } else {
        await _clearLocalPin();
        state = const AppLockState(status: AppLockStatus.unlocked);
        return false;
      }
    } catch (_) {
      final localPin = await _getLocalPin();
      if (localPin != null) {
        state = const AppLockState(status: AppLockStatus.locked);
        return true;
      }
      state = const AppLockState(status: AppLockStatus.unlocked);
      return false;
    }
  }

  Future<bool> unlock(String pin) async {
    if (state.status == AppLockStatus.lockout) {
      if (state.lockoutUntil != null && DateTime.now().isBefore(state.lockoutUntil!)) {
        return false;
      }
      state = state.copyWith(status: AppLockStatus.locked);
    }

    String? storedHash;

    try {
      final data = await _api.fetchSettings();
      if (data != null) {
        storedHash = data['app_lock_pin'] as String?;
      }
    } catch (_) {}

    storedHash ??= await _getLocalPin();

    if (storedHash == null) return false;

    final inputHash = await _hashPin(pin);
    if (inputHash == storedHash) {
      state = const AppLockState(status: AppLockStatus.unlocked);
      return true;
    }

    final newAttempts = state.failedAttempts + 1;
    if (newAttempts >= 5) {
      state = AppLockState(
        status: AppLockStatus.lockout,
        failedAttempts: newAttempts,
        lockoutUntil: DateTime.now().add(const Duration(seconds: 30)),
      );
    } else {
      state = AppLockState(
        status: AppLockStatus.locked,
        failedAttempts: newAttempts,
      );
    }
    return false;
  }

  Future<String> hashPin(String pin) async {
    return await _hashPin(pin);
  }

  void lock() {
    state = const AppLockState(status: AppLockStatus.locked);
  }

  void resetFailedAttempts() {
    state = state.copyWith(failedAttempts: 0, lockoutUntil: null);
  }

  Future<void> clearLocalPin() async {
    await _clearLocalPin();
  }
}
