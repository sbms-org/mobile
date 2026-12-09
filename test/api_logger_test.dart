import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicebook/core/utils/logger.dart';

void main() {
  late List<String> lines;
  late DebugPrintCallback originalPrint;

  setUp(() {
    lines = <String>[];
    originalPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) lines.add(message);
    };
  });

  tearDown(() {
    debugPrint = originalPrint;
  });

  test('logs a successful response as a box and redacts tokens', () {
    final uri = Uri.parse('https://api-l6yn.onrender.com/api/v1/auth/login');

    AppLogger.apiRequest('POST', uri);
    AppLogger.apiResponse(
      method: 'POST',
      uri: uri,
      statusCode: 200,
      elapsed: const Duration(milliseconds: 42),
      body:
          '{"data":{"access_token":"secret-access","refresh_token":"secret-refresh","user":{"email":"a@b.com"}}}',
    );

    expect(lines.first, startsWith('─'));
    expect(lines, contains('│ 🐛 POST $uri'));
    expect(
      lines.any((line) => line.startsWith('│ ✅ 200 POST $uri')),
      isTrue,
    );
    expect(lines.any((line) => line.contains('"access_token": "***"')), isTrue);
    expect(
      lines.any((line) => line.contains('"refresh_token": "***"')),
      isTrue,
    );
    expect(lines.any((line) => line.contains('a@b.com')), isTrue);
    expect(lines.last, startsWith('└'));
  });

  test('logs a failed response with its status and error body', () {
    final uri = Uri.parse('https://api-l6yn.onrender.com/api/v1/auth/login');

    AppLogger.apiRequest('POST', uri);
    AppLogger.apiResponse(
      method: 'POST',
      uri: uri,
      statusCode: 401,
      elapsed: const Duration(milliseconds: 12),
      body:
          '{"error":{"code":"INVALID_CREDENTIALS","message":"Invalid credentials"}}',
    );

    expect(
      lines.any((line) => line.startsWith('│ ❌ 401 POST $uri')),
      isTrue,
    );
    expect(lines.any((line) => line.contains('INVALID_CREDENTIALS')), isTrue);
    expect(lines.last, startsWith('└'));
  });

  test('logs a transport failure without an HTTP status', () {
    final uri = Uri.parse('https://api-l6yn.onrender.com/api/v1/bookings');

    AppLogger.apiRequest('GET', uri);
    AppLogger.apiFailure(
      method: 'GET',
      uri: uri,
      elapsed: const Duration(seconds: 30),
      error: 'Request timed out',
    );

    expect(lines.any((line) => line.startsWith('│ ❌ GET $uri')), isTrue);
    expect(lines.any((line) => line.contains('Request timed out')), isTrue);
    expect(lines.last, startsWith('└'));
  });
}
