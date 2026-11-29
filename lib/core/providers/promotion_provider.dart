import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/promotion_api.dart';
import '../api/offer_api.dart';
import '../models/promotion_model.dart';
import '../utils/logger.dart';

final activePromotionsProvider = FutureProvider<List<Promotion>>((ref) async {
  final api = ref.watch(promotionApiProvider);
  final data = await api.fetchActivePromotions();
  AppLogger.i('activePromotionsProvider: ${data.length} promotions');
  return data.map((e) => Promotion.fromJson(e)).toList();
});

final promotionDetailsProvider =
    FutureProvider.family<Promotion, String>((ref, id) async {
  final api = ref.watch(promotionApiProvider);
  final data = await api.getPromotionById(id);
  return Promotion.fromJson(data);
});

final activeOffersProvider = FutureProvider<List<OfferProduct>>((ref) async {
  final api = ref.watch(offerApiProvider);
  final data = await api.fetchActiveOffers();
  AppLogger.i('activeOffersProvider: ${data.length} offers');
  final offers = data.map((e) => OfferProduct.fromJson(e)).toList();
  AppLogger.i('activeOffersProvider: parsed ${offers.length} offers');
  return offers;
});

final activeOffersMapProvider = Provider<Map<String, OfferProduct>>((ref) {
  final offersAsync = ref.watch(activeOffersProvider);
  return offersAsync.when(
    data: (offers) => {for (var o in offers) o.productId: o},
    loading: () => const {},
    error: (_, __) => const {},
  );
});

final offersByPromotionProvider =
    FutureProvider.family<List<OfferProduct>, String>((ref, promotionId) async {
  final api = ref.watch(offerApiProvider);
  final data = await api.getOffersByPromotion(promotionId);
  return data.map((e) => OfferProduct.fromJson(e)).toList();
});

final offersByProductProvider =
    FutureProvider.family<List<OfferProduct>, String>((ref, productId) async {
  final api = ref.watch(offerApiProvider);
  final data = await api.getOffersByProduct(productId);
  return data.map((e) => OfferProduct.fromJson(e)).toList();
});
