import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/product_model.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:servicebook/core/providers/cart_provider.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/chat_detail_page.dart';
import 'package:servicebook/features/cart/presentation/pages/checkout_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';

class ProductBottomBar extends ConsumerWidget {
  final Product product;

  const ProductBottomBar({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final bool isAuthenticated = profile != null;
    final l10n = L10n.of(context);
    final sellerAsync = ref.watch(pharmacyDetailsProvider(product.sellerId));

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildChatButton(context, ref, isAuthenticated, l10n, sellerAsync),
          const SizedBox(width: 16),
          Expanded(
            flex: 1,
            child: _buildAddToCartButton(context, ref, isAuthenticated, l10n),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: _buildBuyNowButton(context, ref, isAuthenticated, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildChatButton(
    BuildContext context,
    WidgetRef ref,
    bool isAuthenticated,
    L10n l10n,
    AsyncValue<Map<String, dynamic>> sellerAsync,
  ) {
    return Container(
      height: 60,
      width: 60,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconButton(
        icon: const Icon(Iconsax.message_text_1, color: AppColors.primary, size: 26),
        onPressed: () {
          if (!isAuthenticated) {
            AppToast.error(context, l10n.loginRequiredDesc);
            return;
          }

          final sellerData = sellerAsync.asData?.value;
          if (sellerData == null) {
            AppToast.error(context, 'Pharmacy data loading...');
            return;
          }

          final seller = Seller.fromJson(sellerData);
          
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailPage(
                otherUserId: seller.userId,
                productId: product.id,
                initialMessage: 'Hello! I have an inquiry about ${product.name}',
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddToCartButton(
    BuildContext context,
    WidgetRef ref,
    bool isAuthenticated,
    L10n l10n,
  ) {
    // For development, we allow adding to cart even if quantity is 0 to test the flow
    final bool isAvailable = true; 

    return SizedBox(
      height: 60,
      child: OutlinedButton(
        onPressed: isAvailable
            ? () {
                ref.read(cartProvider.notifier).addToCart(product);
                AppToast.success(context, l10n.addedToCart(product.name));
              }
            : null,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.primary, width: 2),
          foregroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Icon(
          isAvailable ? Iconsax.shopping_cart : Iconsax.close_circle,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildBuyNowButton(
    BuildContext context,
    WidgetRef ref,
    bool isAuthenticated,
    L10n l10n,
  ) {
    // For development, we allow adding to cart even if quantity is 0 to test the flow
    final bool isAvailable = true; 

    return SizedBox(
      height: 60,
      child: ElevatedButton(
        onPressed: isAvailable
            ? () {
                ref.read(cartProvider.notifier).clearCart();
                ref.read(cartProvider.notifier).addToCart(product);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CheckoutPage()),
                );
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Text(
          isAvailable ? l10n.buyNow : l10n.outOfStock,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
