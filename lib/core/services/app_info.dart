import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// App version metadata read from `pubspec.yaml` at runtime.
///
/// Call [load] once during startup; the rest of the app should read
/// [version] / [displayVersion] instead of hardcoding a version string.
class AppInfo {
  static String _version = '';
  static String _buildNumber = '';

  /// `2.2.0` from `version: 2.2.0+38` in pubspec.yaml.
  static String get version => _version;

  /// `38` from `version: 2.2.0+38` in pubspec.yaml.
  static String get buildNumber => _buildNumber;

  /// e.g. `ServiceBook 2.2.0`.
  static String get displayName =>
      _version.isEmpty ? 'ServiceBook' : 'ServiceBook $_version';

  static Future<void> load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _version = info.version;
      _buildNumber = info.buildNumber;
    } catch (error) {
      debugPrint('Could not read the app version: $error');
    }
  }
}
