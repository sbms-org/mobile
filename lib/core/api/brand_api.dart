import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final brandApiProvider = Provider<BrandApi>(
  (ref) => BrandApi(Supabase.instance.client),
);

class BrandApi {
  final SupabaseClient _supabase;

  BrandApi(this._supabase);

  /// Fetch all active brands
  Future<List<Map<String, dynamic>>> fetchBrands() async {
    try {
      final data = await _supabase
          .from('brands')
          .select('*')
          .eq('is_active', true)
          .order('name', ascending: true);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get products by brand
  Future<List<Map<String, dynamic>>> fetchProductsByBrand(int brandId) async {
    try {
      final data = await _supabase
          .from('products')
          .select('*, sellers(id, user_id, store_name, store_slug, store_logo)')
          .eq('brand_id', brandId)
          .eq('is_published', true);
      return List<Map<String, dynamic>>.from(data);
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
