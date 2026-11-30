import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/wishlist_provider.dart';
import 'package:servicebook/core/providers/cart_provider.dart';
import 'package:servicebook/core/models/product_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:servicebook/features/pharmacy/presentation/pages/product_details_page.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';

class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          wishlistAsync.when(
            data: (wishlist) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.savedItems,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (wishlist.isNotEmpty)
                          TextButton.icon(
                            onPressed: () =>
                                ref.read(wishlistProvider.notifier).clearAll(),
                            icon: const Icon(
                              Iconsax.trash,
                              size: 18,
                              color: Colors.grey,
                            ),
                            label: Text(
                              l10n.clearAll,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (wishlist.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...wishlist.map(
                        (item) => _buildWishlistCard(context, ref, item),
                      ),
                  ],
                ),
              ),
            ),
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    TextButton(
                      onPressed: () => ref.refresh(wishlistProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final l10n = L10n.of(context);
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        centerTitle: false,
        title: Text(
          l10n.myWishlist,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.accentLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = L10n.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 100),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 20,
                  )
                ],
              ),
              child: Icon(
                Iconsax.heart_add,
                size: 60,
                color: Colors.grey.withOpacity(0.3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.yourWishlistIsEmpty,
              style: GoogleFonts.poppins(
                color: AppColors.textPrimary, 
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.exploreProductsMessage,
              style: GoogleFonts.poppins(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWishlistCard(BuildContext context, WidgetRef ref, Product item) {
    // For development, we allow adding to cart even if quantity is 0
    final bool available = true; 
    final l10n = L10n.of(context);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsPage(productId: item.id),
          ),
        );
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: item.images.isNotEmpty ? item.images.first : '',
                height: 90,
                width: 90,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppColors.background),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.background,
                  child: const Icon(Iconsax.box, color: AppColors.primary, size: 32),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item.manufacturer ?? 'ServiceBook Labs',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      (item.sellers?.hidePrices == true)
                          ? const SizedBox.shrink()
                          : Text(
                              'ETB ${item.price.toStringAsFixed(0)}',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                      ElevatedButton(
                        onPressed: available ? () {
                          ref.read(cartProvider.notifier).addToCart(item);
                          AppToast.success(context, l10n.addedToCart(item.name));
                        } : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: available ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade100,
                          foregroundColor: available ? AppColors.primary : Colors.grey,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 0,
                          ),
                          minimumSize: const Size(0, 36),
                        ),
                        child: Text(
                          available ? l10n.addToCart : l10n.outOfStock,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Iconsax.trash, color: Colors.grey, size: 22),
              onPressed: () =>
                  ref.read(wishlistProvider.notifier).toggleWishlist(item),
            ),
          ],
        ),
      ),
    );
  }
}
