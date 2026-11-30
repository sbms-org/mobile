import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/utils/logger.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/pharmacist_provider.dart';
import '../../../../core/models/order_model.dart';
import 'order_detail_page.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PharmacistOrderListPage extends ConsumerStatefulWidget {
  final String? initialStatus;
  final bool showBackButton;
  const PharmacistOrderListPage({
    super.key,
    this.initialStatus,
    this.showBackButton = false,
  });

  @override
  ConsumerState<PharmacistOrderListPage> createState() =>
      _PharmacistOrderListPageState();
}

class _PharmacistOrderListPageState
    extends ConsumerState<PharmacistOrderListPage> {
  String _selectedStatus = 'all';

  static const List<String> _statusKeys = [
    'all',
    'pending',
    'processing',
    'dispensed',
    'shipped',
    'delivered',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus?.toLowerCase() ?? 'all';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  Future<void> _loadOrders({bool silent = false}) async {
    await ref.read(pharmacistProvider.notifier).loadOrders(
          status: _selectedStatus == 'all' ? null : _selectedStatus,
          silent: silent,
        );
  }

  String _getStatusLabel(String status, L10n l10n) {
    return switch (status.toLowerCase()) {
      'all' => l10n.all,
      'pending' => l10n.pending,
      'processing' => l10n.processing,
      'dispensed' => l10n.dispensed,
      'shipped' => l10n.shipped,
      'delivered' => l10n.delivered,
      'cancelled' => l10n.cancelled,
      _ => status,
    };
  }

  Color _getStatusColor(String status) {
    return switch (status.toLowerCase()) {
      'pending' => Colors.orange,
      'processing' => Colors.blue,
      'dispensed' => AppColors.primary,
      'shipped' => Colors.purple,
      'delivered' => Colors.green,
      'cancelled' => Colors.red,
      _ => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pharmacistProvider);
    final l10n = L10n.of(context)!;

    // Refresh silently on stream updates
    ref.listen(pharmacistOrdersStreamProvider, (previous, next) {
      if (next.hasValue && !state.isLoading) {
        _loadOrders(silent: true);
      }
    });

    final pharmacyId = state.pharmacyProfile?.id;
    final filteredOrders = state.orders.where((o) {
      if (_selectedStatus == 'all') return true;

      if (pharmacyId != null && o.items != null && o.items!.isNotEmpty) {
        final sellerItems = o.items!.where((item) => item.sellerId == pharmacyId);
        if (sellerItems.isNotEmpty) {
          return sellerItems.any((item) => item.status.toLowerCase() == _selectedStatus);
        }
      }

      return o.orderStatus.toLowerCase() == _selectedStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PharmacistPageHeader(
            title: l10n.bookingManagement,
            showBackButton: widget.showBackButton,
          ),
          _buildStatusFilter(l10n),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadOrders(silent: true),
              child: _buildMainContent(state, filteredOrders, l10n),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(PharmacistState state, List<Order> filteredOrders, L10n l10n) {
    if (state.isLoading && state.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filteredOrders.isEmpty) {
      return _buildEmptyState(l10n);
    }

    return _buildOrderList(filteredOrders, l10n);
  }

  Widget _buildStatusFilter(L10n l10n) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _statusKeys.length,
        itemBuilder: (context, index) {
          final statusKey = _statusKeys[index];
          final isSelected = _selectedStatus == statusKey;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_getStatusLabel(statusKey, l10n)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected && !isSelected) {
                  setState(() => _selectedStatus = statusKey);
                  _loadOrders(silent: true);
                }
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
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildOrderCard(orders[index], l10n),
    );
  }

  Widget _buildOrderCard(Order order, L10n l10n) {
    final pharmacyId = ref.watch(pharmacistProvider).pharmacyProfile?.id;
    String status = order.orderStatus ?? '';

    if (pharmacyId != null && order.items != null && order.items!.isNotEmpty) {
      final myItems = order.items!.where((i) => i.sellerId == pharmacyId);
      if (myItems.isNotEmpty) {
        status = myItems.first.status;
      }
    }

    final statusKey = status.toLowerCase();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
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
              Text(
                l10n.bookingId(order.orderNumber),
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              _buildStatusBadge(statusKey, l10n),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Iconsax.calendar, _formatDate(order.createdAt)),
          const SizedBox(height: 8),
          _buildInfoRow(Iconsax.wallet, 'ETB ${order.totalAmount}', isBold: true),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => _viewOrderDetails(order),
                child: Text(l10n.details),
              ),
              if (!_isTerminalState(statusKey)) ...[
                const SizedBox(width: 8),
                _buildActionButton(order, statusKey, l10n),
              ],
            ],
          ),
        ],
      ),
    );
  }

  bool _isTerminalState(String status) =>
      status == 'delivered' || status == 'cancelled';

  Widget _buildInfoRow(IconData icon, String text, {bool isBold = false}) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: isBold ? AppColors.textPrimary : Colors.grey,
            fontSize: 12,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A Date';
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }

  Widget _buildActionButton(Order order, String status, L10n l10n) {
    return switch (status) {
      'pending' => _actionButton(
          l10n.process, Colors.blue, () => _updateStatus(order, 'processing', l10n)),
      'processing' => _actionButton(
          l10n.dispensed, AppColors.primary, () => _updateStatus(order, 'dispensed', l10n)),
      'dispensed' => _actionButton(
          l10n.shipped, Colors.purple, () => _updateStatus(order, 'shipped', l10n)),
      'shipped' => _actionButton(
          l10n.delivered, Colors.green, () => _updateStatus(order, 'delivered', l10n)),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _actionButton(String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(100, 36),
      ),
      child: Text(label),
    );
  }

  Widget _buildStatusBadge(String status, L10n l10n) {
    final color = _getStatusColor(status);
    final label = _getStatusLabel(status, l10n);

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

  Widget _buildEmptyState(L10n l10n) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,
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
      ),
    );
  }

  void _viewOrderDetails(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PharmacistOrderDetailPage(orderId: order.id),
      ),
    );
  }

  Future<void> _updateStatus(Order order, String newStatus, L10n l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.updateStatus),
        content: Text(
          l10n.markBookingAs(order.orderNumber, _getStatusLabel(newStatus, l10n)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.yes),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(pharmacistProvider.notifier).updateOrderStatus(order.id, newStatus);
    }
  }
}
