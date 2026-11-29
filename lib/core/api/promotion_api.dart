import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

final promotionApiProvider = Provider<PromotionApi>(
  (ref) => PromotionApi(Supabase.instance.client),
);

class PromotionApi {
  final SupabaseClient _supabase;

  PromotionApi(this._supabase);

  Future<List<Map<String, dynamic>>> fetchActivePromotions() async {
    try {
      AppLogger.i('fetchActivePromotions requested');
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('promotions')
          .select('*, banners!promotions_banner_id_fkey(*)')
          .eq('status', 'active')
          .lte('start_date', now)
          .gte('end_date', now)
          .order('created_at', ascending: false);

      AppLogger.i('fetchActivePromotions: found ${data.length} promotions');
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('fetchActivePromotions failed: $e', e, st);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPromotionById(String id) async {
    try {
      AppLogger.i('getPromotionById: id=$id');
      final data = await _supabase
          .from('promotions')
          .select('*, banners!promotions_banner_id_fkey(*)')
          .eq('id', id)
          .single();
      return data;
    } catch (e, st) {
      AppLogger.e('getPromotionById failed: $e', e, st);
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getPromotionBanners(
    String promotionId,
  ) async {
    try {
      final data = await _supabase
          .from('banners')
          .select('*')
          .eq('promotion_id', promotionId)
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('getPromotionBanners failed: $e', e, st);
      throw _handleError(e);
    }
  }

  String _handleError(Object e) {
    if (e is PostgrestException) return e.message;
    return e.toString();
  }
}
