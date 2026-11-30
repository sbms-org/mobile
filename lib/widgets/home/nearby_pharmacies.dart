import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/core/providers/location_provider.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/pharmacies_map_page.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/pharmacy_detail_page.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:servicebook/core/providers/bookmark_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class NearbyPharmaciesSection extends ConsumerWidget {
  const NearbyPharmaciesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pharmaciesAsync = ref.watch(nearbyPharmaciesProvider);
    final l10n = L10n.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.nearbyServiceProviders,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PharmaciesMapPage(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    const Icon(Iconsax.map, size: 16),
                    const SizedBox(width: 4),
                    Text(l10n.viewOnMap),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ref.watch(locationProvider).errorMessage != null
              ? Center(child: Text(ref.watch(locationProvider).errorMessage!))
              : pharmaciesAsync.when(
                  data: (pharmacies) {
                    if (pharmacies.isEmpty) {
                      return Center(
                        child: Text(l10n.noServiceProvidersFoundNearby),
                      );
                    }
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: pharmacies.length,
                      itemBuilder: (context, index) {
                        final pharmacy = pharmacies[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PharmacyDetailPage(
                                  sellerId: pharmacy['id'],
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 160,
                            margin: const EdgeInsets.only(right: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.cardBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                      child: CachedNetworkImage(
                                        imageUrl: pharmacy['store_logo'] ?? '',
                                        height: 100,
                                        width: 160,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            Container(color: AppColors.surface),
                                        errorWidget: (context, url, error) =>
                                            Container(
                                              color: AppColors.surface,
                                              child: const Icon(
                                                Iconsax.hospital,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                      ),
                                    ),
                                    // Bookmark Button
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Consumer(
                                        builder: (context, ref, child) {
                                          final bookmarksAsync = ref.watch(bookmarkProvider);
                                          final isBookmarked = bookmarksAsync.maybeWhen(
                                            data: (items) => items.any((p) => p['id'] == pharmacy['id']),
                                            orElse: () => false,
                                          );
                                          return GestureDetector(
                                            onTap: () => ref.read(bookmarkProvider.notifier).toggleBookmark(pharmacy),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(0.9),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                isBookmarked ? Iconsax.archive_1 : Iconsax.archive_add,
                                                size: 14,
                                                color: isBookmarked ? AppColors.primary : AppColors.textSecondary,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pharmacy['store_name'],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(
                                            Iconsax.location,
                                            size: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              pharmacy['business_address'] ??
                                                  l10n.noAddress,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                fontSize: 10,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text(l10n.error(err.toString()))),
                ),
        ),
      ],
    );
  }
}
