import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartApiProvider = Provider<CartApi>(
  (ref) => CartApi(Supabase.instance.client),
);

class CartApi {
  final SupabaseClient _supabase;

  CartApi(this._supabase);

  /// Fetch user's cart with items and product details
  Future<Map<String, dynamic>?> fetchCart() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final cart = await _supabase
          .from('carts')
          .select('*, items:cart_items(*, product:products(*, sellers(id, user_id, store_name, store_slug, store_logo)), variant:variant_combinations(*))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (cart == null) {
        // Create cart if doesn't exist
        return await createCart();
      }

      return cart;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Create a new cart for current user
  Future<Map<String, dynamic>> createCart() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final data = await _supabase
          .from('carts')
          .insert({'user_id': user.id})
          .select()
          .single();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Add item to cart
  Future<void> addToCart({
    required int productId,
    int? variantCombinationId,
    int quantity = 1,
  }) async {
    try {
      final cart = await fetchCart();
      if (cart == null) throw 'Failed to fetch cart';

      final cartId = cart['id'];

      // Check if item exists
      final existing = await _supabase
          .from('cart_items')
          .select()
          .eq('cart_id', cartId)
          .eq('product_id', productId)
          .maybeSingle();

      if (existing != null) {
        // Update quantity
        await _supabase
            .from('cart_items')
            .update({'quantity': existing['quantity'] + quantity})
            .eq('id', existing['id']);
      } else {
        // Insert new item
        await _supabase.from('cart_items').insert({
          'cart_id': cartId,
          'product_id': productId,
          'variant_combination_id': variantCombinationId,
          'quantity': quantity,
        });
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity(int itemId, int quantity) async {
    try {
      await _supabase
          .from('cart_items')
          .update({'quantity': quantity})
          .eq('id', itemId);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Remove item from cart
  Future<void> removeFromCart(int itemId) async {
    try {
      await _supabase.from('cart_items').delete().eq('id', itemId);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Clear entire cart
  Future<void> clearCart() async {
    try {
      final cart = await fetchCart();
      if (cart == null) return;

      await _supabase.from('cart_items').delete().eq('cart_id', cart['id']);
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
