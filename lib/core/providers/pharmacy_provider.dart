import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../api/pharmacy_api.dart';
import 'package:servicebook/core/providers/location_provider.dart';

final pharmaciesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final pharmacyApi = ref.watch(pharmacyApiProvider);
  return pharmacyApi.fetchAllPharmacies();
});

final nearbyPharmaciesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final pharmacyApi = ref.watch(pharmacyApiProvider);
  final location = ref.watch(locationProvider);

  if (location.position == null) return [];

  return pharmacyApi.fetchNearbyPharmacies(
    latitude: location.position!.latitude,
    longitude: location.position!.longitude,
    radiusInKm: 10.0,
  );
});

final pharmacyDetailsProvider =
    FutureProvider.family<Map<String, dynamic>, String>((
      ref,
      pharmacyId,
    ) async {
      final pharmacyApi = ref.watch(pharmacyApiProvider);
      return pharmacyApi.getPharmacyById(pharmacyId);
    });
