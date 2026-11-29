import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/product_api.dart';
import '../api/category_api.dart';
import '../models/product_model.dart';
import '../models/product_with_flag.dart';
import '../utils/logger.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final categoryApi = ref.watch(categoryApiProvider);
  final data = await categoryApi.fetchAllCategories();
  return data.map((e) => Category.fromJson(e)).toList();
});

final productsProvider =
    FutureProvider.family<Map<String, dynamic>, ProductParams>((
      ref,
      params,
    ) async {
      final productApi = ref.watch(productApiProvider);
      final result = await productApi.fetchProducts(
        page: params.page,
        limit: params.limit,
        categoryId: params.categoryId,
        sellerId: params.sellerId,
        search: params.search,
        minPrice: params.minPrice,
        maxPrice: params.maxPrice,
        minRating: params.minRating,
        prescriptionRequired: params.prescriptionRequired,
        inStock: params.inStock,
        isPublished: params.isPublished,
      );
      final products = result['products'] as List?;
      AppLogger.i(
        'productsProvider: params=$params -> ${products?.length ?? 0} products, total=${result['total']}',
      );
      return result;
    });

final productDetailsProvider = FutureProvider.family<Product, String>((
  ref,
  productId,
) async {
  final productApi = ref.watch(productApiProvider);
  final data = await productApi.getProductById(productId);
  AppLogger.d(
    'productDetailsProvider: id=$productId, raw keys=${data.keys}, '
    'sellers=${data['sellers']}, categories=${data['categories']}',
  );
  try {
    return Product.fromJson(data);
  } catch (e, st) {
    AppLogger.e(
      'productDetailsProvider: Product.fromJson failed for id=$productId: $e',
      e,
      st,
    );
    rethrow;
  }
});

final featuredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final productApi = ref.watch(productApiProvider);
  final data = await productApi.getFeaturedProducts();
  AppLogger.i(
    'featuredProductsProvider: received ${data.length} raw items',
  );
  if (data.isNotEmpty) {
    AppLogger.d(
      'featuredProductsProvider: first raw item keys=${data.first.keys}, '
      'sellers=${data.first['sellers']}, categories=${data.first['categories']}',
    );
  }
  try {
    return data.map((e) => Product.fromJson(e)).toList();
  } catch (e, st) {
    AppLogger.e(
      'featuredProductsProvider: Product.fromJson failed on ${data.length} items: $e',
      e,
      st,
    );
    rethrow;
  }
});

final combinedProductsProvider =
    FutureProvider.family<List<ProductWithFlag>, ProductParams>((
  ref,
  params,
) async {
  final productApi = ref.watch(productApiProvider);
  final data = await productApi.fetchCombinedProducts(
    limit: params.limit,
    categoryId: params.categoryId,
    sellerId: params.sellerId,
    search: params.search,
    minPrice: params.minPrice,
    maxPrice: params.maxPrice,
    minRating: params.minRating,
    prescriptionRequired: params.prescriptionRequired,
    inStock: params.inStock,
    isPublished: params.isPublished,
  );
  AppLogger.i(
    'combinedProductsProvider: received ${data.length} raw items',
  );
  final results = data.map((e) {
    final isFeatured = e['_is_featured_product'] == true;
    return ProductWithFlag(
      product: Product.fromJson(e),
      isFeatured: isFeatured,
    );
  }).toList();
  AppLogger.i(
    'combinedProductsProvider: parsed ${results.length} items, '
    'featured=${results.where((r) => r.isFeatured).length}',
  );
  return results;
});

final searchProductsProvider = FutureProvider.family<List<Product>, String>((
  ref,
  query,
) async {
  if (query.isEmpty) return [];
  final productApi = ref.watch(productApiProvider);
  final data = await productApi.searchProducts(query);
  AppLogger.i(
    'searchProductsProvider: query="$query" -> ${data.length} raw items',
  );
  try {
    return data.map((e) => Product.fromJson(e)).toList();
  } catch (e, st) {
    AppLogger.e(
      'searchProductsProvider: Product.fromJson failed for query="$query": $e',
      e,
      st,
    );
    rethrow;
  }
});
