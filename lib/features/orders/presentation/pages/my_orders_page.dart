import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/order_provider.dart';
import '../../../../core/models/order_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/features/auth/presentation/pages/auth_page.dart';
import '../widgets/order_card.dart';

class MyOrdersPage extends ConsumerStatefulWidget {
  const MyOrdersPage({super.key});

  @override
  ConsumerState<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends ConsumerState<MyOrdersPage> {
  String _selectedTab = 'all';

  final List<String> _tabs = [
    'all',
    'pending',
    'to_pay',
    'to_ship',
    'shipped',
    'delivered',
    'cancelled',
  ];

  String _tabLabel(String tab, L10n l10n) {
    switch (tab) {
      case 'all': return l10n.all;
      case 'pending': return l10n.pending;
      case 'to_pay': return l10n.toPay;
      case 'to_ship': return l10n.toShip;
      case 'shipped': return l10n.shipped;
      case 'delivered': return l10n.delivered;
      case 'cancelled': return l10n.cancelled;
      default: return tab;
    }
  }

  List<Order> _filterOrders(List<Order> orders, L10n l10n) {
    if (_selectedTab == 'all') return orders;

    if (_selectedTab == 'to_pay') {
      return orders.where((o) => o.paymentStatus == 'pending').toList();
    }

    if (_selectedTab == 'to_ship') {
      return orders.where((o) => o.orderStatus == 'processing').toList();
    }

    return orders.where((o) {
      final statusLabel = _getStatusLabel(o.orderStatus, l10n).toLowerCase();
      final tabLabel = _tabLabel(_selectedTab, l10n).toLowerCase();
      return statusLabel == tabLabel;
    }).toList();
  }

  String _getStatusLabel(String status, L10n l10n) {
    switch (status.toLowerCase()) {
      case 'pending': return l10n.pending;
      case 'processing': return l10n.toShip;
      case 'shipped': return l10n.shipped;
      case 'delivered': return l10n.delivered;
      case 'cancelled': return l10n.cancelled;
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final orderStreamAsync = ref.watch(orderStreamProvider);
    final profileAsync = ref.watch(profileProvider);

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
          _buildTabBar(l10n),
          Expanded(
            child: profileAsync.when(
              data: (profile) => (profile == null)
                  ? _buildGuestView(context, l10n)
                  : orderStreamAsync.when(
                      data: (rawOrders) {
                        final orders = rawOrders.map((e) => Order.fromJson(e)).toList();
                        final filteredOrders = _filterOrders(orders, l10n);

                        if (filteredOrders.isEmpty) {
                          return _buildEmptyState(l10n);
                        }
                        return _buildOrderList(filteredOrders);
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

  Widget _buildTabBar(L10n l10n) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tabs.length,
        itemBuilder: (context, index) {
          final tab = _tabs[index];
          final isSelected = _selectedTab == tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_tabLabel(tab, l10n)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedTab = tab);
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

  Widget _buildOrderList(List<Order> orders) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return OrderCard(order: orders[index]);
      },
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
