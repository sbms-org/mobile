import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

final productApiProvider = Provider<ProductApi>(
  (ref) => ProductApi(Supabase.instance.client),
);

class ProductApi {
  final SupabaseClient _supabase;

  ProductApi(this._supabase);

  /// Fetch products with filters and pagination
  Future<Map<String, dynamic>> fetchProducts({
    int page = 1,
    int limit = 20,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? prescriptionRequired,
    bool? inStock,
    String? search,
    String? sellerId,
    bool isPublished = true,
  }) async {
    try {
      AppLogger.i(
        'fetchProducts requested: page=$page, limit=$limit, categoryId=$categoryId, sellerId=$sellerId, search=$search',
      );

      final from = (page - 1) * limit;
      final to = from + limit - 1;

      var query = _supabase
          .from('products')
          .select(
            '*, sellers(id, user_id, store_name, store_slug, store_logo, hide_prices), categories(*)',
          );

      query = query.eq('is_published', isPublished);
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }
      if (sellerId != null && sellerId.isNotEmpty) {
        query = query.eq('seller_id', sellerId);
      }
      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }
      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }
      if (minRating != null) {
        query = query.gte('rating', minRating);
      }
      if (prescriptionRequired != null) {
        query = query.eq('prescription_required', prescriptionRequired);
      }
      if (inStock == true) {
        query = query.gt('quantity', 0);
      }
      if (search != null && search.isNotEmpty) {
        query = query.or('name.ilike.%$search%,description.ilike.%$search%');
      }

      final response = await query
          .range(from, to)
          .order('created_at', ascending: false);

      final data = response;
      final total = response.length;

      AppLogger.i(
        'fetchProducts success: total=$total, returned=${data.length}, '
        'firstItemKeys=${data.isNotEmpty ? data.first.keys : "empty"}',
      );
      return {
        'products': data,
        'total': total,
        'page': page,
        'totalPages': (total / limit).ceil(),
      };
    } catch (e, st) {
      AppLogger.e('fetchProducts failed: $e', e, st);
      throw _handleError(e);
    }
  }

  /// Get a single product by ID with full details including variants
  Future<Map<String, dynamic>> getProductById(String id) async {
    try {
      AppLogger.i('getProductById requested: id=$id');
      final data = await _supabase
          .from('products')
          .select(
            '*, sellers(*), categories(*), variant_options(*, variant_values(*)), variant_combinations(*)',
          )
          .eq('id', id)
          .single();

      AppLogger.i(
        'getProductById success: name=${data['name']}, seller_id=${data['seller_id']}',
      );
      return data;
    } catch (e, st) {
      AppLogger.e('getProductById failed for id=$id: $e', e, st);
      throw _handleError(e);
    }
  }

  /// Get variants for a specific product
  Future<List<Map<String, dynamic>>> getProductVariants(
    String productId,
  ) async {
    try {
      AppLogger.i('getProductVariants requested: productId=$productId');
      final data = await _supabase
          .from('variant_combinations')
          .select(
            '*, variant_combination_values(*, variant_values(*, variant_options(*)))',
          )
          .eq('product_id', productId);

      AppLogger.i('getProductVariants success: found ${data.length} variants');
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e(
        'getProductVariants failed for productId=$productId: $e',
        e,
        st,
      );
      throw _handleError(e);
    }
  }

  /// Search products by query string
  Future<List<Map<String, dynamic>>> searchProducts(String query) async {
    try {
      AppLogger.i('searchProducts requested: query="$query"');
      final data = await _supabase
          .from('products')
          .select(
            '*, sellers(id, user_id, store_name, store_slug, store_logo), categories(*)',
          )
          .or('name.ilike.%$query%,description.ilike.%$query%')
          .eq('is_published', true)
          .limit(50);

      AppLogger.i('searchProducts success: found ${data.length} results');
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('searchProducts failed for query="$query": $e', e, st);
      throw _handleError(e);
    }
  }

  /// Fetch products sorted with featured (active payments) first, then remaining.
  ///
  /// Filters apply equally to both groups. Duplicate-avoidance: if a product
  /// appears as featured it is NOT included again in the remaining list.
  Future<List<Map<String, dynamic>>> fetchCombinedProducts({
    int limit = 50,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? prescriptionRequired,
    bool? inStock,
    String? search,
    String? sellerId,
    bool isPublished = true,
  }) async {
    try {
      AppLogger.i(
        'fetchCombinedProducts: limit=$limit, categoryId=$categoryId, '
        'search=$search, minPrice=$minPrice, maxPrice=$maxPrice',
      );

      // 1. Get all active featured product payment IDs
      final featuredProductIds = await _getActiveFeaturedProductIds();
      AppLogger.i(
        'fetchCombinedProducts: found ${featuredProductIds.length} active featured IDs',
      );

      // 2. Build filtered query and fetch products
      var query = _supabase
          .from('products')
          .select(
            '*, sellers(id, user_id, store_name, store_slug, store_logo), categories(*)',
          );

      query = query.eq('is_published', isPublished);
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }
      if (sellerId != null && sellerId.isNotEmpty) {
        query = query.eq('seller_id', sellerId);
      }
      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }
      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }
      if (minRating != null) {
        query = query.gte('rating', minRating);
      }
      if (prescriptionRequired != null) {
        query = query.eq('prescription_required', prescriptionRequired);
      }
      if (inStock == true) {
        query = query.gt('quantity', 0);
      }
      if (search != null && search.isNotEmpty) {
        query = query.or('name.ilike.%$search%,description.ilike.%$search%');
      }

      final rawProducts = await query
          .limit(limit)
          .order('created_at', ascending: false);

      // 3. Separate featured from remaining, tag featured
      final featured = <Map<String, dynamic>>[];
      final remaining = <Map<String, dynamic>>[];
      for (var p in rawProducts) {
        if (featuredProductIds.contains(p['id'])) {
          p['_is_featured_product'] = true;
          featured.add(p);
        } else {
          remaining.add(p);
        }
      }

      // 4. Combine: featured first, then remaining
      final combined = [...featured, ...remaining];

      AppLogger.i(
        'fetchCombinedProducts: total=${combined.length}, '
        'featured=${featured.length}, remaining=${remaining.length}',
      );
      return combined;
    } catch (e, st) {
      AppLogger.e('fetchCombinedProducts failed: $e', e, st);
      throw _handleError(e);
    }
  }

  /// Get active featured product payment IDs (status=active, payment=active, end_date>now)
  Future<Set<String>> _getActiveFeaturedProductIds() async {
    try {
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('featured_product_payments')
          .select('product_id')
          .eq('status', 'active')
          .eq('payment_status', 'active')
          .gt('end_date', now);
      return data.map<String>((p) => p['product_id'] as String).toSet();
    } catch (e, st) {
      AppLogger.e('_getActiveFeaturedProductIds failed: $e', e, st);
      return {};
    }
  }

  /// Get featured products
  ///
  /// Fetches products that are actively featured via the featured_product_payments
  /// table and whose pharmacy has an active subscription.
  Future<List<Map<String, dynamic>>> getFeaturedProducts({
    int limit = 10,
  }) async {
    try {
      AppLogger.i('getFeaturedProducts requested: limit=$limit');

      // Step 1: Get pharmacy IDs with active subscriptions
      final now = DateTime.now().toIso8601String();
      final subscribedPharmacies = await _supabase
          .from('pharmacy_subscriptions')
          .select('pharmacy_id')
          .eq('status', 'active')
          .or(
            'subscription_end_date.is.null,subscription_end_date.gt.$now',
          );

      AppLogger.i(
        'getFeaturedProducts: found ${subscribedPharmacies.length} subscribed pharmacies',
      );

      if (subscribedPharmacies.isEmpty) {
        AppLogger.w(
          'No pharmacies with active subscriptions found, falling back to recent products',
        );
        return await _fallbackRecentProducts(limit);
      }

      final pharmacyIds = subscribedPharmacies
          .map<String>((s) => (s['pharmacy_id'] ?? '') as String)
          .where((id) => id.isNotEmpty)
          .toList();

      AppLogger.d(
        'getFeaturedProducts: pharmacyIds count=${pharmacyIds.length}, '
        'first few=${pharmacyIds.take(3).join(', ')}',
      );

      if (pharmacyIds.isEmpty) {
        AppLogger.w('Subscribed pharmacy IDs empty, falling back');
        return await _fallbackRecentProducts(limit);
      }

      // Step 2: Get active featured product payments for subscribed pharmacies
      final pharmacyIdList = pharmacyIds.map((id) => '"$id"').join(',');
      final data = await _supabase
          .from('featured_product_payments')
          .select(
            '''
            *,
            product:products(*,
              sellers(id, user_id, store_name, store_slug, store_logo),
              categories(*)
            )
          ''',
          )
          .eq('status', 'active')
          .eq('payment_status', 'active')
          .gt('end_date', now)
          .filter('pharmacy_id', 'in', '($pharmacyIdList)')
          .order('created_at', ascending: false)
          .limit(limit);

      if (data.isEmpty) {
        AppLogger.w(
          'No featured products found, falling back to recent products',
        );
        return await _fallbackRecentProducts(limit);
      }

      // Log raw payment records for debugging (first item)
      AppLogger.d(
        'getFeaturedProducts: raw payment records count=${data.length}, '
        'first payment keys=${data.first.keys}, '
        'has product=${data.first.containsKey('product')}',
      );

      // Extract product data from each payment record (skip if product is null)
      final products = data
          .map<Map<String, dynamic>?>((payment) {
            final product = payment['product'];
            if (product == null || product is! Map) return null;
            return Map<String, dynamic>.from(product);
          })
          .where((p) => p != null)
          .cast<Map<String, dynamic>>()
          .toList();

      AppLogger.i(
        'getFeaturedProducts success: found ${products.length} products out of ${data.length} payments',
      );
      if (products.isNotEmpty) {
        AppLogger.d(
          'getFeaturedProducts: first product keys=${products.first.keys}, '
          'has sellers=${products.first.containsKey('sellers')}, '
          'has categories=${products.first.containsKey('categories')}',
        );
      }
      return products;
    } catch (e, st) {
      AppLogger.e('getFeaturedProducts failed: $e', e, st);
      throw _handleError(e);
    }
  }

  /// Fallback: fetch recent published products when no featured products exist
  Future<List<Map<String, dynamic>>> _fallbackRecentProducts(int limit) async {
    AppLogger.w('_fallbackRecentProducts: fetching $limit recent products');
    final fallbackData = await _supabase
        .from('products')
        .select(
          '*, sellers(id, user_id, store_name, store_slug, store_logo), categories(*)',
        )
        .eq('is_published', true)
        .limit(limit)
        .order('created_at', ascending: false);
    AppLogger.i(
      '_fallbackRecentProducts: returned ${fallbackData.length} products',
    );
    return List<Map<String, dynamic>>.from(fallbackData);
  }

  String _handleError(Object e) {
    AppLogger.d('Handling ProductApi error: $e');
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
