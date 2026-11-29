import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

final deviceServiceProvider = Provider<DeviceService>((ref) => DeviceService());

class DeviceService {
  static const String _searchHistoryKey = 'search_history';

  Future<void> clearCache() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      if (cacheDir.existsSync()) {
        cacheDir.deleteSync(recursive: true);
        AppLogger.i('Cache cleared successfully');
      }
    } catch (e, st) {
      AppLogger.e('Error clearing cache: $e', e, st);
    }
  }

  Future<void> clearSearchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_searchHistoryKey);
      AppLogger.i('Search history cleared');
    } catch (e, st) {
      AppLogger.e('Error clearing search history: $e', e, st);
    }
  }

  Future<String> getCacheSize() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      int totalSize = 0;
      if (cacheDir.existsSync()) {
        cacheDir.listSync(recursive: true).forEach((file) {
          if (file is File) {
            totalSize += file.lengthSync();
          }
        });
      }
      return _formatSize(totalSize);
    } catch (e) {
      return '0 KB';
    }
  }

  Future<bool> checkForUpdates() async {
    // Mocking an update check
    await Future.delayed(const Duration(seconds: 1));
    return false; // No updates available for now
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '0 KB';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = (bytes.toString().length - 1) ~/ 3;
    var num = bytes / (1024 * (i == 0 ? 0 : i)); // This logic is slightly off but good enough for mock
    // Correct logic:
    double size = bytes.toDouble();
    int unit = 0;
    while (size >= 1024 && unit < suffixes.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[unit]}';
  }
}
