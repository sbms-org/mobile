import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/order_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/features/orders/presentation/pages/order_details_page.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final bool showPrescriptionStatus;

  const OrderCard({
    super.key,
    required this.order,
    this.showPrescriptionStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${order.orderNumber}',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              _buildStatusBadge(order.orderStatus, l10n),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Iconsax.calendar, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                _formatDate(order.createdAt),
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
              const Spacer(),
              if (order.items != null)
                Text(
                  '${order.items!.length} item(s)',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ETB ${order.totalAmount.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 16,
                ),
              ),
              Row(
                children: [
                  if (order.paymentStatus != 'completed' && order.paymentStatus != 'none' && order.paymentStatus.isNotEmpty)
                    _buildPaymentStatusBadge(order.paymentStatus),
                  const SizedBox(width: 8),
                  if (showPrescriptionStatus && order.prescriptionStatus != 'none')
                    _buildPrescriptionStatusBadge(order.prescriptionStatus, l10n),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => OrderDetailsPage(orderId: order.id),
                        ),
                      );
                    },
                    child: Text(l10n.viewBookingDetails),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, L10n l10n) {
    Color color;
    String label;
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        label = l10n.pending;
        break;
      case 'processing':
        color = Colors.blue;
        label = l10n.toShip;
        break;
      case 'shipped':
        color = AppColors.primary;
        label = l10n.shipped;
        break;
      case 'delivered':
        color = Colors.green;
        label = l10n.delivered;
        break;
      case 'cancelled':
        color = Colors.red;
        label = l10n.cancelled;
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStatusBadge(String status) {
    Color color;
    IconData icon;
    switch (status.toLowerCase()) {
      case 'receipt_uploaded':
        color = Colors.orange;
        icon = Iconsax.clock;
        break;
      case 'verified':
        color = Colors.green;
        icon = Iconsax.tick_circle;
        break;
      case 'rejected':
        color = Colors.red;
        icon = Iconsax.close_circle;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
        ],
      ),
    );
  }

  Widget _buildPrescriptionStatusBadge(String status, L10n l10n) {
    Color color;
    IconData icon;
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        icon = Iconsax.clock;
        break;
      case 'approved':
        color = Colors.green;
        icon = Iconsax.tick_circle;
        break;
      case 'rejected':
        color = Colors.red;
        icon = Iconsax.close_circle;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('MMM dd, yyyy').format(date);
  }
}
