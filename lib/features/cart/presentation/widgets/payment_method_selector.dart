import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';


class PaymentMethodSelector extends StatelessWidget {
  final List<Map<String, dynamic>> methods;
  final String? selectedMethodId;
  final ValueChanged<String> onSelected;

  const PaymentMethodSelector({
    super.key,
    required this.methods,
    required this.selectedMethodId,
    required this.onSelected,
  });

  static const methodIcons = {
    'bank_transfer': Icons.account_balance,
    'chapa': Icons.payment,
    'telebirr': Icons.phone_android,
    'cbe_birr': Icons.phone_iphone,
  };

  static const methodLabels = {
    'bank_transfer': 'Bank Transfer',
    'chapa': 'Chapa',
    'telebirr': 'Telebirr',
    'cbe_birr': 'CBE Birr',
  };

  String getMethodDetail(Map<String, dynamic> method) {
    switch (method['method_type']) {
      case 'bank_transfer':
        return '${method['bank_name'] ?? ''} - ${method['account_number'] ?? ''}';
      case 'chapa':
        return method['chapa_email'] ?? '';
      case 'telebirr':
        return method['telebirr_phone'] ?? '';
      case 'cbe_birr':
        return method['cbe_phone'] ?? '';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (methods.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'This pharmacy has no payment methods configured.',
                style: GoogleFonts.poppins(color: Colors.orange, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...methods.map((method) {
          final type = method['method_type'] as String? ?? '';
          final isSelected = method['id'] == selectedMethodId;
          final isDefault = method['is_default'] == true;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => onSelected(method['id']),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withOpacity(0.08) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.2),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      methodIcons[type] ?? Icons.payment,
                      color: isSelected ? AppColors.primary : Colors.grey,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                method['label'] ?? methodLabels[type] ?? type,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              if (isDefault) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Default',
                                    style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            getMethodDetail(method),
                            style: GoogleFonts.poppins(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Radio<String>(
                      value: method['id'],
                      groupValue: selectedMethodId,
                      onChanged: (val) => onSelected(val!),
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
