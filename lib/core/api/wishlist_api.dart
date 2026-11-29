import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final wishlistApiProvider = Provider<WishlistApi>(
  (ref) => WishlistApi(Supabase.instance.client),
);

class WishlistApi {
  final SupabaseClient _supabase;

  WishlistApi(this._supabase);

  /// Fetch user's wishlist
  Future<Map<String, dynamic>> fetchWishlist() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      var wishlist = await _supabase
          .from('wishlists')
          .select('*, products:wishlist_items(*, product:products(*, sellers(id, user_id, store_name, store_slug, store_logo)))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (wishlist == null) {
        wishlist = await _supabase
            .from('wishlists')
            .insert({'user_id': user.id})
            .select()
            .single();
        wishlist['products'] = [];
      }

      return wishlist;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Add product to wishlist
  Future<void> addToWishlist(int productId) async {
    try {
      final wishlist = await fetchWishlist();
      final wishlistId = wishlist['id'];

      await _supabase.from('wishlist_items').upsert({
        'wishlist_id': wishlistId,
        'product_id': productId,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Remove product from wishlist
  Future<void> removeFromWishlist(int productId) async {
    try {
      final wishlist = await fetchWishlist();
      final wishlistId = wishlist['id'];

      await _supabase
          .from('wishlist_items')
          .delete()
          .eq('wishlist_id', wishlistId)
          .eq('product_id', productId);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Check if product is in wishlist
  Future<bool> isInWishlist(int productId) async {
    try {
      final wishlist = await fetchWishlist();
      final List products = wishlist['products'] ?? [];
      return products.any((item) => item['product_id'] == productId);
    } catch (e) {
      return false;
    }
  }

  String _handleError(Object e) {
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
