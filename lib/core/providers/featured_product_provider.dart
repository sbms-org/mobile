import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/featured_product_api.dart';
import '../api/product_api.dart';
import '../services/subscription_service.dart';

final subscriptionServiceProvider = Provider<SubscriptionService>(
  (ref) => SubscriptionService(),
);

final subscriptionStatusProvider =
    FutureProvider.family<Map<String, dynamic>?, String>(
  (ref, pharmacyId) async {
    final service = ref.read(subscriptionServiceProvider);
    return service.getActiveSubscription(pharmacyId);
  },
);

final subscriptionHistoryProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, pharmacyId) async {
    final service = ref.read(subscriptionServiceProvider);
    return service.getSubscriptionHistory(pharmacyId);
  },
);

final isPharmacySubscribedProvider =
    FutureProvider.family<bool, String>(
  (ref, pharmacyId) async {
    final service = ref.read(subscriptionServiceProvider);
    return service.isPharmacySubscribed(pharmacyId);
  },
);

final sellerFeaturedProductsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, pharmacyId) async {
    final api = ref.read(featuredProductApiProvider);
    return api.getSellerFeaturedProducts(pharmacyId);
  },
);

final activeFeaturedCountProvider =
    FutureProvider.family<int, String>(
  (ref, pharmacyId) async {
    final api = ref.read(featuredProductApiProvider);
    return api.getActiveFeaturedCount(pharmacyId);
  },
);

final featuredProductPricingProvider = Provider<List<Map<String, dynamic>>>(
  (ref) {
    final api = ref.read(featuredProductApiProvider);
    return api.getPricingPlans();
  },
);
