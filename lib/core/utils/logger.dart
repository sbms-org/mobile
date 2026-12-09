import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Thin wrapper so the rest of the app does not depend on logger's API.
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 8),
  );

  static const int _apiWidth = 120;

  /// Keys whose values must never be written to the terminal.
  static const Set<String> _redactedKeys = {
    'password',
    'current_password',
    'new_password',
    'confirm_password',
    'refresh_token',
    'access_token',
    'id_token',
    'authorization',
    'otp',
    'otp_code',
    'verification_code',
    'check_in_code',
    'mfa_secret',
    'secret',
    'api_key',
  };

  static void d(String message, [Object? data]) =>
      _logger.d(data == null ? message : '$message $data');

  static void i(String message) => _logger.i(message);

  static void w(String message) => _logger.w(message);

  static void e(String message, [Object? error, StackTrace? stack]) =>
      _logger.e(message, error: error, stackTrace: stack);

  /// Opens an API log block with the outgoing request.
  static void apiRequest(String method, Uri uri) {
    if (!kDebugMode) return;
    debugPrint('─' * _apiWidth);
    debugPrint('│ 🐛 $method $uri');
  }

  /// Closes an API log block with the HTTP status and response payload.
  static void apiResponse({
    required String method,
    required Uri uri,
    required int statusCode,
    required Duration elapsed,
    required String body,
  }) {
    if (!kDebugMode) return;
    final ok = statusCode >= 200 && statusCode < 300;
    debugPrint(
      '│ ${ok ? '✅' : '❌'} $statusCode $method $uri'
      '  (${elapsed.inMilliseconds} ms)',
    );
    final preview = _apiBody(body);
    if (preview.isNotEmpty) {
      final lines = preview.split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].isEmpty) continue;
        debugPrint(i == 0 ? '│ ◀ ${lines[i]}' : '│   ${lines[i]}');
      }
    }
    debugPrint('└${'─' * (_apiWidth - 1)}');
  }

  /// Closes an API log block for a transport error (timeout, no network…).
  static void apiFailure({
    required String method,
    required Uri uri,
    required Duration elapsed,
    required Object error,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      '│ ❌ $method $uri  (${elapsed.inMilliseconds} ms)',
    );
    final message = error.toString().replaceAll('\n', ' ');
    debugPrint('│ ◀ $message');
    debugPrint('└${'─' * (_apiWidth - 1)}');
  }

  static String _apiBody(String body) {
    if (body.isEmpty) return '';
    dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return _truncate(body.replaceAll('\n', ' '));
    }
    try {
      final pretty = const JsonEncoder.withIndent('  ').convert(
        _redact(decoded),
      );
      return _truncate(pretty);
    } catch (_) {
      return _truncate(decoded.toString());
    }
  }

  static dynamic _redact(dynamic value) {
    if (value is Map) {
      return value.map((key, item) {
        final normalized = key.toString().toLowerCase();
        return MapEntry(
          key,
          _redactedKeys.contains(normalized) ? '***' : _redact(item),
        );
      });
    }
    if (value is List) return value.map(_redact).toList();
    return value;
  }

  static String _truncate(String value) {
    const maxLength = 6000;
    if (value.length <= maxLength) return value;
    final remaining = value.length - maxLength;
    return '${value.substring(0, maxLength)}\n… ($remaining more characters)';
  }
}
