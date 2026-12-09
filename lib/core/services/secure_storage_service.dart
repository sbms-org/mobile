import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the short-lived access token and rotating refresh token.
/// The API refresh token is required for native clients; web clients use an
/// HttpOnly cookie instead.
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true, resetOnError: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _accessToken = 'sbms_access_token';
  static const _refreshToken = 'sbms_refresh_token';
  static const _deviceId = 'sbms_device_id';
  static const _userData = 'sbms_user_data';
  static const _appLock = 'sbms_app_lock';

  static Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(key: _accessToken, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshToken, value: refreshToken);
    }
  }

  static Future<String?> getAccessToken() => _storage.read(key: _accessToken);

  static Future<String?> getRefreshToken() => _storage.read(key: _refreshToken);

  /// Stable device identifier. Generated once and reused across sessions.
  static Future<String> getDeviceId() async {
    final existing = await _storage.read(key: _deviceId);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = List.generate(24, (_) => random.nextInt(16).toRadixString(16)).join();
    await _storage.write(key: _deviceId, value: id);
    return id;
  }

  static Future<void> saveUserData(Map<String, dynamic> data) =>
      _storage.write(key: _userData, value: jsonEncode(data));

  static Future<Map<String, dynamic>?> getUserData() async {
    final raw = await _storage.read(key: _userData);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSession() async {
    await _storage.delete(key: _accessToken);
    await _storage.delete(key: _refreshToken);
    await _storage.delete(key: _userData);
  }

  static Future<void> clearAll() => _storage.deleteAll();

  static Future<bool> isAppLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_appLock) ?? false;
  }

  static Future<void> setAppLockEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_appLock, enabled);
  }
}
