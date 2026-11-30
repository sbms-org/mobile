import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateInfo {
  final String latestVersion;
  final String releaseTitle;
  final String releaseNotes;
  final String downloadUrl;

  UpdateInfo({
    required this.latestVersion,
    required this.releaseTitle,
    required this.releaseNotes,
    required this.downloadUrl,
  });
}

class UpdateService {
  static const String _apiUrl =
      'https://api.github.com/repos/servicebook-org/mobile-releases/releases/latest';
  static const String _lastSeenVersionKey = 'last_seen_version';

  static Future<UpdateInfo?> checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final response = await http.get(
        Uri.parse(_apiUrl),
        headers: {'Accept': 'application/vnd.github+json'},
      );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final tagName = data['tag_name'] as String? ?? '';
      final latestVersion =
          tagName.startsWith('v') ? tagName.substring(1) : tagName;
      final releaseTitle = data['name'] as String? ?? tagName;
      final releaseNotes = data['body'] as String? ?? '';

      if (_isNewerVersion(latestVersion, currentVersion)) {
        return UpdateInfo(
          latestVersion: latestVersion,
          releaseTitle: releaseTitle,
          releaseNotes: releaseNotes,
          downloadUrl:
              'https://github.com/servicebook-org/mobile-releases/releases/tag/$tagName',
        );
      }

      return null;
    } catch (e) {
      developer.log('Update check failed: $e');
      return null;
    }
  }

  static Future<String?> getWhatsNewReleaseNotes() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final prefs = await SharedPreferences.getInstance();
      final lastSeenVersion = prefs.getString(_lastSeenVersionKey) ?? '';

      if (currentVersion == lastSeenVersion) return null;

      final response = await http.get(
        Uri.parse(_apiUrl),
        headers: {'Accept': 'application/vnd.github+json'},
      );

      String? notes;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        notes = data['body'] as String?;
      }

      await prefs.setString(_lastSeenVersionKey, currentVersion);
      return notes;
    } catch (e) {
      developer.log('WhatsNew check failed: $e');
      return null;
    }
  }

  static bool _isNewerVersion(String latest, String current) {
    final latestParts =
        latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final currentParts =
        current.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    while (latestParts.length < 3) { latestParts.add(0); }
    while (currentParts.length < 3) { currentParts.add(0); }

    for (int i = 0; i < 3; i++) {
      final l = latestParts.length > i ? latestParts[i] : 0;
      final c = currentParts.length > i ? currentParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}
