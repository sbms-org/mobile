import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores unfinished forms locally so a lost connection does not lose work.
/// Drafts are never uploaded automatically; the user submits them.
class DraftStore {
  DraftStore._();

  static const _prefix = 'sbms_draft_';

  static Future<void> save(String key, Map<String, dynamic> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$key', jsonEncode(value));
  }

  static Future<Map<String, dynamic>?> load(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$key');
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$key');
  }
}
