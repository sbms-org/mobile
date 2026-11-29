import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sellerPaymentMethodsApiProvider = Provider<SellerPaymentMethodsApi>(
  (ref) => SellerPaymentMethodsApi(Supabase.instance.client),
);

class SellerPaymentMethodsApi {
  final SupabaseClient _supabase;

  SellerPaymentMethodsApi(this._supabase);

  Future<List<Map<String, dynamic>>> getSellerPaymentMethods(String sellerId) async {
    try {
      final data = await _supabase
          .from('seller_payment_methods')
          .select('*')
          .eq('seller_id', sellerId)
          .eq('is_active', true)
          .order('is_default', ascending: false)
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      return [];
    }
  }

  Future<bool> sellerHasPaymentMethods(String sellerId) async {
    try {
      final response = await _supabase
          .from('seller_payment_methods')
          .select('id')
          .eq('seller_id', sellerId)
          .eq('is_active', true)
          .count(CountOption.exact);
      return response.count > 0;
    } catch (e) {
      return false;
    }
  }
}
