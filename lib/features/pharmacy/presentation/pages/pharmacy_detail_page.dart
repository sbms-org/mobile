import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/core/providers/product_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/chat_detail_page.dart';
import 'package:servicebook/core/api/chat_api.dart';
import 'package:servicebook/core/providers/chat_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/core/providers/bookmark_provider.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:servicebook/widgets/shared/product_card.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/product_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/providers/review_provider.dart';
import 'package:servicebook/core/models/seller_review_model.dart';
import 'package:servicebook/core/models/review_model.dart';
import 'package:servicebook/features/reviews/presentation/widgets/review_dialog.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/product_details_page.dart';
import 'dart:ui';

class PharmacyDetailPage extends ConsumerStatefulWidget {
  final String sellerId;

  const PharmacyDetailPage({super.key, required this.sellerId});

  @override
  ConsumerState<PharmacyDetailPage> createState() => _PharmacyDetailPageState();
}

class _PharmacyDetailPageState extends ConsumerState<PharmacyDetailPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategoryId;
  String _searchQuery = '';
  int _reviewTabIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        AppToast.error(context, 'Could not launch $url');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pharmacyAsync = ref.watch(pharmacyDetailsProvider(widget.sellerId));
    final l10n = L10n.of(context);

    final productsParams = ProductParams(
      sellerId: widget.sellerId,
      categoryId: _selectedCategoryId,
      search: _searchQuery.isEmpty ? null : _searchQuery,
    );
    final productsAsync = ref.watch(productsProvider(productsParams));
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: pharmacyAsync.when(
        data: (data) {
          final pharmacy = Seller.fromJson(data);
          return RefreshIndicator(
            onRefresh: () async {
              ref.refresh(pharmacyDetailsProvider(widget.sellerId));
              ref.refresh(productsProvider(productsParams));
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                _buildAppBar(context, pharmacy),
                SliverToBoxAdapter(
                  child: _buildPharmacyHeader(context, pharmacy),
                ),
                SliverToBoxAdapter(
                  child: _buildPharmacyStats(context, pharmacy),
                ),
                SliverToBoxAdapter(
                  child: _buildPharmacyContact(context, pharmacy),
                ),
                SliverToBoxAdapter(
                  child: _buildSellerReviewsSection(context, ref, pharmacy),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _FilterHeaderDelegate(
                    child: _buildSearchAndFilter(context, categoriesAsync),
                  ),
                ),
                _buildProductGrid(context, productsAsync),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.danger, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(l10n.failedToLoadServiceProvider),
              TextButton(
                onPressed: () =>
                    ref.refresh(pharmacyDetailsProvider(widget.sellerId)),
                child: Text(l10n.tryAgain),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: pharmacyAsync.hasValue
          ? FloatingActionButton.extended(
              onPressed: () {
                final profile = ref.read(profileProvider).value;
                if (profile == null) {
                  AppToast.error(context, l10n.loginRequiredDesc);
                  return;
                }

                final pharmacy = Seller.fromJson(pharmacyAsync.value!);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ChatDetailPage(otherUserId: pharmacy.userId),
                  ),
                );
              },
              backgroundColor: AppColors.primary,
              icon: const Icon(Iconsax.message_2, color: Colors.white),
              label: Text(
                'Chat with Pharmacist',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildAppBar(BuildContext context, Seller pharmacy) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: Colors.black.withOpacity(0.2),
              child: const BackButton(color: Colors.white),
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.black.withOpacity(0.2),
                child: IconButton(
                  icon: const Icon(
                    Iconsax.share,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    // Implement share logic
                  },
                ),
              ),
            ),
          ),
        ),
        Consumer(
          builder: (context, ref, child) {
            final bookmarksAsync = ref.watch(bookmarkProvider);
            final isBookmarked = bookmarksAsync.maybeWhen(
              data: (items) => items.any((p) => p['id'] == pharmacy.id),
              orElse: () => false,
            );

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: Colors.black.withOpacity(0.2),
                    child: IconButton(
                      icon: Icon(
                        isBookmarked ? Iconsax.archive_1 : Iconsax.archive_add,
                        color: isBookmarked ? Colors.amber : Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        final user = Supabase.instance.client.auth.currentUser;
                        if (user == null) {
                          AppToast.error(
                            context,
                            'Please login to bookmark pharmacies',
                          );
                          return;
                        }
                        ref
                            .read(bookmarkProvider.notifier)
                            .toggleBookmark(pharmacy.toJson());
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (pharmacy.storeBanner != null)
              CachedNetworkImage(
                imageUrl: pharmacy.storeBanner!,
                fit: BoxFit.cover,
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, Color(0xFF00B4D8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    AppColors.background.withOpacity(1.0),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              left: 24,
              right: 24,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: CachedNetworkImage(
                        imageUrl: pharmacy.storeLogo ?? '',
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(
                            Iconsax.hospital,
                            color: AppColors.primary,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                pharmacy.rating.toString(),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pharmacy.storeName,
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPharmacyHeader(BuildContext context, Seller pharmacy) {
    final l10n = L10n.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Iconsax.location,
                size: 16,
                color: AppColors.primary.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pharmacy.businessAddress ?? l10n.officialDistributor,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (pharmacy.latitude != null && pharmacy.longitude != null)
                TextButton.icon(
                  onPressed: () => _launchUrl(
                    'https://www.google.com/maps/search/?api=1&query=${pharmacy.latitude},${pharmacy.longitude}',
                  ),
                  icon: const Icon(Iconsax.direct_right, size: 16),
                  label: Text(
                    'Directions',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: AppColors.primary.withOpacity(0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primary.withOpacity(0.05)),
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
                Row(
                  children: [
                    const Icon(
                      Iconsax.info_circle,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'About Pharmacy',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  pharmacy.storeDescription ?? l10n.defaultServiceProviderDescription,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPharmacyStats(BuildContext context, Seller pharmacy) {
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _buildStatItem(
            l10n.ratingLabel,
            pharmacy.rating.toString(),
            Icons.star_rounded,
            Colors.amber,
          ),
          const SizedBox(width: 12),
          _buildStatItem(
            l10n.reviewsLabel,
            pharmacy.totalReviews.toString(),
            Iconsax.messages,
            Colors.blue,
          ),
          const SizedBox(width: 12),
          _buildStatItem(
            l10n.bookingsLabel,
            pharmacy.totalOrders.toString(),
            Iconsax.bag_tick,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPharmacyContact(BuildContext context, Seller pharmacy) {
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.contactInformation,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (pharmacy.businessPhone != null)
                _buildContactAction(
                  Iconsax.call,
                  'Call',
                  Colors.green,
                  () => _launchUrl('tel:${pharmacy.businessPhone}'),
                ),
              if (pharmacy.businessPhone != null &&
                  pharmacy.businessEmail != null)
                const SizedBox(width: 12),
              if (pharmacy.businessEmail != null)
                _buildContactAction(
                  Iconsax.sms,
                  'Email',
                  Colors.blue,
                  () => _launchUrl('mailto:${pharmacy.businessEmail}'),
                ),
              if (pharmacy.storeSlug.isNotEmpty) ...[
                if (pharmacy.businessPhone != null ||
                    pharmacy.businessEmail != null)
                  const SizedBox(width: 12),
                _buildContactAction(
                  Iconsax.global,
                  'Website',
                  AppColors.primary,
                  () =>
                      _launchUrl('https://${pharmacy.storeSlug}.servicebook.et'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (pharmacy.businessAddress != null ||
              pharmacy.businessRegistration != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.primary.withOpacity(0.05)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  if (pharmacy.businessAddress != null)
                    _buildContactRow(
                      Iconsax.location,
                      pharmacy.businessAddress!,
                    ),
                  if (pharmacy.businessPhone != null)
                    _buildContactRow(
                      Iconsax.call,
                      pharmacy.businessPhone!,
                      trailing: IconButton(
                        icon: const Icon(Iconsax.copy, size: 18),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: pharmacy.businessPhone!),
                          );
                          AppToast.success(
                            context,
                            'Phone number copied to clipboard',
                          );
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  _buildContactRow(Iconsax.clock, 'Open: 08:00 AM - 10:00 PM'),
                  if (pharmacy.businessRegistration != null)
                    _buildContactRow(
                      Iconsax.verify,
                      'License: ${pharmacy.businessRegistration}',
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactAction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text, {Widget? trailing}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary.withOpacity(0.7)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildSellerReviewsSection(BuildContext context, WidgetRef ref, Seller pharmacy) {
    final l10n = L10n.of(context);
    final sellerReviewsAsync = ref.watch(sellerReviewsProvider(pharmacy.id));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Iconsax.star, size: 20, color: Colors.amber.shade600),
              const SizedBox(width: 8),
              Text(
                'Reviews & Ratings',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Rating overview card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary.withValues(alpha: 0.08), AppColors.primary.withValues(alpha: 0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(
                      pharmacy.rating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) => Icon(
                        Icons.star,
                        size: 16,
                        color: i < pharmacy.rating.round() ? Colors.amber : Colors.grey.shade300,
                      )),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pharmacy.totalReviews} reviews',
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: List.generate(5, (index) {
                      final starCount = 5 - index;
                      final progress = (starCount == 5) ? 0.7 : (starCount == 4 ? 0.2 : 0.05);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Text('$starCount', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    starCount >= 4 ? Colors.amber : Colors.grey.shade400,
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Review type toggle
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _reviewTabIndex = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _reviewTabIndex == 0 ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _reviewTabIndex == 0
                            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.hospital, size: 16, color: _reviewTabIndex == 0 ? AppColors.primary : Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            'Pharmacy Reviews',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _reviewTabIndex == 0 ? AppColors.primary : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _reviewTabIndex = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _reviewTabIndex == 1 ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _reviewTabIndex == 1
                            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.box, size: 16, color: _reviewTabIndex == 1 ? AppColors.primary : Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            'Product Reviews',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _reviewTabIndex == 1 ? AppColors.primary : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Content based on selected tab
          if (_reviewTabIndex == 0) ...[
            _buildPharmacyReviewsContent(context, ref, pharmacy, sellerReviewsAsync),
          ] else ...[
            _buildProductReviewsContent(context, ref, pharmacy),
          ],
        ],
      ),
    );
  }

  Widget _buildPharmacyReviewsContent(
    BuildContext context,
    WidgetRef ref,
    Seller pharmacy,
    AsyncValue<List<SellerReview>> sellerReviewsAsync,
  ) {
    return Column(
      children: [
        Consumer(
          builder: (context, ref, _) {
            final hasReviewedAsync = ref.watch(hasReviewedSellerProvider(pharmacy.id));
            final canReviewAsync = ref.watch(canReviewSellerProvider(pharmacy.id));

            return hasReviewedAsync.when(
              data: (hasReviewed) {
                if (hasReviewed) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 16, color: Colors.green.shade600),
                        const SizedBox(width: 6),
                        Text('You reviewed this pharmacy',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.green.shade700)),
                      ],
                    ),
                  );
                }
                return canReviewAsync.when(
                  data: (canReview) => canReview
                      ? SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _promptSellerReview(context, ref, pharmacy),
                            icon: const Icon(Iconsax.edit, size: 18),
                            label: Text('Write a Review',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            );
          },
        ),
        const SizedBox(height: 16),
        sellerReviewsAsync.when(
          data: (reviews) => reviews.isEmpty
              ? _buildEmptyReviews('No pharmacy reviews yet')
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const Divider(height: 24),
                  itemBuilder: (context, index) => _buildReviewCard(
                    avatar: reviews[index].user?.profilePictureUrl,
                    name: '${reviews[index].user?.firstName ?? 'User'} ${reviews[index].user?.lastName ?? ''}',
                    rating: reviews[index].rating,
                    date: reviews[index].createdAt,
                    comment: reviews[index].comment,
                  ),
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Text('Error loading reviews',
              style: GoogleFonts.poppins(color: Colors.red, fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildProductReviewsContent(BuildContext context, WidgetRef ref, Seller pharmacy) {
    return Consumer(
      builder: (context, ref, _) {
        // We'll show product reviews lazily — fetch all products for this pharmacy and their reviews
        final params = ProductParams(sellerId: pharmacy.id, isPublished: true);
        final productsAsync = ref.watch(productsProvider(params));

        return productsAsync.when(
          data: (data) {
            final productsJson = data['products'] as List;
            final products = productsJson.map((e) => Product.fromJson(e)).toList();

            if (products.isEmpty) {
              return _buildEmptyReviews('No products yet');
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, __) => const Divider(height: 16),
              itemBuilder: (context, index) {
                final product = products[index];
                return _buildProductReviewCard(context, ref, product);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('$err', style: GoogleFonts.poppins(fontSize: 12)),
        );
      },
    );
  }

  Widget _buildProductReviewCard(BuildContext context, WidgetRef ref, Product product) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailsPage(productId: product.id),
                ),
              );
            },
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 48, height: 48,
                    color: Colors.grey.shade100,
                    child: product.images != null && (product.images as List).isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: (product.images as List).first is Map
                                ? ((product.images as List).first as Map)['url'] ?? ''
                                : (product.images as List).first.toString(),
                            fit: BoxFit.cover,
                          )
                        : const Icon(Iconsax.box, color: AppColors.primary, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
                      Row(
                        children: [
                          Row(
                            children: List.generate(5, (i) => Icon(
                              Icons.star, size: 10,
                              color: i < product.rating.round() ? Colors.amber : Colors.grey.shade300,
                            )),
                          ),
                          const SizedBox(width: 4),
                          Text('(${product.reviewCount})', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({
    String? avatar,
    required String name,
    required int rating,
    required DateTime date,
    String? comment,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: avatar != null ? NetworkImage(avatar) : null,
              child: avatar == null ? const Icon(Icons.person, size: 18) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
                  Row(
                    children: [
                      Row(
                        children: List.generate(5, (i) => Icon(
                          Icons.star, size: 11,
                          color: i < rating ? Colors.amber : Colors.grey.shade300,
                        )),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('MMM dd, yyyy').format(date),
                        style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (comment != null && comment.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(comment, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
        ],
      ],
    );
  }

  Widget _buildEmptyReviews(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(Iconsax.message_notif, size: 40, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(message, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Future<void> _promptSellerReview(BuildContext context, WidgetRef ref, Seller pharmacy) async {
    final result = await showReviewDialog(context, title: 'Rate this Pharmacy');
    if (result == null || !context.mounted) return;

    // Find a delivered order from this seller
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final orderData = await Supabase.instance.client
          .from('orders')
          .select('id')
          .eq('user_id', user.id)
          .eq('order_status', 'delivered')
          .order('created_at', ascending: false)
          .limit(1)
          .single();

      final orderId = orderData['id'] as String;

      await ref.read(sellerReviewNotifierProvider.notifier).addSellerReview(
        sellerId: pharmacy.id,
        orderId: orderId,
        rating: result['rating'],
        comment: result['comment'],
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted successfully')),
        );
        ref.invalidate(sellerReviewsProvider(pharmacy.id));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Widget _buildSearchAndFilter(
    BuildContext context,
    AsyncValue<List<Category>> categoriesAsync,
  ) {
    final l10n = L10n.of(context);
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: l10n.searchInServiceProvider,
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                        prefixIcon: const Icon(
                          Iconsax.search_normal,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (categoriesAsync.hasValue) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                scrollDirection: Axis.horizontal,
                itemCount: categoriesAsync.value!.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0)
                    return _buildCategoryChip(null, l10n.allServices);
                  final cat = categoriesAsync.value![index - 1];
                  return _buildCategoryChip(cat.id, cat.name);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String? id, String label) {
    final isSelected = _selectedCategoryId == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategoryId = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? null : Border.all(color: Colors.grey.shade200),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid(
    BuildContext context,
    AsyncValue<Map<String, dynamic>> productsAsync,
  ) {
    final l10n = L10n.of(context);
    return productsAsync.when(
      data: (data) {
        final List productsJson = data['products'];
        final products = productsJson.map((e) => Product.fromJson(e)).toList();

        if (products.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(
                children: [
                  Icon(Iconsax.box, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noServicesFound,
                    style: GoogleFonts.poppins(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 0.75,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => ProductCard(product: products[index]),
              childCount: products.length,
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40.0),
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (err, stack) =>
          SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
    );
  }
}

class _FilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FilterHeaderDelegate({required this.child});

  @override
  double get minExtent => 124;
  @override
  double get maxExtent => 124;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _FilterHeaderDelegate oldDelegate) => true;
}
