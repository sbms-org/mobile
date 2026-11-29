import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';

final featuredProductApiProvider = Provider<FeaturedProductApi>(
  (ref) => FeaturedProductApi(Supabase.instance.client),
);

class FeaturedProductApi {
  final SupabaseClient _supabase;

  FeaturedProductApi(this._supabase);

  Future<List<Map<String, dynamic>>> getSellerFeaturedProducts(
    String pharmacyId,
  ) async {
    try {
      AppLogger.i('getSellerFeaturedProducts: pharmacyId=$pharmacyId');
      final data = await _supabase
          .from('featured_product_payments')
          .select('*, product:products(*)')
          .eq('pharmacy_id', pharmacyId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('getSellerFeaturedProducts error: $e', e, st);
      return [];
    }
  }

  Future<Map<String, dynamic>?> getFeaturedProductPayment(String paymentId) async {
    try {
      final data = await _supabase
          .from('featured_product_payments')
          .select('*, product:products(*)')
          .eq('id', paymentId)
          .maybeSingle();
      return data;
    } catch (e, st) {
      AppLogger.e('getFeaturedProductPayment error: $e', e, st);
      return null;
    }
  }

  Future<int> getActiveFeaturedCount(String pharmacyId) async {
    try {
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('featured_product_payments')
          .select('id')
          .eq('pharmacy_id', pharmacyId)
          .eq('status', 'active')
          .eq('payment_status', 'active')
          .gt('end_date', now);
      return data.length;
    } catch (e, st) {
      AppLogger.e('getActiveFeaturedCount error: $e', e, st);
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> getFeaturedProductHistory(
    String pharmacyId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final data = await _supabase
          .from('featured_product_payments')
          .select('*, product:products(name, images)')
          .eq('pharmacy_id', pharmacyId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('getFeaturedProductHistory error: $e', e, st);
      return [];
    }
  }

  List<Map<String, dynamic>> getPricingPlans() {
    return [
      {
        'label': '1 Month',
        'duration_days': 30,
        'price': 100,
        'currency': 'ETB',
      },
      {
        'label': '3 Months',
        'duration_days': 90,
        'price': 300,
        'currency': 'ETB',
      },
      {
        'label': '6 Months',
        'duration_days': 180,
        'price': 600,
        'currency': 'ETB',
      },
      {
        'label': '1 Year',
        'duration_days': 365,
        'price': 1200,
        'currency': 'ETB',
      },
    ];
  }

  Future<Map<String, dynamic>?> isProductFeatured(String productId) async {
    try {
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('featured_product_payments')
          .select('*')
          .eq('product_id', productId)
          .eq('status', 'active')
          .eq('payment_status', 'active')
          .gt('end_date', now)
          .maybeSingle();
      return data;
    } catch (e, st) {
      AppLogger.e('isProductFeatured error: $e', e, st);
      return null;
    }
  }
}
