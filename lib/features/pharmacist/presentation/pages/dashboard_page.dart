import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/pharmacist_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/chats_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/medication_list_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/order_list_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/pharmacist_profile_page.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/order_detail_page.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/analytics/stats_cards.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/analytics/revenue_chart.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/analytics/sales_chart.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/analytics/performance_chart.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/core/models/product_model.dart';
import 'package:servicebook/core/utils/logger.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/product_details_page.dart';
import 'package:servicebook/widgets/shared/shimmer_loading.dart';

class PharmacistDashboardPage extends ConsumerStatefulWidget {
  const PharmacistDashboardPage({super.key});

  @override
  ConsumerState<PharmacistDashboardPage> createState() =>
      _PharmacistDashboardPageState();
}

class _PharmacistDashboardPageState
    extends ConsumerState<PharmacistDashboardPage> {
  int _currentIndex = 0;
  Map<String, dynamic>? _analyticsData;
  bool _analyticsLoading = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final hasData = ref.read(pharmacistProvider).pharmacyProfile != null;
      await ref.read(pharmacistProvider.notifier).loadDashboard(silent: hasData);
      _loadAnalytics();
    });
  }

  Future<void> _loadAnalytics() async {
    final pharmacyProfile =
        ref.read(pharmacistProvider).pharmacyProfile;
    if (pharmacyProfile == null) return;

    setState(() => _analyticsLoading = true);
    try {
      final service = ref.read(pharmacistServiceProvider);
      final data = await service.getAnalyticsData(pharmacyProfile.id);
      if (mounted) setState(() => _analyticsData = data);
    } catch (e) {
      AppLogger.e('Failed to load analytics', e);
    } finally {
      if (mounted) setState(() => _analyticsLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pharmacistProvider);
    final profile = ref.watch(profileProvider).value;
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDashboardBody(state, profile, l10n),
          const PharmacistMedicationListPage(),
          const PharmacistOrderListPage(),
          const ChatsPage(),
          const PharmacistProfilePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          // Silent refresh when switching tabs
          ref.read(pharmacistProvider.notifier).loadDashboard(silent: true);
          if (index == 0) Future.microtask(() => _loadAnalytics());
        },
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: const Icon(Iconsax.grid_1), label: l10n.home),
          BottomNavigationBarItem(icon: const Icon(Iconsax.box), label: l10n.inventory),
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.receipt_2),
            label: l10n.track,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.message_2),
            label: l10n.chats,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.profile_circle),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardBody(PharmacistState state, dynamic profile, L10n l10n) {
    if (state.isLoading && state.pharmacyProfile == null) {
      return const DashboardShimmer();
    }
    return Column(
            children: [
              PharmacistPageHeader(
                title: l10n.serviceProviderDashboard,
                actions: [
                  _buildHeaderIcon(Iconsax.notification, () {}),
                  const SizedBox(width: 12),
                  _buildHeaderIcon(Iconsax.setting_2, () {}),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await ref.read(pharmacistProvider.notifier)
                        .loadDashboard(silent: true);
                    _loadAnalytics();
                  },
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeSection(profile, l10n),
                        const SizedBox(height: 24),
                        _buildStatsGrid(state, l10n),
                        const SizedBox(height: 32),
                        _buildAnalyticsSection(state, l10n),
                        const SizedBox(height: 32),
                        _buildSalesTrendSection(state, l10n),
                        const SizedBox(height: 32),
                        _buildTopProductsSection(state, l10n),
                        const SizedBox(height: 32),
                        _buildSectionHeader(
                          l10n.recentBookingRequestBookings,
                          () => setState(() => _currentIndex = 2),
                          l10n,
                        ),
                        const SizedBox(height: 16),
                        _buildRecentOrders(state),
                        const SizedBox(height: 32),
                        _buildSectionHeader(
                          l10n.lowStockAlert,
                          () => setState(() => _currentIndex = 1),
                          l10n,
                        ),
                        const SizedBox(height: 16),
                        _buildLowStockMedications(state),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
  }

  Widget _buildAnalyticsSection(PharmacistState state, L10n l10n) {
    final stats = state.stats ?? {};
    final totalProducts = stats['totalProducts'] ?? 0;
    final totalOrders = stats['totalOrders'] ?? 0;
    final totalRevenue = stats['totalSales'] ?? 0.0;
    final pendingOrders = stats['pendingOrders'] ?? 0;

    final revenueData = (_analyticsData?['revenueOverTime'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];
    final salesByCategory =
        (_analyticsData?['salesByCategory'] as Map<String, double>?) ?? {};
    final orderStatusDistribution = (_analyticsData?['orderStatusDistribution']
            as Map<String, int>?) ??
        {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'View Analytics',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            if (_analyticsLoading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 16),
        StatsCards(
          cards: [
            KpiCardData(
              label: 'Total Products',
              value: '$totalProducts',
              icon: Iconsax.box,
              color: Colors.blue,
            ),
            KpiCardData(
              label: 'Total Orders',
              value: '$totalOrders',
              icon: Iconsax.receipt_2,
              color: Colors.green,
            ),
            KpiCardData(
              label: 'Total Revenue',
              value: 'ETB ${(totalRevenue as num).toStringAsFixed(2)}',
              icon: Iconsax.wallet_2,
              color: Colors.purple,
            ),
            KpiCardData(
              label: 'Pending Orders',
              value: '$pendingOrders',
              icon: Iconsax.clock,
              color: Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 24),
        RevenueChart(revenueData: revenueData),
        const SizedBox(height: 24),
        SalesChart(salesByCategory: salesByCategory),
        const SizedBox(height: 24),
        PerformanceChart(orderStatusDistribution: orderStatusDistribution),
      ],
    );
  }

  Widget _buildSalesTrendSection(PharmacistState state, L10n l10n) {
    final List<dynamic> trend = state.stats?['salesTrend'] ?? [];
    if (trend.isEmpty) return const SizedBox.shrink();

    // Group sales by day
    final Map<int, double> dailySales = {};
    for (var item in trend) {
      final date = DateTime.parse(item['created_at']);
      final day = date.weekday;
      final value = (item['price_at_purchase'] as num).toDouble() * (item['quantity'] as int);
      dailySales[day] = (dailySales[day] ?? 0) + value;
    }

    final List<FlSpot> spots = [];
    for (int i = 1; i <= 7; i++) {
      spots.add(FlSpot(i.toDouble(), dailySales[i] ?? 0));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weekly Sales Trend',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 220,
          padding: const EdgeInsets.fromLTRB(16, 32, 24, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                      if (value < 1 || value > 7) return const SizedBox.shrink();
                      return Text(
                        days[value.toInt() - 1],
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppColors.primary,
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.primary.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopProductsSection(PharmacistState state, L10n l10n) {
    final List<dynamic> topProductsRaw = state.stats?['topProducts'] ?? [];
    final products = topProductsRaw.map((e) => Product.fromJson(e)).toList();

    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Top Performing Products',
          () => setState(() => _currentIndex = 1),
          l10n,
        ),
        const SizedBox(height: 12),
        ...products.map((p) => GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailsPage(productId: p.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: p.images.isNotEmpty 
                      ? Image.network(p.images.first, width: 40, height: 40, fit: BoxFit.cover)
                      : Container(width: 40, height: 40, color: Colors.grey[200]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${p.soldCount ?? 0} units sold', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                  Text('ETB ${p.price}', style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildHeaderIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildWelcomeSection(dynamic profile, L10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.welcomeBack,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          '${profile?.firstName ?? "Pharmacist"}!',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(PharmacistState state, L10n l10n) {
    final stats = state.stats ?? {};
    final totalSales = stats['totalSales'] ?? 0.0;
    
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          l10n.totalSales,
          'ETB ${totalSales is num ? totalSales.toStringAsFixed(2) : '0.00'}',
          Iconsax.wallet_2,
          Colors.blue,
        ),
        _buildStatCard(
          l10n.pendingBookingsCount,
          '${stats['pendingOrders'] ?? '0'}',
          Iconsax.receipt_2,
          Colors.orange,
        ),
        _buildStatCard(
          l10n.totalServices,
          '${stats['totalProducts'] ?? '0'}',
          Iconsax.box,
          Colors.green,
        ),
        _buildStatCard(
          l10n.lowStock,
          '${stats['lowStockCount'] ?? '0'}',
          Iconsax.warning_2,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap, L10n l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        TextButton(onPressed: onTap, child: Text(l10n.seeAll)),
      ],
    );
  }

  Widget _buildRecentOrders(PharmacistState state) {
    if (state.orders.isEmpty) {
      return _buildEmptyState('No orders yet', Iconsax.receipt_item);
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.orders.take(3).length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = state.orders[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PharmacistOrderDetailPage(orderId: order.id),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Iconsax.receipt, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.orderNumber}',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'ETB ${order.totalAmount}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.orderStatus).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.orderStatus.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(order.orderStatus),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLowStockMedications(PharmacistState state) {
    final lowStock = state.medications
        .where((m) => m.quantity <= (m.lowStockThreshold ?? 5))
        .toList();

    if (lowStock.isEmpty) {
      return _buildEmptyState('Inventory healthy', Iconsax.box_tick);
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lowStock.take(3).length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final medication = lowStock[index];
        return ListTile(
          tileColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: medication.images.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(medication.images.first),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
          ),
          title: Text(
            medication.name,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            'Only ${medication.quantity} left',
            style: const TextStyle(color: Colors.red),
          ),
          trailing: const Icon(Iconsax.arrow_right_3, size: 16),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'dispensed':
        return AppColors.primary;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
