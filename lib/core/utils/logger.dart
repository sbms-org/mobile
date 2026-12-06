import 'package:logger/logger.dart';

/// Thin wrapper so the rest of the app does not depend on logger's API.
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 8),
  );

  static void d(String message, [Object? data]) =>
      _logger.d(data == null ? message : '$message $data');

  static void i(String message) => _logger.i(message);

  static void w(String message) => _logger.w(message);

  static void e(String message, [Object? error, StackTrace? stack]) =>
      _logger.e(message, error: error, stackTrace: stack);
}
