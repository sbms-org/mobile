import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/payment_method_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PaymentMethodCard extends StatelessWidget {
  final PaymentMethod method;
  final VoidCallback? onSetDefault;
  final VoidCallback? onDelete;

  const PaymentMethodCard({
    super.key,
    required this.method,
    this.onSetDefault,
    this.onDelete,
  });

  String _getMethodImagePath() {
    switch (method.methodType.toLowerCase()) {
      case 'chapa':
        return 'assets/images/chapa.jpg';
      case 'telebirr':
        return 'assets/images/telebirr.jpg';
      case 'cbe':
        return 'assets/images/cbe.png';
      default:
        return 'assets/images/icon.png';
    }
  }

  Color _getMethodColor() {
    switch (method.methodType.toLowerCase()) {
      case 'chapa':
        return const Color(0xFF8B5CF6);
      case 'telebirr':
        return const Color(0xFFE53935);
      case 'cbe':
        return const Color(0xFF1565C0);
      default:
        return AppColors.primary;
    }
  }

  String _getMethodLabel() {
    switch (method.methodType.toLowerCase()) {
      case 'chapa':
        return 'Chapa';
      case 'telebirr':
        return 'Telebirr';
      case 'cbe':
        return 'CBE Birr';
      default:
        return method.methodType;
    }
  }

  String _maskPhone(String phone) {
    if (phone.length < 6) return phone;
    return '${phone.substring(0, 5)}******';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final color = _getMethodColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: method.isDefault
              ? color.withOpacity(0.5)
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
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
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  _getMethodImagePath(),
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.credit_card, size: 20, color: color),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getMethodLabel(),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _maskPhone(method.phoneNumber),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (method.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.defaultLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!method.isDefault && onSetDefault != null)
                _buildActionButton(
                  icon: Icons.check_circle_outline,
                  label: l10n.defaultLabel,
                  color: AppColors.primary,
                  onTap: onSetDefault!,
                ),
              const SizedBox(width: 8),
              if (onDelete != null)
                _buildActionButton(
                  icon: Icons.delete_outline,
                  label: l10n.deleteMedication,
                  color: AppColors.error,
                  onTap: onDelete!,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
