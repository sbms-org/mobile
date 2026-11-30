import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/pharmacist_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import '../pages/order_list_page.dart';

class PharmacistOrderStatGrid extends ConsumerWidget {
  const PharmacistOrderStatGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final state = ref.watch(pharmacistProvider);
    
    // Calculate dynamic stats from real orders
    int newOrders = state.orders.length;
    int pendingCount = state.orders.where((o) => o.orderStatus.toLowerCase() == 'pending').length;
    int packedCount = state.orders.where((o) => o.orderStatus.toLowerCase() == 'processing' || o.orderStatus.toLowerCase() == 'packed').length;
    int shippedCount = state.orders.where((o) => o.orderStatus.toLowerCase() == 'shipped').length;
    int cancelledCount = state.orders.where((o) => o.orderStatus.toLowerCase() == 'cancelled').length;

    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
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
                  l10n.bookingManagement,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.live,
                    style: GoogleFonts.poppins(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(context, Iconsax.receipt_2, l10n.newLabel, '$newOrders', AppColors.primary, const PharmacistOrderListPage(initialStatus: 'all', showBackButton: true)),
              _buildStatItem(context, Iconsax.clock, l10n.pendingLabel, '$pendingCount', AppColors.primary, const PharmacistOrderListPage(initialStatus: 'pending', showBackButton: true)),
              _buildStatItem(context, Iconsax.box_tick, l10n.processingLabel, '$packedCount', AppColors.primary, const PharmacistOrderListPage(initialStatus: 'processing', showBackButton: true)),
              _buildStatItem(context, Iconsax.truck, l10n.shippedLabel, '$shippedCount', AppColors.primary, const PharmacistOrderListPage(initialStatus: 'shipped', showBackButton: true)),
              _buildStatItem(context, Iconsax.close_circle, l10n.cancelledLabel, '$cancelledCount', AppColors.primary, const PharmacistOrderListPage(initialStatus: 'cancelled', showBackButton: true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String label, String count, Color color, Widget destination) {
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
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Positioned(
                  top: -5,
                  right: -5,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      count,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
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
