import '../api/api_client.dart';
import '../services/secure_storage_service.dart';
import 'app_user.dart';

class AuthException implements Exception {
  final String message;
  final String? code;

  AuthException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Authentication against the SBMS API.
///
/// Token storage and refresh live in [ApiClient]/[SecureStorageService]; this
/// controller only orchestrates the auth flows and the `/auth/me` projection.
class AuthApi {
  AuthApi._();

  static final AuthApi instance = AuthApi._();

  Future<AppUser> me() async {
    final data = await ApiClient.instance.get('/auth/me');
    return AppUser.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    final deviceId = await SecureStorageService.getDeviceId();
    final data = await ApiClient.instance.post(
      '/auth/login',
      body: {
        'identifier': identifier,
        'password': password,
        'device_id': deviceId,
      },
      auth: false,
    ) as Map<String, dynamic>;
    await _persistTokens(data);
    return me();
  }

  Future<void> requestLoginOtp({
    required String destination,
    required String channel,
  }) async {
    await ApiClient.instance.post(
      '/auth/otp/send',
      body: {
        'destination': destination,
        'channel': channel,
        'purpose': 'login',
      },
      auth: false,
    );
  }

  Future<AppUser> verifyLoginOtp({
    required String challengeId,
    required String code,
  }) async {
    final deviceId = await SecureStorageService.getDeviceId();
    final data = await ApiClient.instance.post(
      '/auth/otp/verify',
      body: {
        'challenge_id': challengeId,
        'code': code,
        'device_id': deviceId,
      },
      auth: false,
    ) as Map<String, dynamic>;
    await _persistTokens(data);
    return me();
  }

  /// Returns the OTP challenge created for the new account.
  Future<Map<String, dynamic>> register({
    required String accountType,
    required String fullName,
    required String password,
    String? phone,
    String? email,
    String? dateOfBirth,
  }) async {
    final data = await ApiClient.instance.post(
      '/auth/register',
      body: {
        'account_type': accountType,
        'full_name': fullName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (email != null && email.isNotEmpty) 'email': email,
        'password': password,
        if (dateOfBirth != null && dateOfBirth.isNotEmpty)
          'date_of_birth': dateOfBirth,
        'terms_accepted': true,
      },
      auth: false,
    ) as Map<String, dynamic>;
    return data;
  }

  Future<Map<String, dynamic>> forgotPassword(String destination) async {
    final data = await ApiClient.instance.post(
      '/auth/password/forgot',
      body: {'destination': destination},
      auth: false,
    ) as Map<String, dynamic>;
    return data;
  }

  Future<void> resetPassword({
    required String destination,
    required String challengeId,
    required String code,
    required String newPassword,
  }) async {
    await ApiClient.instance.post(
      '/auth/password/reset',
      body: {
        'destination': destination,
        'otp_challenge_id': challengeId,
        'code': code,
        'new_password': newPassword,
      },
      auth: false,
    );
  }

  Future<AppUser> switchRole(String role) async {
    final data = await ApiClient.instance.post(
      '/auth/role',
      body: {'role': role},
    ) as Map<String, dynamic>;
    final token = data['access_token']?.toString();
    if (token != null && token.isNotEmpty) {
      await SecureStorageService.saveTokens(accessToken: token);
    }
    return me();
  }

  Future<void> updateProfile({
    String? fullName,
    String? bio,
    String? city,
    String? locale,
  }) async {
    await ApiClient.instance.patch(
      '/auth/me',
      body: {
        if (fullName != null) 'full_name': fullName,
        if (bio != null) 'bio': bio,
        if (city != null) 'city': city,
        if (locale != null) 'locale': locale,
      },
    );
  }

  Future<void> logout() async {
    try {
      await ApiClient.instance.post('/auth/logout', body: const {});
    } catch (_) {
      // A revoked or expired session still needs a local sign-out.
    }
    await SecureStorageService.clearSession();
  }

  Future<void> _persistTokens(Map<String, dynamic> data) async {
    final access = data['access_token']?.toString();
    if (access == null || access.isEmpty) {
      throw AuthException('The API did not return an access token.');
    }
    await SecureStorageService.saveTokens(
      accessToken: access,
      refreshToken: data['refresh_token']?.toString(),
    );
  }
}
