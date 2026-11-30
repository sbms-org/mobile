import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/order_model.dart';
import 'package:servicebook/core/providers/order_provider.dart';
import 'package:servicebook/features/public/presentation/pages/order_tracking_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  int _getStatusStep(String status) {
    switch (status.toLowerCase()) {
      case 'cancelled':
        return 0;
      case 'pending':
        return 1;
      case 'confirmed':
      case 'processing':
      case 'dispensed':
      case 'shipped':
        return 2;
      case 'delivered':
        return 3;
      default:
        return 1;
    }
  }

  String _getStatusText(BuildContext context, String status) {
    final l10n = L10n.of(context);
    switch (status.toLowerCase()) {
      case 'pending':
        return l10n.bookingStatusPlaced;
      case 'processing':
      case 'confirmed':
        return 'Preparing';
      case 'dispensed':
      case 'shipped':
        return l10n.bookingStatusInTransit;
      case 'delivered':
        return l10n.bookingStatusDelivered;
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final ordersAsync = ref.watch(ordersProvider);
    final orderStream = ref.watch(orderStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverFillRemaining(
            hasScrollBody: true,
            child: orderStream.when(
              data: (rawOrders) {
                final orders = rawOrders.map((e) => Order.fromJson(e)).toList();
                return orders.isEmpty
                    ? _buildEmptyState(context)
                    : RefreshIndicator(
                        onRefresh: () => ref.read(ordersProvider.notifier).fetchOrders(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: orders.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(
                                  l10n.bookingHistory,
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            }
                            return _buildOrderCard(context, orders[index - 1]);
                          },
                        ),
                      );
              },
              loading: () => ordersAsync.when(
                data: (orders) => orders.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: orders.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) return const SizedBox.shrink();
                          return _buildOrderCard(context, orders[index - 1]);
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => _buildErrorState(ref, err),
              ),
              error: (err, stack) => _buildErrorState(ref, err),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(WidgetRef ref, Object err) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.danger, color: Colors.red, size: 50),
          const SizedBox(height: 16),
          Text('Failed to load orders: $err'),
          TextButton(
            onPressed: () => ref.read(ordersProvider.notifier).fetchOrders(),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = L10n.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.box, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          Text(
            'No orders yet',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your order history will appear here',
            style: GoogleFonts.poppins(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final l10n = L10n.of(context);
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        centerTitle: false,
        title: Text(
          l10n.myBookings,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final l10n = L10n.of(context);
    final int step = _getStatusStep(order.orderStatus);
    final String date = order.createdAt != null 
        ? DateFormat('MMM dd, yyyy').format(order.createdAt!)
        : 'Unknown Date';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order.orderNumber}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    date,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (step == 3 ? Colors.green : (order.orderStatus == 'cancelled' ? Colors.red : AppColors.primary))
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _getStatusText(context, order.orderStatus),
                  style: TextStyle(
                    color: step == 3 ? Colors.green : (order.orderStatus == 'cancelled' ? Colors.red : AppColors.primary),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (order.orderStatus != 'cancelled')
            _buildStatusTracker(context, step),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          _buildInfoRow(Iconsax.card, 'Payment: ${order.paymentMethod} (${order.paymentStatus})'),
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(Iconsax.note, order.notes!),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.totalAmount,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
              ),
              Text(
                'ETB ${order.totalAmount.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderTrackingPage(orderId: order.id),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n.viewBookingDetails,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTracker(BuildContext context, int activeStep) {
    final l10n = L10n.of(context);
    return Row(
      children: [
        _buildStep(true, l10n.bookingStatusPlaced),
        _buildConnector(activeStep >= 2),
        _buildStep(activeStep >= 2, l10n.bookingStatusTransit),
        _buildConnector(activeStep >= 3),
        _buildStep(activeStep >= 3, l10n.bookingStatusArrived),
      ],
    );
  }

  Widget _buildStep(bool active, String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: active ? AppColors.primary : Colors.grey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnector(bool active) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(bottom: 16),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
