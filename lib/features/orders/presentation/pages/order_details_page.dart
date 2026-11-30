import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/providers/order_provider.dart';
import 'package:servicebook/core/providers/review_provider.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/product_details_page.dart';
import 'package:servicebook/features/reviews/presentation/widgets/review_dialog.dart';
import '../../../../core/constants/app_colors.dart';

class OrderDetailsPage extends ConsumerWidget {
  final String orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderDetailsAsync = ref.watch(orderDetailsProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Tracking Details',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: orderDetailsAsync.when(
        data: (data) => _buildContent(context, data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Map<String, dynamic> data) {
    final items = data['items'] as List;
    final status = data['order_status'] as String;
    final isDelivered = status.toLowerCase() == 'delivered';
    final paymentStatus = data['payment_status'] as String? ?? '';
    final showPaymentSection = paymentStatus == 'receipt_uploaded' || paymentStatus == 'verified' || paymentStatus == 'rejected';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderSummary(data),
          const SizedBox(height: 32),
          if (data['prescription_url'] != null) ...[
            Text(
              'Prescription',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildPrescriptionSection(data['prescription_url'], data['prescription_status']),
            const SizedBox(height: 32),
          ],
          if (showPaymentSection) ...[
            Text(
              'Payment Receipt',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildPaymentReceiptSection(data),
            const SizedBox(height: 32),
          ],
          Text(
            'Order Items',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...items.map((item) => _buildProductItem(context, item, isDelivered, data['id'])),
          if (isDelivered) ...[
            const SizedBox(height: 24),
            _buildReviewSellerButton(context, data),
          ],
          const SizedBox(height: 32),
          Text(
            'Tracking Status',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _buildStatusTimeline(status, paymentStatus),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(Map<String, dynamic> data) {
    final paymentStatus = data['payment_status'] as String? ?? '';
    final paymentMethod = data['payment_method'] as String? ?? '';
    final showPayment = paymentStatus.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Order Number', '#${data['order_number']}'),
          const Divider(height: 32),
          _buildSummaryRow('Order Date', _formatDate(data['created_at'])),
          if (showPayment) ...[
            const Divider(height: 32),
            _buildSummaryRow('Payment Method', paymentMethod.toUpperCase()),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Status',
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                _buildPaymentStatusBadge(paymentStatus),
              ],
            ),
          ],
          const Divider(height: 32),
          _buildSummaryRow(
            'Total Amount',
            'ETB ${data['total_amount'].toStringAsFixed(2)}',
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStatusBadge(String status) {
    Color color;
    String label;
    switch (status.toLowerCase()) {
      case 'receipt_uploaded':
        color = Colors.orange;
        label = 'Receipt Uploaded';
        break;
      case 'verified':
        color = Colors.green;
        label = 'Payment Verified';
        break;
      case 'rejected':
        color = Colors.red;
        label = 'Payment Rejected';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildProductItem(BuildContext context, Map<String, dynamic> item, bool isDelivered, String orderId) {
    final product = item['product'];
    final seller = item['seller'];
    final productId = product?['id']?.toString();

    return GestureDetector(
      onTap: () {
        if (productId != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ProductDetailsPage(productId: productId),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.background,
                  ),
                  child: const Icon(Iconsax.box, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product?['name'] ?? 'Unknown Product',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Sold by: ${seller?['store_name'] ?? 'Unknown'}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Qty: ${item['quantity']} | ETB ${item['price_at_purchase']}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Iconsax.arrow_right_3, size: 16, color: Colors.grey),
              ],
            ),
            if (isDelivered && productId != null) ...[
              const Divider(height: 16),
              _buildReviewProductButton(context, productId, orderId),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewProductButton(BuildContext context, String productId, String orderId) {
    return Consumer(
      builder: (context, ref, _) {
        final hasReviewedAsync = ref.watch(hasReviewedProductProvider(productId));
        final canReviewAsync = ref.watch(canReviewProductProvider(productId));

        return hasReviewedAsync.when(
          data: (hasReviewed) {
            if (hasReviewed) {
              return Row(
                children: [
                  Icon(Icons.check_circle, size: 14, color: Colors.green.shade400),
                  const SizedBox(width: 6),
                  Text('Already Reviewed', style: GoogleFonts.poppins(fontSize: 11, color: Colors.green)),
                ],
              );
            }
            return canReviewAsync.when(
              data: (canReview) {
                if (!canReview) return const SizedBox.shrink();
                return SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _promptProductReview(context, ref, productId, orderId),
                    icon: const Icon(Iconsax.edit, size: 14),
                    label: Text('Write a Review', style: GoogleFonts.poppins(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        );
      },
    );
  }

  Future<void> _promptProductReview(BuildContext context, WidgetRef ref, String productId, String orderId) async {
    final result = await showReviewDialog(context, title: 'Rate this Medicine');
    if (result == null || !context.mounted) return;

    await ref.read(reviewNotifierProvider.notifier).addReview(
      productId: productId,
      rating: result['rating'],
      comment: result['comment'],
      orderId: orderId,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted')),
      );
      ref.invalidate(orderDetailsProvider(orderId));
    }
  }

  Widget _buildReviewSellerButton(BuildContext context, Map<String, dynamic> data) {
    final items = data['items'] as List;
    final sellerIds = items.map((i) {
      final s = i['seller'];
      return s is Map ? s['id']?.toString() : null;
    }).where((id) => id != null).toSet().toList();

    if (sellerIds.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sellerIds.map((sellerId) {
        final sellerName = items
            .map((i) => i['seller'])
            .where((s) => s is Map && s['id']?.toString() == sellerId)
            .map((s) => (s as Map)['store_name']?.toString() ?? 'Pharmacy')
            .firstOrNull ?? 'Pharmacy';

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Consumer(
            builder: (context, ref, _) {
              final hasReviewedAsync = ref.watch(hasReviewedSellerProvider(sellerId!));
              final canReviewAsync = ref.watch(canReviewSellerProvider(sellerId));

              return hasReviewedAsync.when(
                data: (hasReviewed) {
                  if (hasReviewed) {
                    return Row(
                      children: [
                  Icon(Icons.check_circle, size: 14, color: Colors.green.shade400),
                        const SizedBox(width: 6),
                        Text('$sellerName reviewed', style: GoogleFonts.poppins(fontSize: 11, color: Colors.green)),
                      ],
                    );
                  }
                  return canReviewAsync.when(
                    data: (canReview) {
                      if (!canReview) return const SizedBox.shrink();
                      return SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _promptSellerReview(context, ref, sellerId, data['id']),
                          icon: const Icon(Iconsax.hospital, size: 14),
                          label: Text('Review $sellerName', style: GoogleFonts.poppins(fontSize: 11)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  Future<void> _promptSellerReview(BuildContext context, WidgetRef ref, String sellerId, String orderId) async {
    final result = await showReviewDialog(context, title: 'Rate this Pharmacy');
    if (result == null || !context.mounted) return;

    await ref.read(sellerReviewNotifierProvider.notifier).addSellerReview(
      sellerId: sellerId,
      orderId: orderId,
      rating: result['rating'],
      comment: result['comment'],
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pharmacy review submitted')),
      );
      ref.invalidate(orderDetailsProvider(orderId));
    }
  }

  Widget _buildStatusTimeline(String status, String paymentStatus) {
    final showPaymentSteps = paymentStatus == 'receipt_uploaded' || paymentStatus == 'verified' || paymentStatus == 'rejected';

    final statuses = showPaymentSteps
        ? ['pending', 'receipt_uploaded', 'verified', 'processing', 'shipped', 'delivered']
        : ['pending', 'processing', 'shipped', 'delivered'];

    String effectiveStatus = status.toLowerCase();
    if (showPaymentSteps && effectiveStatus == 'pending') {
      effectiveStatus = paymentStatus == 'verified' ? 'verified' : 'receipt_uploaded';
    }

    final currentIndex = statuses.indexOf(effectiveStatus);

    return Column(
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final label = entry.value;
        final isCompleted = index <= currentIndex;
        final isLast = index == statuses.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? AppColors.primary : Colors.grey[300],
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: isCompleted ? AppColors.primary : Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getStatusLabel(label),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? AppColors.textPrimary : Colors.grey,
                    ),
                  ),
                  Text(
                    _getStatusDescription(label),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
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
      case 'pending':
        return 'Order placed and awaiting payment confirmation';
      case 'receipt_uploaded':
        return 'Payment receipt uploaded, awaiting pharmacy review';
      case 'verified':
        return 'Payment verified by the pharmacy';
      case 'processing':
        return 'Your items are being packed';
      case 'shipped':
        return 'Order is on its way to you';
      case 'delivered':
        return 'Order has been delivered successfully';
      default:
        return '';
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.parse(dateStr);
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildPaymentReceiptSection(Map<String, dynamic> data) {
    final paymentStatus = data['payment_status'] as String? ?? '';
    final paymentData = data['payment_data'] as Map<String, dynamic>?;
    final receiptUrl = paymentData?['receipt_url'] as String?;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                paymentStatus == 'verified'
                    ? Iconsax.tick_circle
                    : paymentStatus == 'rejected'
                        ? Iconsax.close_circle
                        : Iconsax.clock,
                size: 16,
                color: paymentStatus == 'verified'
                    ? Colors.green
                    : paymentStatus == 'rejected'
                        ? Colors.red
                        : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(
                paymentStatus == 'verified'
                    ? 'Payment Verified'
                    : paymentStatus == 'rejected'
                        ? 'Payment Rejected'
                        : 'Awaiting Verification',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          if (receiptUrl != null && receiptUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                receiptUrl,
                width: double.infinity,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 80, color: Colors.grey[200],
                  child: const Center(child: Icon(Iconsax.image, color: Colors.grey)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            paymentStatus == 'verified'
                ? 'Your payment has been approved by the pharmacy.'
                : paymentStatus == 'rejected'
                    ? 'Your payment receipt was rejected. Please contact the pharmacy.'
                    : 'The pharmacy is reviewing your payment receipt.',
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionSection(String url, String status) {
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange;
        statusLabel = 'Verification Pending';
        statusIcon = Iconsax.clock;
        break;
      case 'approved':
        statusColor = Colors.green;
        statusLabel = 'Prescription Approved';
        statusIcon = Iconsax.tick_circle;
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusLabel = 'Prescription Rejected';
        statusIcon = Iconsax.close_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusLabel = status;
        statusIcon = Iconsax.info_circle;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(url),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(statusIcon, size: 16, color: statusColor),
                        const SizedBox(width: 6),
                        Text(
                          statusLabel,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Our pharmacist is reviewing your prescription.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
