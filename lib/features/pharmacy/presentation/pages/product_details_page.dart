import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/providers/product_provider.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/core/providers/wishlist_provider.dart';
import 'package:servicebook/core/providers/promotion_provider.dart';
import 'package:servicebook/features/pharmacy/presentation/widgets/product_image_carousel.dart';
import 'package:servicebook/features/pharmacy/presentation/widgets/product_header_info.dart';
import 'package:servicebook/features/pharmacy/presentation/widgets/seller_card.dart';
import 'package:servicebook/features/pharmacy/presentation/widgets/product_specifications.dart';
import 'package:servicebook/features/pharmacy/presentation/widgets/product_bottom_bar.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/product_model.dart';

class ProductDetailsPage extends ConsumerWidget {
  final String productId;

  const ProductDetailsPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailsProvider(productId));
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: productAsync.when(
        data: (product) => Stack(
          children: [
            RefreshIndicator(
              onRefresh: () async {
                ref.refresh(productDetailsProvider(productId));
                ref.refresh(pharmacyDetailsProvider(product.sellerId));
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildAppBar(context, ref, product),
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProductHeaderInfo(product: product),
                            _buildOfferBanner(ref, product.id),
                            const SizedBox(height: 32),
                            SellerCard(sellerId: product.sellerId),
                            const SizedBox(height: 32),
                            ProductSpecifications(product: product),
                            const SizedBox(height: 120),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ProductBottomBar(product: product),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.danger, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(l10n.errorLoadingProduct(err.toString())),
              TextButton(
                onPressed: () => ref.refresh(productDetailsProvider(productId)),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, WidgetRef ref, Product product) {
    final wishlistAsync = ref.watch(wishlistProvider);
    final isWishlisted = wishlistAsync.maybeWhen(
      data: (items) => items.any((p) => p.id == product.id),
      orElse: () => false,
    );

    return SliverAppBar(
      expandedHeight: 420,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.white.withOpacity(0.9),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white.withOpacity(0.9),
            child: IconButton(
              icon: Icon(
                isWishlisted ? Icons.favorite : Iconsax.heart,
                color: isWishlisted ? Colors.red : AppColors.textPrimary,
                size: 20,
              ),
              onPressed: () {
                final user = Supabase.instance.client.auth.currentUser;
                if (user == null) {
                  _showLoginPrompt(context);
                  return;
                }
                ref.read(wishlistProvider.notifier).toggleWishlist(product);
              },
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: ProductImageCarousel(
          images: product.images,
          productId: product.id,
        ),
      ),
    );
  }

  Widget _buildOfferBanner(WidgetRef ref, String productId) {
    final offersAsync = ref.watch(offersByProductProvider(productId));
    return offersAsync.when(
      data: (offers) {
        if (offers.isEmpty) return const SizedBox.shrink();
        final offer = offers.first;
        final discountPct = offer.discountType == 'percentage'
            ? '${offer.discountValue.toInt()}% OFF'
            : 'ETB ${offer.discountValue.toStringAsFixed(0)} OFF';
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.flash, color: Colors.orange, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Limited Time Offer',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.orange.shade800,
                        ),
                      ),
                      Text(
                        '$discountPct - Save ETB ${(offer.originalPrice - offer.offerPrice).toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildDescriptionSection(L10n l10n, Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aboutMedicine,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          product.description ?? l10n.defaultMedicineDescription,
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.7,
          ),
        ),
      ],
    );
  }

  void _showLoginPrompt(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('Please log in to save medicines to your wishlist.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/auth');
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }
}
