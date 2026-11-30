import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/add_edit_medication_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/medication_list_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/analytics_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/boost_product_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/transactions_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/chats_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PharmacistActionGrid extends StatelessWidget {
  const PharmacistActionGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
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
              children: [
                Text(
                  l10n.quickActions,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionItem(Iconsax.box, l10n.inventory, AppColors.primary, PharmacistMedicationListPage(), context),
              _buildActionItem(Iconsax.add_square, l10n.addMedicine, AppColors.primary, AddEditMedicationPage(), context),
              _buildActionItem(Iconsax.chart_2, l10n.analytics, AppColors.primary, const AnalyticsPage(), context),
              _buildActionItem(Iconsax.star, l10n.boostProduct, Colors.amber, const BoostProductPage(), context),
              _buildActionItem(Icons.payment, l10n.transactions, AppColors.primary, const TransactionsPage(), context),
              _buildActionItem(Iconsax.messages, l10n.chats, AppColors.primary, const ChatsPage(), context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label, Color color, Widget? destination, BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (destination != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => destination),
            );
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
