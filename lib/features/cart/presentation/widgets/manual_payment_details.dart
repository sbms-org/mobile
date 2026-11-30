import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';


class ManualPaymentDetails extends StatelessWidget {
  final Map<String, dynamic> method;

  const ManualPaymentDetails({super.key, required this.method});

  static const methodLabels = {
    'bank_transfer': 'Bank Transfer',
    'chapa': 'Chapa',
    'telebirr': 'Telebirr',
    'cbe_birr': 'CBE Birr',
  };

  @override
  Widget build(BuildContext context) {
    final type = method['method_type'] as String? ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getIcon(type),
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Pay via ${methodLabels[type] ?? type}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._buildDetails(type),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getInstruction(type),
                    style: GoogleFonts.poppins(
                      color: Colors.blue[700],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'bank_transfer':
        return Icons.account_balance;
      case 'chapa':
        return Icons.payment;
      case 'telebirr':
        return Icons.phone_android;
      case 'cbe_birr':
        return Icons.phone_iphone;
      default:
        return Icons.payment;
    }
  }

  String _getInstruction(String type) {
    switch (type) {
      case 'bank_transfer':
        return 'Transfer the exact amount to the bank account shown above. Then upload your payment receipt below.';
      case 'chapa':
        return 'Send payment to the Chapa account shown above using your Chapa app. Then upload the receipt below.';
      case 'telebirr':
        return 'Send payment to the Telebirr number shown above. Then upload the transaction receipt below.';
      case 'cbe_birr':
        return 'Send payment to the CBE Birr number shown above. Then upload the transaction receipt below.';
      default:
        return 'Complete your payment using the details above. Then upload the receipt below.';
    }
  }

  List<Widget> _buildDetails(String type) {
    switch (type) {
      case 'bank_transfer':
        return [
          _detailRow('Bank', method['bank_name'] ?? ''),
          _detailRow('Account Number', method['account_number'] ?? ''),
          _detailRow('Account Name', method['account_name'] ?? ''),
          if (method['bank_branch'] != null && method['bank_branch'].toString().isNotEmpty)
            _detailRow('Branch', method['bank_branch']),
        ];
      case 'chapa':
        return [
          _detailRow('Chapa Email', method['chapa_email'] ?? ''),
        ];
      case 'telebirr':
        return [
          _detailRow('Telebirr Number', method['telebirr_phone'] ?? ''),
        ];
      case 'cbe_birr':
        return [
          _detailRow('CBE Birr Number', method['cbe_phone'] ?? ''),
        ];
      default:
        return [];
    }
  }

  Widget _detailRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16, color: AppColors.primary),
            onPressed: () {
              // Copy to clipboard
            },
          ),
        ],
      ),
    );
  }
}
