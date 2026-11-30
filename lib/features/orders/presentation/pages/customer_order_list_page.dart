import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/order_provider.dart';
import '../../../../core/models/order_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/features/auth/presentation/pages/auth_page.dart';
import 'order_details_page.dart';

class CustomerOrderListPage extends ConsumerStatefulWidget {
  final String? initialStatus;
  const CustomerOrderListPage({super.key, this.initialStatus});

  @override
  ConsumerState<CustomerOrderListPage> createState() => _CustomerOrderListPageState();
}

class _CustomerOrderListPageState extends ConsumerState<CustomerOrderListPage> {
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final orderStreamAsync = ref.watch(orderStreamProvider);
    final profileAsync = ref.watch(profileProvider);
    
    _selectedStatus ??= l10n.all;

    final List<String> statuses = [
      l10n.all, 
      l10n.pending, 
      l10n.toShip, 
      l10n.shipped, 
      l10n.delivered,
      l10n.cancelled,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.myBookings,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildStatusFilter(statuses),
          Expanded(
            child: profileAsync.when(
              data: (profile) => (profile == null)
                  ? _buildGuestView(context, l10n)
                  : orderStreamAsync.when(
                      data: (rawOrders) {
                        final orders = rawOrders.map((e) => Order.fromJson(e)).toList();
                        final filteredOrders = orders.where((o) {
                          if (_selectedStatus == l10n.all) return true;
                          return _getStatusLabel(o.orderStatus, l10n).toLowerCase() == _selectedStatus!.toLowerCase();
                        }).toList();

                        if (filteredOrders.isEmpty) {
                          return _buildEmptyState(l10n);
                        }
                        return _buildOrderList(filteredOrders, l10n);
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, stack) => Center(child: Text('Error: $err')),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => _buildGuestView(context, l10n),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String status, L10n l10n) {
    switch (status.toLowerCase()) {
      case 'pending': return l10n.pending;
      case 'processing': return l10n.toShip;
      case 'shipped': return l10n.shipped;
      case 'delivered': return l10n.delivered;
      case 'cancelled': return l10n.cancelled;
      case 'returned': return l10n.returns;
      default: return status;
    }
  }

  Widget _buildStatusFilter(List<String> statuses) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: statuses.length,
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = _selectedStatus == status;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(status),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedStatus = status);
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderList(List<Order> orders, L10n l10n) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(order, l10n);
      },
    );
  }

  Widget _buildOrderCard(Order order, L10n l10n) {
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
          const SizedBox(height: 12),
          Text(
            'ETB ${order.totalAmount.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (order.prescriptionStatus != 'none')
                _buildPrescriptionStatusBadge(order.prescriptionStatus, l10n),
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
    );
  }

  Widget _buildStatusBadge(String status, L10n l10n) {
    Color color;
    String label = _getStatusLabel(status, l10n);
    switch (status.toLowerCase()) {
      case 'pending': color = Colors.orange; break;
      case 'processing': color = Colors.blue; break;
      case 'shipped': color = AppColors.primary; break;
      case 'delivered': color = Colors.green; break;
      case 'cancelled': color = Colors.red; break;
      default: color = Colors.grey;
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

  Widget _buildPrescriptionStatusBadge(String status, L10n l10n) {
    Color color;
    String label;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        label = l10n.bookingRequestPending;
        icon = Iconsax.clock;
        break;
      case 'approved':
        color = Colors.green;
        label = l10n.bookingRequestApproved;
        icon = Iconsax.tick_circle;
        break;
      case 'rejected':
        color = Colors.red;
        label = l10n.bookingRequestRejected;
        icon = Iconsax.close_circle;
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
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

  Widget _buildEmptyState(L10n l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.receipt_search, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            l10n.noBookingsFound,
            style: GoogleFonts.poppins(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
  Widget _buildGuestView(BuildContext context, L10n l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.clock_copy, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            Text(
              l10n.track,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.syncCartMessage, 
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const AuthPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.signInRegister,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
