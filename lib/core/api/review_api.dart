import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reviewApiProvider = Provider<ReviewApi>(
  (ref) => ReviewApi(Supabase.instance.client),
);

class ReviewApi {
  final SupabaseClient _supabase;

  ReviewApi(this._supabase);

  // ────────── Product Reviews ──────────

  /// Fetch reviews for a product
  Future<List<Map<String, dynamic>>> fetchProductReviews(String productId) async {
    try {
      final data = await _supabase
          .from('reviews')
          .select('*, user:profiles(first_name, last_name, profile_picture_url)')
          .eq('product_id', productId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Check if user can review a product (must have ordered it delivered)
  Future<bool> canReviewProduct(String productId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;
      final result = await _supabase.rpc('has_ordered_product', params: {
        'p_user_id': user.id,
        'p_product_id': productId,
      });
      return result == true;
    } catch (e) {
      return false;
    }
  }

  /// Check if user already reviewed a product
  Future<bool> hasReviewedProduct(String productId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return true;
      final existing = await _supabase
          .from('reviews')
          .select('id')
          .eq('product_id', productId)
          .eq('user_id', user.id)
          .maybeSingle();
      return existing != null;
    } catch (_) {
      return true;
    }
  }

  /// Create a product review (with ordering check)
  Future<Map<String, dynamic>> createReview({
    required String productId,
    required int rating,
    String? comment,
    String? orderId,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final canReview = await canReviewProduct(productId);
      if (!canReview) throw 'You must purchase this product before reviewing';

      final existing = await _supabase
          .from('reviews')
          .select()
          .eq('product_id', productId)
          .eq('user_id', user.id)
          .maybeSingle();

      if (existing != null) throw 'You have already reviewed this product';

      final insert = <String, dynamic>{
        'product_id': productId,
        'user_id': user.id,
        'rating': rating,
        'comment': comment,
      };
      if (orderId != null) insert['order_id'] = orderId;

      final data = await _supabase
          .from('reviews')
          .insert(insert)
          .select()
          .single();

      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update a product review
  Future<Map<String, dynamic>> updateReview({
    required String reviewId,
    int? rating,
    String? comment,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final updates = <String, dynamic>{};
      if (rating != null) updates['rating'] = rating;
      if (comment != null) updates['comment'] = comment;
      updates['updated_at'] = DateTime.now().toIso8601String();

      final data = await _supabase
          .from('reviews')
          .update(updates)
          .eq('id', reviewId)
          .eq('user_id', user.id)
          .select()
          .single();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a product review
  Future<void> deleteReview(String reviewId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      await _supabase
          .from('reviews')
          .delete()
          .eq('id', reviewId)
          .eq('user_id', user.id);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch all product reviews by current user (with product name)
  Future<List<Map<String, dynamic>>> fetchUserProductReviews() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final data = await _supabase
          .from('reviews')
          .select('*, user:profiles(first_name, last_name, profile_picture_url), product:products(name)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch delivered products the user hasn't reviewed yet
  Future<List<Map<String, dynamic>>> fetchReviewableProducts() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      // Fetch delivered order items
      final items = await _supabase
          .from('order_items')
          .select('*, product:products(name, id, images), order_id')
          .eq('order.user_id', user.id)
          .eq('order.order_status', 'delivered');

      // Fetch already reviewed product IDs
      final reviewedData = await _supabase
          .from('reviews')
          .select('product_id')
          .eq('user_id', user.id);

      final reviewedIds = (reviewedData as List)
          .map((r) => r['product_id'] as String)
          .toSet();

      // Filter out already reviewed products
      final results = (items as List).where((item) {
        final productId = item['product_id'] as String?;
        return productId != null && !reviewedIds.contains(productId);
      }).toList();

      return results.cast<Map<String, dynamic>>();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ────────── Seller Reviews ──────────

  /// Fetch reviews for a seller (pharmacy)
  Future<List<Map<String, dynamic>>> fetchSellerReviews(String sellerId) async {
    try {
      final data = await _supabase
          .from('seller_reviews')
          .select('*, user:profiles(first_name, last_name, profile_picture_url)')
          .eq('seller_id', sellerId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Check if user can review a seller (must have ordered from them delivered)
  Future<bool> canReviewSeller(String sellerId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;
      final result = await _supabase.rpc('has_ordered_from_seller', params: {
        'p_user_id': user.id,
        'p_seller_id': sellerId,
      });
      return result == true;
    } catch (e) {
      return false;
    }
  }

  /// Check if user already reviewed a seller
  Future<bool> hasReviewedSeller(String sellerId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return true;
      final existing = await _supabase
          .from('seller_reviews')
          .select('id')
          .eq('seller_id', sellerId)
          .eq('user_id', user.id)
          .maybeSingle();
      return existing != null;
    } catch (_) {
      return true;
    }
  }

  /// Create a seller review (RLS will enforce ordering check + uniqueness)
  Future<Map<String, dynamic>> createSellerReview({
    required String sellerId,
    required String orderId,
    required int rating,
    String? comment,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final data = await _supabase
          .from('seller_reviews')
          .insert({
            'seller_id': sellerId,
            'user_id': user.id,
            'order_id': orderId,
            'rating': rating,
            'comment': comment,
          })
          .select()
          .single();

      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update a seller review
  Future<Map<String, dynamic>> updateSellerReview({
    required String reviewId,
    int? rating,
    String? comment,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final updates = <String, dynamic>{};
      if (rating != null) updates['rating'] = rating;
      if (comment != null) updates['comment'] = comment;
      updates['updated_at'] = DateTime.now().toIso8601String();

      final data = await _supabase
          .from('seller_reviews')
          .update(updates)
          .eq('id', reviewId)
          .eq('user_id', user.id)
          .select()
          .single();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a seller review
  Future<void> deleteSellerReview(String reviewId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      await _supabase
          .from('seller_reviews')
          .delete()
          .eq('id', reviewId)
          .eq('user_id', user.id);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch all seller reviews by current user (with store name)
  Future<List<Map<String, dynamic>>> fetchUserSellerReviews() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final data = await _supabase
          .from('seller_reviews')
          .select('*, user:profiles(first_name, last_name, profile_picture_url), seller:sellers(store_name, store_logo)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch delivered orders with sellers the user hasn't reviewed yet
  Future<List<Map<String, dynamic>>> fetchReviewableSellers() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final data = await _supabase
          .from('orders')
          .select('*, items:order_items(seller:sellers(id, store_name, store_logo))')
          .eq('user_id', user.id)
          .eq('order_status', 'delivered');

      final List<Map<String, dynamic>> results = [];
      final reviewedSellers = <String>{};

      for (final order in data) {
        final items = order['items'] as List? ?? [];
        for (final item in items) {
          final seller = item['seller'] as Map<String, dynamic>?;
          if (seller == null) continue;
          final sellerId = seller['id'] as String;
          if (reviewedSellers.contains(sellerId)) continue;

          final hasReviewed = await _supabase
              .from('seller_reviews')
              .select('id')
              .eq('seller_id', sellerId)
              .eq('user_id', user.id)
              .maybeSingle();

          if (hasReviewed == null) {
            reviewedSellers.add(sellerId);
            results.add({
              'seller': seller,
              'order_id': order['id'],
            });
          }
        }
      }

      return results;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ────────── Error handling ──────────

  String _handleError(Object e) {
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
