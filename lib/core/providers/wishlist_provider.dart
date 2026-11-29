import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';
import '../utils/logger.dart';
import 'auth_provider.dart';

final wishlistProvider = AsyncNotifierProvider<WishlistNotifier, List<Product>>(
  WishlistNotifier.new,
);

class WishlistNotifier extends AsyncNotifier<List<Product>> {
  final _supabase = Supabase.instance.client;

  @override
  Future<List<Product>> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    try {
      // 1. Get or create wishlist
      final wishlistId = await _getOrCreateWishlistId(user.id);
      if (wishlistId == null) return [];

      // 2. Fetch wishlist items with products
      final itemsResponse = await _supabase
          .from('wishlist_items')
          .select('product_id, products(*)')
          .eq('wishlist_id', wishlistId);

      final List<Product> products = [];
      for (var item in itemsResponse) {
        if (item['products'] != null) {
          try {
            products.add(Product.fromJson(item['products']));
          } catch (e) {
            AppLogger.e('Error parsing product in wishlist: $e');
          }
        }
      }

      return products;
    } catch (e) {
      AppLogger.e('Error fetching wishlist: $e');
      return [];
    }
  }

  Future<String?> _getOrCreateWishlistId(String userId) async {
    try {
      // 1. Try to get existing wishlist
      final existing = await _supabase
          .from('wishlists')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();

      if (existing != null) return existing['id'] as String;

      // 2. Insert new wishlist, let DB handle ID
      final created = await _supabase
          .from('wishlists')
          .insert({'user_id': userId})
          .select('id')
          .single();
      
      return created['id'] as String;
    } catch (e) {
      AppLogger.e('Failed to get/create wishlist: $e');
      return null;
    }
  }

  Future<void> toggleWishlist(Product product) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final currentProducts = state.value ?? [];
    final isWishlisted = currentProducts.any((p) => p.id == product.id);

    try {
      final wishlistId = await _getOrCreateWishlistId(user.id);
      if (wishlistId == null) throw 'Could not access wishlist';

      if (isWishlisted) {
        await _supabase
            .from('wishlist_items')
            .delete()
            .eq('wishlist_id', wishlistId)
            .eq('product_id', product.id);
        
        state = AsyncData(currentProducts.where((p) => p.id != product.id).toList());
        AppLogger.d('Removed ${product.name} from wishlist');
      } else {
        await _supabase.from('wishlist_items').insert({
          'wishlist_id': wishlistId,
          'product_id': product.id,
        });

        state = AsyncData([...currentProducts, product]);
        AppLogger.d('Added ${product.name} to wishlist');
      }
    } catch (e) {
      AppLogger.e('Error toggling wishlist: $e');
    }
  }

  bool isInWishlist(String productId) {
    return state.value?.any((p) => p.id == productId) ?? false;
  }

  Future<void> clearAll() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      final wishlistId = await _getOrCreateWishlistId(user.id);
      if (wishlistId == null) return;

      await _supabase
          .from('wishlist_items')
          .delete()
          .eq('wishlist_id', wishlistId);

      state = const AsyncData([]);
      AppLogger.i('Cleared all wishlist items');
    } catch (e) {
      AppLogger.e('Error clearing wishlist: $e');
    }
  }
}
