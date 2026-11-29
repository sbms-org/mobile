import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

final offerApiProvider = Provider<OfferApi>(
  (ref) => OfferApi(Supabase.instance.client),
);

class OfferApi {
  final SupabaseClient _supabase;

  OfferApi(this._supabase);

  Future<List<Map<String, dynamic>>> fetchActiveOffers() async {
    try {
      AppLogger.i('fetchActiveOffers requested');
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('offer_products')
          .select(
            '*, promotions!inner(*), products(*, sellers(id, store_name, store_logo))',
          )
          .eq('is_active', true)
          .eq('promotions.status', 'active')
          .lte('promotions.start_date', now)
          .gte('promotions.end_date', now);

      AppLogger.i('fetchActiveOffers: found ${data.length} offers');
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('fetchActiveOffers failed: $e', e, st);
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getOffersByPromotion(
    String promotionId,
  ) async {
    try {
      final data = await _supabase
          .from('offer_products')
          .select('*, products(*, sellers(id, store_name, store_logo))')
          .eq('promotion_id', promotionId)
          .eq('is_active', true);
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('getOffersByPromotion failed: $e', e, st);
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getOffersByProduct(
    String productId,
  ) async {
    try {
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('offer_products')
          .select('*, promotions(*)')
          .eq('product_id', productId)
          .eq('is_active', true)
          .eq('promotions.status', 'active')
          .lte('promotions.start_date', now)
          .gte('promotions.end_date', now);
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('getOffersByProduct failed: $e', e, st);
      throw _handleError(e);
    }
  }

  String _handleError(Object e) {
    if (e is PostgrestException) return e.message;
    return e.toString();
  }
}
