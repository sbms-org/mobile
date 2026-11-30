import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/features/orders/presentation/pages/customer_order_list_page.dart';
import 'package:servicebook/features/reviews/presentation/pages/my_reviews_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class OrderStatGrid extends StatelessWidget {
  const OrderStatGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.myBookings,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CustomerOrderListPage(),
                      ),
                    );
                  },
                  child: Text(
                    l10n.seeAll,
                    style: GoogleFonts.poppins(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSmallAction(context, Iconsax.card, l10n.toPay, CustomerOrderListPage(initialStatus: l10n.toPay)),
              _buildSmallAction(context, Iconsax.box, l10n.toShip, CustomerOrderListPage(initialStatus: l10n.toShip)),
              _buildSmallAction(context, Iconsax.truck, l10n.shipped, CustomerOrderListPage(initialStatus: l10n.shipped)),
              _buildSmallAction(context, Iconsax.message_text, l10n.review, const MyReviewsPage()),
              _buildSmallAction(context, Iconsax.refresh, l10n.returns, CustomerOrderListPage(initialStatus: l10n.returns)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallAction(BuildContext context, IconData icon, String label, Widget destination) {
    return Expanded(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 8.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
