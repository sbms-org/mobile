import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/review_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/models/review_model.dart';
import '../../../../core/models/seller_review_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/review_dialog.dart';

class MyReviewsPage extends ConsumerStatefulWidget {
  const MyReviewsPage({super.key});

  @override
  ConsumerState<MyReviewsPage> createState() => _MyReviewsPageState();
}

class _MyReviewsPageState extends ConsumerState<MyReviewsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'My Reviews',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: [
            Tab(text: 'Products'),
            Tab(text: 'Pharmacies'),
          ],
        ),
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null || profile.role != AppConstants.customerRole) {
            return _buildCustomerOnlyView(context);
          }
          return TabBarView(
            controller: _tabController,
            children: [
              _ProductReviewsTab(),
              _SellerReviewsTab(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildCustomerOnlyView(context),
      ),
    );
  }

  Widget _buildCustomerOnlyView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.lock, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 24),
            Text(
              'Customer Feature',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Reviews are available for customers only. Sign in with a customer account to view and write reviews.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(200, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Go Back',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────── Product Reviews Tab ──────────

class _ProductReviewsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAsync = ref.watch(userAllReviewsProvider);

    return allAsync.when(
      data: (data) {
        final reviews = List<Map<String, dynamic>>.from(data['productReviews'] as List);
        final reviewable = List<Map<String, dynamic>>.from(data['reviewableProducts'] as List);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (reviewable.isNotEmpty) ...[
                _buildSectionHeader(context, 'Items to Review', Iconsax.edit),
                const SizedBox(height: 8),
                ...reviewable.map((item) => _buildReviewableProductCard(context, ref, item)),
                const SizedBox(height: 24),
              ],
              _buildSectionHeader(context, 'Your Reviews', Iconsax.tick_circle),
              const SizedBox(height: 8),
              if (reviews.isEmpty)
                _buildEmptyState('No product reviews yet')
              else
                ...reviews.map((r) => _buildReviewCard(context, r)),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildReviewableProductCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final product = item['product'] as Map<String, dynamic>?;
    final orderId = item['order_id'] as String?;
    if (product == null) return const SizedBox.shrink();

    final images = product['images'];
    String? imageUrl;
    if (images is List && images.isNotEmpty) {
      imageUrl = images.first is Map ? (images.first as Map)['url'] as String? : images.first.toString();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade100),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imageUrl != null
              ? CachedNetworkImage(imageUrl: imageUrl, width: 48, height: 48, fit: BoxFit.cover)
              : Container(width: 48, height: 48, color: Colors.grey.shade100, child: const Icon(Iconsax.box, size: 24)),
        ),
        title: Text(product['name'] ?? 'Product', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text('Tap to review', style: GoogleFonts.poppins(fontSize: 11, color: Colors.orange)),
        trailing: TextButton(
          onPressed: () => _promptProductReview(context, ref, product['id'], orderId),
          child: const Text('Review', style: TextStyle(fontSize: 12)),
        ),
      ),
    );
  }

  Future<void> _promptProductReview(BuildContext context, WidgetRef ref, String productId, String? orderId) async {
    final result = await showReviewDialog(context, title: 'Rate this Medicine');
    if (result == null || !context.mounted) return;

    await ref.read(reviewNotifierProvider.notifier).addReview(
      productId: productId,
      rating: result['rating'],
      comment: result['comment'],
      orderId: orderId,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted successfully')),
      );
      ref.invalidate(userAllReviewsProvider);
    }
  }

  Widget _buildReviewCard(BuildContext context, Map<String, dynamic> json) {
    final review = Review.fromJson(json);
    final productName = (json['product'] as Map<String, dynamic>?)?['name'] ?? 'Product';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Iconsax.box, size: 20, color: AppColors.primary),
        ),
        title: Text(productName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(5, (i) => Icon(
                Icons.star, size: 12,
                color: i < review.rating ? Colors.amber : Colors.grey.shade300,
              )),
            ),
            if (review.comment != null && review.comment!.isNotEmpty)
              Text(review.comment!, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey), maxLines: 2),
          ],
        ),
        trailing: Text(DateFormat('MMM dd').format(review.createdAt), style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
      ),
    );
  }
}

// ────────── Seller Reviews Tab ──────────

class _SellerReviewsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAsync = ref.watch(userAllReviewsProvider);

    return allAsync.when(
      data: (data) {
        final reviews = List<Map<String, dynamic>>.from(data['sellerReviews'] as List);
        final reviewable = List<Map<String, dynamic>>.from(data['reviewableSellers'] as List);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (reviewable.isNotEmpty) ...[
                _buildSectionHeader(context, 'Pharmacies to Review', Iconsax.edit),
                const SizedBox(height: 8),
                ...reviewable.map((item) => _buildReviewableSellerCard(context, ref, item)),
                const SizedBox(height: 24),
              ],
              _buildSectionHeader(context, 'Your Reviews', Iconsax.tick_circle),
              const SizedBox(height: 8),
              if (reviews.isEmpty)
                _buildEmptyState('No pharmacy reviews yet')
              else
                ...reviews.map((r) => _buildReviewCard(context, r)),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildReviewableSellerCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final seller = item['seller'] as Map<String, dynamic>?;
    final orderId = item['order_id'] as String?;
    if (seller == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade100),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Iconsax.hospital, size: 20, color: AppColors.primary),
        ),
        title: Text(seller['store_name'] ?? 'Pharmacy', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text('Tap to review', style: GoogleFonts.poppins(fontSize: 11, color: Colors.orange)),
        trailing: TextButton(
          onPressed: () => _promptSellerReview(context, ref, seller['id'], orderId),
          child: const Text('Review', style: TextStyle(fontSize: 12)),
        ),
      ),
    );
  }

  Future<void> _promptSellerReview(BuildContext context, WidgetRef ref, String sellerId, String? orderId) async {
    if (orderId == null) return;
    final result = await showReviewDialog(context, title: 'Rate this Pharmacy');
    if (result == null || !context.mounted) return;

    await ref.read(sellerReviewNotifierProvider.notifier).addSellerReview(
      sellerId: sellerId,
      orderId: orderId,
      rating: result['rating'],
      comment: result['comment'],
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted successfully')),
      );
      ref.invalidate(userAllReviewsProvider);
    }
  }

  Widget _buildReviewCard(BuildContext context, Map<String, dynamic> json) {
    final review = SellerReview.fromJson(json);
    final seller = json['seller'] as Map<String, dynamic>?;
    final storeName = seller?['store_name'] ?? 'Pharmacy';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Iconsax.hospital, size: 20, color: AppColors.primary),
        ),
        title: Text(storeName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(5, (i) => Icon(
                Icons.star, size: 12,
                color: i < review.rating ? Colors.amber : Colors.grey.shade300,
              )),
            ),
            if (review.comment != null && review.comment!.isNotEmpty)
              Text(review.comment!, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey), maxLines: 2),
          ],
        ),
        trailing: Text(DateFormat('MMM dd').format(review.createdAt), style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
      ),
    );
  }
}

// ────────── Shared Widgets ──────────

Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
  return Row(
    children: [
      Icon(icon, size: 18, color: AppColors.primary),
      const SizedBox(width: 8),
      Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
    ],
  );
}

Widget _buildEmptyState(String message) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(Iconsax.receipt_search, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(message, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
        ],
      ),
    ),
  );
}
