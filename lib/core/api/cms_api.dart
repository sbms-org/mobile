import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cmsApiProvider = Provider<CmsApi>(
  (ref) => CmsApi(Supabase.instance.client),
);

class CmsApi {
  final SupabaseClient _supabase;

  CmsApi(this._supabase);

  /// Fetch active banners for a specific position (e.g., 'home_main')
  Future<List<Map<String, dynamic>>> fetchBanners({String? position}) async {
    try {
      final now = DateTime.now().toIso8601String();

      var query = _supabase
          .from('banners')
          .select('*')
          .eq('is_active', true)
          .lte('start_date', now);

      if (position != null) {
        query = query.eq('position', position);
      }

      final data = await query
          .or('end_date.is.null,end_date.gte.$now')
          .order('sort_order', ascending: true);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch static page by slug (e.g., 'about-us', 'privacy-policy')
  Future<Map<String, dynamic>?> fetchPageBySlug(String slug) async {
    try {
      final data = await _supabase
          .from('static_pages')
          .select('*')
          .eq('slug', slug)
          .eq('is_active', true)
          .maybeSingle();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch a single setting by key (e.g., 'privacy_conditions_accept_text')
  Future<Map<String, dynamic>?> fetchSettingByKey(String key) async {
    try {
      final data = await _supabase
          .from('settings')
          .select('*')
          .eq('key', key)
          .maybeSingle();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(Object e) {
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
