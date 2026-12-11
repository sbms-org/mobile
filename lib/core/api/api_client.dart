import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/app_config.dart';
import '../utils/logger.dart';
import '../services/secure_storage_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  ApiException(this.message, {this.statusCode, this.code});

  @override
  String toString() => message;
}

/// HTTP client for the SBMS Express API.
///
/// Every response is the standard envelope:
/// success `{data, meta}`; failure `{error:{code,message,details}}`.
/// The client unwraps `data`, rotates the refresh token on 401, and sends the
/// stable device identifier and client platform on every request.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final http.Client _client = http.Client();
  Future<String?>? _refreshInFlight;

  String get _platform {
    if (AppConfig.platform == 'ios' || AppConfig.platform == 'android') {
      return AppConfig.platform;
    }
    return defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
  }

  Future<Map<String, String>> _headers({
    bool auth = true,
    Map<String, String>? extra,
  }) async {
    final deviceId = await SecureStorageService.getDeviceId();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Device-ID': deviceId,
      'X-Client-Platform': _platform,
    };
    if (auth) {
      final token = await SecureStorageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    if (query == null || query.isEmpty) return uri;
    final params = <String, String>{};
    query.forEach((key, value) {
      if (value != null) params[key] = value.toString();
    });
    return uri.replace(queryParameters: {...uri.queryParameters, ...params});
  }

  bool _skipsRefresh(String path) =>
      path.startsWith('/auth/login') ||
      path.startsWith('/auth/refresh') ||
      path.startsWith('/auth/register') ||
      path.startsWith('/auth/otp') ||
      path.startsWith('/auth/password') ||
      path.startsWith('/auth/mfa');

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    bool retry = true,
  }) async {
    final uri = _uri(path, query);
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(auth: auth, extra: headers));
    if (body != null) request.body = jsonEncode(body);

    final stopwatch = Stopwatch()..start();
    AppLogger.apiRequest(method, uri);
    http.Response response;
    try {
      final streamed = await _client
          .send(request)
          .timeout(Duration(seconds: AppConfig.requestTimeout));
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      stopwatch.stop();
      final error = ApiException('Request timed out. Check your connection.');
      AppLogger.apiFailure(
        method: method,
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      throw error;
    } on SocketException {
      stopwatch.stop();
      final error = ApiException('No internet connection.');
      AppLogger.apiFailure(
        method: method,
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      throw error;
    } on http.ClientException {
      stopwatch.stop();
      final error = ApiException('Unable to reach the API.');
      AppLogger.apiFailure(
        method: method,
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      throw error;
    }
    stopwatch.stop();
    AppLogger.apiResponse(
      method: method,
      uri: uri,
      statusCode: response.statusCode,
      elapsed: stopwatch.elapsed,
      body: response.body,
    );

    if (response.statusCode == 401 && auth && retry && !_skipsRefresh(path)) {
      final refreshed = await _refresh();
      if (refreshed) {
        return _send(method, path,
            body: body,
            query: query,
            headers: headers,
            auth: auth,
            retry: false);
      }
    }

    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode == 204 || response.body.isEmpty) return null;
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
        return decoded['data'];
      }
      return decoded;
    }
    String message = 'Request failed';
    String? code;
    if (decoded is Map<String, dynamic>) {
      final error = decoded['error'];
      if (error is Map<String, dynamic>) {
        message = error['message']?.toString() ?? message;
        code = error['code']?.toString();
      } else {
        message = decoded['message']?.toString() ?? message;
      }
    }
    throw ApiException(message, statusCode: response.statusCode, code: code);
  }

  Future<bool> _refresh() async {
    if (_refreshInFlight != null) {
      final token = await _refreshInFlight;
      return token != null;
    }
    _refreshInFlight = _doRefresh();
    try {
      return await _refreshInFlight != null;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<String?> _doRefresh() async {
    final String? refreshToken;
    try {
      refreshToken = await SecureStorageService.getRefreshToken();
    } catch (error) {
      // Keyring/secure-storage failures are not an authentication decision.
      AppLogger.w('Token refresh unavailable: $error');
      return null;
    }
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final data = await _send(
        'POST',
        '/auth/refresh',
        body: {'refresh_token': refreshToken},
        auth: false,
        retry: false,
      );
      if (data is Map<String, dynamic> && data['access_token'] != null) {
        await SecureStorageService.saveTokens(
          accessToken: data['access_token'].toString(),
          refreshToken: data['refresh_token']?.toString(),
        );
        return data['access_token'].toString();
      }
    } on ApiException catch (error) {
      AppLogger.w('Token refresh failed: $error');
      // Only the server rejecting the refresh token ends the session. A
      // timeout, dropped connection, or 5xx must keep the stored session so
      // the next request can retry instead of forcing a re-login.
      if (_rejectsSession(error.statusCode)) {
        try {
          await SecureStorageService.clearSession();
        } catch (clearError) {
          AppLogger.w('Could not clear the rejected session: $clearError');
        }
      }
    } catch (error) {
      AppLogger.w('Token refresh failed: $error');
    }
    return null;
  }

  /// Whether an HTTP status means the refresh token itself is no longer valid.
  static bool _rejectsSession(int? statusCode) {
    if (statusCode == null) return false; // network error / timeout
    if (statusCode >= 500) return false; // server problem, keep the session
    if (statusCode == 408 || statusCode == 429) return false;
    return statusCode >= 400 && statusCode < 500;
  }

  Future<http.Response> _sendMultipart(
    Uri uri, {
    required List<int> bytes,
    required String filename,
    required String mimeType,
    required Map<String, String> fields,
    required bool auth,
  }) async {
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(await _headers(auth: auth));
    // MultipartRequest sets its own Content-Type, including the boundary.
    request.headers.remove('Content-Type');
    request.fields.addAll(fields);
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
        contentType: MediaType.parse(mimeType),
      ),
    );
    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 180));
    return http.Response.fromStream(streamed);
  }

  /// Uploads one file as `multipart/form-data`.
  ///
  /// Used by `/uploads/direct`: the API stores the bytes in object storage and
  /// returns a `public_url` that is then attached to a domain record.
  Future<dynamic> postMultipart(
    String path, {
    required List<int> bytes,
    required String filename,
    required String mimeType,
    Map<String, String> fields = const {},
    bool auth = true,
  }) async {
    final uri = _uri(path);
    final stopwatch = Stopwatch()..start();
    AppLogger.apiRequest('POST', uri);

    http.Response response;
    try {
      response = await _sendMultipart(
        uri,
        bytes: bytes,
        filename: filename,
        mimeType: mimeType,
        fields: fields,
        auth: auth,
      );
      if (response.statusCode == 401 && auth && !_skipsRefresh(path)) {
        final refreshed = await _refresh();
        if (refreshed) {
          response = await _sendMultipart(
            uri,
            bytes: bytes,
            filename: filename,
            mimeType: mimeType,
            fields: fields,
            auth: auth,
          );
        }
      }
    } on TimeoutException {
      stopwatch.stop();
      final error = ApiException('Upload timed out. Check your connection.');
      AppLogger.apiFailure(
        method: 'POST',
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      throw error;
    } on SocketException {
      stopwatch.stop();
      final error = ApiException('No internet connection.');
      AppLogger.apiFailure(
        method: 'POST',
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      throw error;
    } on http.ClientException {
      stopwatch.stop();
      final error = ApiException('Unable to reach the API.');
      AppLogger.apiFailure(
        method: 'POST',
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      throw error;
    }

    stopwatch.stop();
    AppLogger.apiResponse(
      method: 'POST',
      uri: uri,
      statusCode: response.statusCode,
      elapsed: stopwatch.elapsed,
      body: response.body,
    );

    return _decode(response);
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) =>
      _send('GET', path, query: query, auth: auth);

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    bool auth = true,
    bool idempotent = false,
    Map<String, String>? headers,
  }) =>
      _send(
        'POST',
        path,
        body: body ?? const {},
        query: query,
        auth: auth,
        headers: idempotent
            ? {
                ...?headers,
                'Idempotency-Key': _newIdempotencyKey(),
              }
            : headers,
      );

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) =>
      _send('PATCH', path, body: body ?? const {}, auth: auth);

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) =>
      _send('PUT', path, body: body ?? const {}, auth: auth);

  Future<dynamic> delete(String path, {bool auth = true}) =>
      _send('DELETE', path, auth: auth);

  static String _newIdempotencyKey() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final random = DateTime.now().hashCode.abs();
    return 'm-$now-$random';
  }
}
