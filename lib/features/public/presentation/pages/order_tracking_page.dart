import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/order_model.dart';
import 'package:servicebook/core/providers/order_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class OrderTrackingPage extends ConsumerWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderDetailsAsync = ref.watch(orderDetailsProvider(orderId));
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Track Order',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: orderDetailsAsync.when(
        data: (data) {
          final order = Order.fromJson(data);
          final items = (data['items'] as List?)?.map((e) => OrderItem.fromJson(e)).toList() ?? [];
          final history = (data['status_history'] as List?)?.map((e) => OrderStatusHistory.fromJson(e)).toList() ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderInfoCard(order),
                const SizedBox(height: 32),
                _buildTrackingTimeline(context, order, history),
                const SizedBox(height: 32),
                _buildItemsList(l10n, items),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildOrderInfoCard(Order order) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order ID',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
              Text(
                '#${order.orderNumber}',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Estimated Delivery',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
              Text(
                order.estimatedDeliveryDate != null
                    ? DateFormat('MMM dd, yyyy').format(order.estimatedDeliveryDate!)
                    : 'TBD',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(BuildContext context, Order order, List<OrderStatusHistory> history) {
    final paymentStatus = order.paymentStatus;
    final hasManualPayment = paymentStatus == 'receipt_uploaded' || paymentStatus == 'verified' || paymentStatus == 'rejected';

    final statuses = hasManualPayment
        ? ['pending', 'receipt_uploaded', 'verified', 'confirmed', 'shipped', 'delivered']
        : ['pending', 'confirmed', 'shipped', 'delivered'];
    final currentStatus = order.orderStatus.toLowerCase();

    // If payment is receipt_uploaded but order is still "pending", show receipt_uploaded as current
    String effectiveStatus = currentStatus;
    if (paymentStatus == 'receipt_uploaded' && currentStatus == 'pending') {
      effectiveStatus = 'receipt_uploaded';
    } else if (paymentStatus == 'verified' && (currentStatus == 'pending' || currentStatus == 'confirmed')) {
      effectiveStatus = 'verified';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tracking Status',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        ...List.generate(statuses.length, (index) {
          final status = statuses[index];
          final isCompleted = _isStatusCompleted(status, effectiveStatus, statuses);
          final isCurrent = status == effectiveStatus;

          return _buildTimelineItem(
            _getStatusLabel(status),
            _getStatusDescription(status),
            isCompleted,
            isCurrent,
            index == statuses.length - 1,
          );
        }),
      ],
    );
  }

  bool _isStatusCompleted(String status, String currentStatus, List<String> allStatuses) {
    return allStatuses.indexOf(currentStatus) >= allStatuses.indexOf(status);
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'receipt_uploaded': return 'RECEIPT UPLOADED';
      case 'verified': return 'PAYMENT VERIFIED';
      default: return status.toUpperCase();
    }
  }

  String _getStatusDescription(String status) {
    switch (status) {
      case 'pending': return 'Your order has been placed and is awaiting payment confirmation.';
      case 'receipt_uploaded': return 'Your payment receipt has been uploaded and is awaiting review.';
      case 'verified': return 'Your payment has been verified by the pharmacy.';
      case 'confirmed': return 'The pharmacy has confirmed your order and is preparing it.';
      case 'shipped': return 'Your medicine is on the way to your delivery address.';
      case 'delivered': return 'Package has been successfully delivered.';
      default: return '';
    }
  }

  Widget _buildTimelineItem(String title, String description, bool isCompleted, bool isCurrent, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.primary : Colors.grey.shade200,
                  shape: BoxShape.circle,
                  border: isCurrent ? Border.all(color: AppColors.primary, width: 4) : null,
                ),
                child: isCompleted && !isCurrent
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.primary : Colors.grey.shade200,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? AppColors.textPrimary : Colors.grey,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(L10n l10n, List<OrderItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order Items',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Iconsax.box, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Medicine Item', // In a real app, join with products table
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Quantity: ${item.quantity}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Text(
                'ETB ${item.priceAtPurchase.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        )),
      ],
    );
  }
}
