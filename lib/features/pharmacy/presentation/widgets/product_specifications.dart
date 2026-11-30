import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/product_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class ProductSpecifications extends StatelessWidget {
  final Product product;

  const ProductSpecifications({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.specifications,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildSpecItem(
              icon: Iconsax.weight,
              label: l10n.dosageLabel,
              value: product.dosage ?? 'N/A',
            ),
            const SizedBox(width: 12),
            _buildSpecItem(
              icon: Iconsax.calendar,
              label: l10n.expiryLabel,
              value: product.expiryDate != null 
                  ? '${product.expiryDate!.year}-${product.expiryDate!.month.toString().padLeft(2, '0')}-${product.expiryDate!.day.toString().padLeft(2, '0')}' 
                  : 'N/A',
            ),
            const SizedBox(width: 12),
            _buildSpecItem(
              icon: Iconsax.box,
              label: l10n.packSizeLabel,
              value: 'Standard',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSpecItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
