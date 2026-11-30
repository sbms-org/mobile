import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/core/providers/location_provider.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/pharmacy_detail_page.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:servicebook/core/services/location_service.dart';
import 'package:servicebook/core/providers/bookmark_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final pharmacySearchProvider = StateProvider<String>((ref) => '');

class PharmacyCatalogPage extends ConsumerWidget {
  const PharmacyCatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pharmaciesAsync = ref.watch(pharmaciesProvider);
    final locationState = ref.watch(locationProvider);
    final searchQuery = ref.watch(pharmacySearchProvider).toLowerCase();
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, ref, locationState),
          _buildLocationBanner(context, locationState),
          pharmaciesAsync.when(
            data: (data) {
              var pharmacies = data.map((e) => Seller.fromJson(e)).toList();

              // Filter by search query
              if (searchQuery.isNotEmpty) {
                pharmacies = pharmacies
                    .where(
                      (p) =>
                          p.storeName.toLowerCase().contains(searchQuery) ||
                          (p.businessAddress?.toLowerCase().contains(
                                searchQuery,
                              ) ??
                              false),
                    )
                    .toList();
              }

              // Filter if location is enabled (e.g., only same city or within 50km)
              // For now, sorting by distance is more useful than hiding
              if (locationState.position != null) {
                pharmacies.sort((a, b) {
                  final distA = (a.latitude == null || a.longitude == null)
                      ? double.infinity
                      : LocationService.calculateDistance(
                          locationState.position!.latitude,
                          locationState.position!.longitude,
                          a.latitude!,
                          a.longitude!,
                        );
                  final distB = (b.latitude == null || b.longitude == null)
                      ? double.infinity
                      : LocationService.calculateDistance(
                          locationState.position!.latitude,
                          locationState.position!.longitude,
                          b.latitude!,
                          b.longitude!,
                        );
                  return distA.compareTo(distB);
                });
              }

              if (pharmacies.isEmpty) {
                return SliverToBoxAdapter(
                  child: _buildEmptyState(
                    searchQuery.isNotEmpty
                        ? l10n.noMatchesFound
                        : l10n.noServiceProvidersAvailable,
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final pharmacy = pharmacies[index];
                    double? distance;
                    if (locationState.position != null &&
                        pharmacy.latitude != null &&
                        pharmacy.longitude != null) {
                      distance =
                          LocationService.calculateDistance(
                            locationState.position!.latitude,
                            locationState.position!.longitude,
                            pharmacy.latitude!,
                            pharmacy.longitude!,
                          ) /
                          1000;
                    }

                    return _buildPremiumPharmacyCard(
                      context,
                      pharmacy,
                      distance,
                    );
                  }, childCount: pharmacies.length),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) =>
                SliverFillRemaining(child: Center(child: Text('Error: $err'))),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(
    BuildContext context,
    WidgetRef ref,
    dynamic locationState,
  ) {
    final l10n = L10n.of(context);
    return SliverAppBar(
      expandedHeight: 140,
      floating: true,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      // surfaceTintColor: Colors.transparent,
      backgroundColor: AppColors.primary,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        l10n.nearbyServiceProviders,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: AppColors.primary,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              onChanged: (value) =>
                  ref.read(pharmacySearchProvider.notifier).state = value,
              decoration: InputDecoration(
                icon: const Icon(
                  Iconsax.search_normal,
                  color: AppColors.primary,
                  size: 20,
                ),
                border: InputBorder.none,
                hintText: l10n.searchByLocationOrName,
                hintStyle: GoogleFonts.poppins(
                  color: Colors.grey.shade400,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationBanner(BuildContext context, dynamic locationState) {
    final l10n = L10n.of(context);
    if (locationState.position == null)
      return const SliverToBoxAdapter(child: SizedBox());

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.accentLight.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            const Icon(
              Iconsax.location_tick,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.showingServiceProvidersNearYou,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      height: 400,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.hospital, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          Text(
            message,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumPharmacyCard(
    BuildContext context,
    Seller pharmacy,
    double? distance,
  ) {
    final l10n = L10n.of(context);
    final bool isNearby =
        distance != null &&
        distance < 10.0; // Assume within 10km is strongly nearby

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: isNearby
            ? Border.all(color: AppColors.primary.withOpacity(0.5), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PharmacyDetailPage(sellerId: pharmacy.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Image
              Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: pharmacy.storeLogo ?? '',
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey.shade100),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade100,
                        child: const Icon(
                          Iconsax.hospital,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Consumer(
                        builder: (context, ref, child) {
                          final bookmarksAsync = ref.watch(bookmarkProvider);
                          final isBookmarked = bookmarksAsync.maybeWhen(
                            data: (items) =>
                                items.any((p) => p['id'] == pharmacy.id),
                            orElse: () => false,
                          );
                          return GestureDetector(
                            onTap: () {
                              final user = Supabase.instance.client.auth.currentUser;
                              if (user == null) {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Login Required'),
                                    content: const Text('Please log in to bookmark your favorite pharmacies.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          // Navigation to Auth handled by UI
                                        },
                                        child: const Text('Login'),
                                      ),
                                    ],
                                  ),
                                );
                                return;
                              }
                              ref
                                  .read(bookmarkProvider.notifier)
                                  .toggleBookmark(pharmacy.toJson());
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isBookmarked
                                    ? Iconsax.archive_1
                                    : Iconsax.archive_add,
                                size: 12,
                                color: isBookmarked
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: 16),
              // Right: Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            pharmacy.storeName,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isNearby)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.nearbyLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          pharmacy.rating.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' (${pharmacy.totalReviews})',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Iconsax.location,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            pharmacy.businessAddress ?? 'N/A',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (distance != null)
                      Row(
                        children: [
                          const Icon(
                            Iconsax.routing,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.kmAway(distance.toStringAsFixed(1)),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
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
      ),
    );
  }
}
