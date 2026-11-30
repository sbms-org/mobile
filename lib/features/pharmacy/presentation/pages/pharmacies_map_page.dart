import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:servicebook/core/providers/location_provider.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/pharmacy_detail_page.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PharmaciesMapPage extends ConsumerStatefulWidget {
  const PharmaciesMapPage({super.key});

  @override
  ConsumerState<PharmaciesMapPage> createState() => _PharmaciesMapPageState();
}

class _PharmaciesMapPageState extends ConsumerState<PharmaciesMapPage> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final locationState = ref.watch(locationProvider);
    final pharmaciesAsync = ref.watch(nearbyPharmaciesProvider);

    if (locationState.position == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final initialCenter = LatLng(
      locationState.position!.latitude,
      locationState.position!.longitude,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.nearbyServiceProvidersMap),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: pharmaciesAsync.when(
        data: (pharmacies) {
          final List<Marker> markers = [];

          // User position marker
          markers.add(
            Marker(
              point: initialCenter,
              width: 40,
              height: 40,
              child: const Icon(
                Icons.person_pin_circle,
                color: Colors.blue,
                size: 40,
              ),
            ),
          );

          for (final pharmacy in pharmacies) {
            if (pharmacy['latitude'] != null && pharmacy['longitude'] != null) {
              markers.add(
                Marker(
                  point: LatLng(
                    (pharmacy['latitude'] as num).toDouble(),
                    (pharmacy['longitude'] as num).toDouble(),
                  ),
                  width: 50,
                  height: 50,
                  child: GestureDetector(
                    onDoubleTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PharmacyDetailPage(sellerId: pharmacy['id']),
                      ),
                    ),
                    onTap: () {
                      _showPharmacyPreview(context, pharmacy);
                    },
                    child: const Icon(
                      Iconsax.hospital,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  ),
                ),
              );
            }
          }

          return FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: initialCenter, initialZoom: 14),
            children: [
              TileLayer(
                urlTemplate:
                    "https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=OXGDnCyEJ8tiuGk90AKp",
                userAgentPackageName: 'com.blackginger.servicebook',
              ),
              MarkerLayer(markers: markers),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'MapTiler',
                    onTap: () {}, // Optional
                  ),
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(l10n.error(err.toString()))),
      ),
    );
  }

  void _showPharmacyPreview(
    BuildContext context,
    Map<String, dynamic> pharmacy,
  ) {
    final l10n = L10n.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (pharmacy['store_logo'] != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      pharmacy['store_logo'],
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Iconsax.hospital,
                      color: AppColors.primary,
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pharmacy['store_name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        pharmacy['business_address'] ?? l10n.noAddress,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PharmacyDetailPage(sellerId: pharmacy['id']),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(l10n.viewDetails),
            ),
          ],
        ),
      ),
    );
  }
}
