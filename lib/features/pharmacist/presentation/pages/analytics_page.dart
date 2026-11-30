import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/pharmacist_provider.dart';
import 'package:servicebook/core/services/pharmacist_service.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _salesReport;
  Map<String, dynamic>? _productPerformance;
  bool _loadingSales = true;
  bool _loadingProducts = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final service = ref.read(pharmacistServiceProvider);
    setState(() => _loadingSales = true);
    final sales = await service.getAnalyticsSalesReport();
    if (mounted) setState(() { _salesReport = sales; _loadingSales = false; });

    setState(() => _loadingProducts = true);
    final products = await service.getProductPerformance();
    if (mounted) setState(() { _productPerformance = products; _loadingProducts = false; });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.analytics,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'Sales Report'),
            Tab(text: 'Product Performance'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSalesReportTab(l10n),
          _buildProductPerformanceTab(l10n),
        ],
      ),
    );
  }

  Widget _buildSalesReportTab(L10n l10n) {
    if (_loadingSales) {
      return const Center(child: CircularProgressIndicator());
    }
    final sr = _salesReport;
    final totalSales = (sr?['totalSales'] as num?)?.toDouble() ?? 0;
    final totalOrders = sr?['totalOrders'] as int? ?? 0;
    final totalItems = sr?['totalItems'] as int? ?? 0;
    final avgOrderValue = totalOrders > 0 ? totalSales / totalOrders : 0;
    final salesByDate = (sr?['salesByDate'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildKpiCard('Total Sales', 'ETB ${totalSales.toStringAsFixed(2)}', Iconsax.money_send, Colors.green, flex: 2),
                const SizedBox(width: 12),
                _buildKpiCard('Orders', '$totalOrders', Iconsax.receipt_2, Colors.blue, flex: 1),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildKpiCard('Avg Order', 'ETB ${avgOrderValue.toStringAsFixed(2)}', Iconsax.chart_2, Colors.purple, flex: 1),
                const SizedBox(width: 12),
                _buildKpiCard('Items Sold', '$totalItems', Iconsax.box, Colors.orange, flex: 1),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Sales Breakdown',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            if (salesByDate.isEmpty)
              _buildEmptyState('No completed sales yet')
            else
              ...salesByDate.map((d) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text(d['date'], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500))),
                    Expanded(child: Text('${d['itemsSold']} sold', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey))),
                    Text('ETB ${(d['totalSales'] as num).toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildProductPerformanceTab(L10n l10n) {
    if (_loadingProducts) {
      return const Center(child: CircularProgressIndicator());
    }
    final pp = _productPerformance;
    final topSelling = (pp?['topSelling'] as List?) ?? [];
    final lowStock = (pp?['lowStock'] as List?) ?? [];
    final totalProducts = pp?['totalProducts'] as int? ?? 0;
    final lowStockCount = pp?['lowStockCount'] as int? ?? 0;
    final totalViews = pp?['totalViews'] as int? ?? 0;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildKpiCard('Total Products', '$totalProducts', Iconsax.box, Colors.blue, flex: 1),
                const SizedBox(width: 12),
                _buildKpiCard('Low Stock', '$lowStockCount', Iconsax.warning_2, Colors.red, flex: 1),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _buildKpiCard('Total Views', '$totalViews', Iconsax.eye, Colors.teal, flex: 1),
            ),
            const SizedBox(height: 24),
            Text(
              'Top Selling Products',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            if (topSelling.isEmpty)
              _buildEmptyState('No products sold yet')
            else
              ...topSelling.take(5).map((p) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'] ?? '', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                          Text('Sold: ${p['sold_count'] ?? 0}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Text(
                      'ETB ${((p['sold_count'] ?? 0) * ((p['price'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              )),
            const SizedBox(height: 24),
            Text(
              'Low Stock Alerts',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            if (lowStock.isEmpty)
              _buildEmptyState('All products well-stocked')
            else
              ...lowStock.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Iconsax.warning_2, color: Colors.red, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'] ?? '', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                          Text('${p['quantity'] ?? 0} remaining', style: GoogleFonts.poppins(fontSize: 11, color: Colors.red)),
                        ],
                      ),
                    ),
                    Text(
                      'ETB ${((p['price'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text(title, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(message, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.grey)),
    );
  }
}
