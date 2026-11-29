import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../api/review_api.dart';
import '../models/review_model.dart';
import '../models/seller_review_model.dart';

// ────────── Product Reviews ──────────

final productReviewsProvider = FutureProvider.family<List<Review>, String>((ref, productId) async {
  final api = ref.watch(reviewApiProvider);
  final data = await api.fetchProductReviews(productId);
  return data.map((json) => Review.fromJson(json)).toList();
});

final reviewNotifierProvider = StateNotifierProvider<ReviewNotifier, AsyncValue<void>>((ref) {
  return ReviewNotifier(ref.watch(reviewApiProvider), ref);
});

class ReviewNotifier extends StateNotifier<AsyncValue<void>> {
  final ReviewApi _api;
  final Ref _ref;

  ReviewNotifier(this._api, this._ref) : super(const AsyncValue.data(null));

  Future<void> addReview({
    required String productId,
    required int rating,
    String? comment,
    String? orderId,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _api.createReview(
        productId: productId,
        rating: rating,
        comment: comment,
        orderId: orderId,
      );
      state = const AsyncValue.data(null);
      _ref.invalidate(productReviewsProvider(productId));
      _ref.invalidate(userProductReviewsProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// User's own product reviews (with product name)
final userProductReviewsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(reviewApiProvider);
  return api.fetchUserProductReviews();
});

/// Products user can review (delivered, not yet reviewed)
final reviewableProductsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(reviewApiProvider);
  return api.fetchReviewableProducts();
});

/// Current user's can-review status for a specific product
final canReviewProductProvider = FutureProvider.family<bool, String>((ref, productId) async {
  final api = ref.watch(reviewApiProvider);
  return api.canReviewProduct(productId);
});

/// Current user's has-reviewed status for a specific product
final hasReviewedProductProvider = FutureProvider.family<bool, String>((ref, productId) async {
  final api = ref.watch(reviewApiProvider);
  return api.hasReviewedProduct(productId);
});

// ────────── Seller Reviews ──────────

/// Reviews for a specific seller
final sellerReviewsProvider = FutureProvider.family<List<SellerReview>, String>((ref, sellerId) async {
  final api = ref.watch(reviewApiProvider);
  final data = await api.fetchSellerReviews(sellerId);
  return data.map((json) => SellerReview.fromJson(json)).toList();
});

/// User's own seller reviews (with store name)
final userSellerReviewsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(reviewApiProvider);
  return api.fetchUserSellerReviews();
});

/// Sellers user can review (ordered from delivered, not yet reviewed)
final reviewableSellersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(reviewApiProvider);
  return api.fetchReviewableSellers();
});

/// Current user's can-review status for a specific seller
final canReviewSellerProvider = FutureProvider.family<bool, String>((ref, sellerId) async {
  final api = ref.watch(reviewApiProvider);
  return api.canReviewSeller(sellerId);
});

/// Current user's has-reviewed status for a specific seller
final hasReviewedSellerProvider = FutureProvider.family<bool, String>((ref, sellerId) async {
  final api = ref.watch(reviewApiProvider);
  return api.hasReviewedSeller(sellerId);
});

final sellerReviewNotifierProvider = StateNotifierProvider<SellerReviewNotifier, AsyncValue<void>>((ref) {
  return SellerReviewNotifier(ref.watch(reviewApiProvider), ref);
});

class SellerReviewNotifier extends StateNotifier<AsyncValue<void>> {
  final ReviewApi _api;
  final Ref _ref;

  SellerReviewNotifier(this._api, this._ref) : super(const AsyncValue.data(null));

  Future<void> addSellerReview({
    required String sellerId,
    required String orderId,
    required int rating,
    String? comment,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _api.createSellerReview(
        sellerId: sellerId,
        orderId: orderId,
        rating: rating,
        comment: comment,
      );
      state = const AsyncValue.data(null);
      _ref.invalidate(sellerReviewsProvider(sellerId));
      _ref.invalidate(userSellerReviewsProvider);
      _ref.invalidate(reviewableSellersProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// Combined: all user reviews (product + seller)
final userAllReviewsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final productResult = await ref.read(userProductReviewsProvider.future);
  final sellerResult = await ref.read(userSellerReviewsProvider.future);
  final rpResult = await ref.read(reviewableProductsProvider.future);
  final rsResult = await ref.read(reviewableSellersProvider.future);

  return {
    'productReviews': productResult,
    'sellerReviews': sellerResult,
    'reviewableProducts': rpResult,
    'reviewableSellers': rsResult,
  };
});
