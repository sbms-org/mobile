import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/pharmacist_provider.dart';
import 'package:servicebook/core/services/pharmacist_service.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _transactions = [];
  List<Map<String, dynamic>> _paymentLogs = [];
  bool _loadingTx = true;
  bool _loadingLogs = true;
  String _statusFilter = 'all';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTransactions();
    _loadPaymentLogs();
  }

  Future<void> _loadTransactions() async {
    final service = ref.read(pharmacistServiceProvider);
    setState(() => _loadingTx = true);
    final data = await service.getTransactions(
      status: _statusFilter == 'all' ? null : _statusFilter,
    );
    if (mounted) setState(() { _transactions = data; _loadingTx = false; });
  }

  Future<void> _loadPaymentLogs() async {
    final service = ref.read(pharmacistServiceProvider);
    setState(() => _loadingLogs = true);
    final data = await service.getPaymentLogs();
    if (mounted) setState(() { _paymentLogs = data; _loadingLogs = false; });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': case 'paid': case 'success': return Colors.green;
      case 'pending': return Colors.orange;
      case 'failed': return Colors.red;
      case 'refunded': return Colors.purple;
      case 'cancelled': return Colors.grey;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.transactions,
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
            Tab(text: 'Transactions'),
            Tab(text: 'Payment Logs'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTransactionsTab(),
          _buildPaymentLogsTab(),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          color: AppColors.background,
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search transactions...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13),
                  prefixIcon: const Icon(Iconsax.search_normal, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () { _searchController.clear(); _loadTransactions(); },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onSubmitted: (_) => _loadTransactions(),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['all', 'completed', 'pending', 'failed', 'refunded'].map((s) {
                    final active = _statusFilter == s;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s[0].toUpperCase() + s.substring(1), style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
                        selected: active,
                        onSelected: (_) { setState(() => _statusFilter = s); _loadTransactions(); },
                        selectedColor: AppColors.primary,
                        labelStyle: GoogleFonts.poppins(color: active ? Colors.white : Colors.grey),
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loadingTx
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadTransactions,
                  child: _transactions.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [_buildEmptyState('No transactions found')],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final tx = _transactions[index];
                            final order = tx['order'] as Map<String, dynamic>?;
                            final customer = order?['customer'] as Map<String, dynamic>?;
                            final customerName = customer != null
                                ? '${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'.trim()
                                : 'Guest';
                            final status = tx['status'] as String? ?? 'pending';
                            final amount = (tx['amount'] as num?)?.toDouble() ?? 0;
                            final method = tx['payment_method'] as String? ?? '-';
                            final date = tx['created_at'] as String? ?? '';
                            final txId = (tx['chapa_tx_ref'] as String?) ?? (tx['transaction_id'] as String?) ?? tx['id'];
                            final orderNumber = order?['order_number'] as String? ?? '-';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: InkWell(
                                onTap: () => _showTxDetails(tx),
                                borderRadius: BorderRadius.circular(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Order #$orderNumber', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: _statusColor(status).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            status.toUpperCase(),
                                            style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: _statusColor(status)),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Iconsax.personalcard, size: 12, color: Colors.grey[400]),
                                        const SizedBox(width: 4),
                                        Expanded(child: Text(customerName, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey))),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Iconsax.card, size: 12, color: Colors.grey[400]),
                                        const SizedBox(width: 4),
                                        Text(method, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                                        const Spacer(),
                                        Text('ETB ${amount.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildPaymentLogsTab() {
    return _loadingLogs
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadPaymentLogs,
            child: _paymentLogs.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [_buildEmptyState('No payment logs')],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    itemCount: _paymentLogs.length,
                    itemBuilder: (context, index) {
                      final log = _paymentLogs[index];
                      final orderRel = log['order'] as Map<String, dynamic>?;
                      final orderNumber = orderRel?['order_number'] as String? ?? '-';
                      final status = log['status'] as String? ?? 'pending';
                      final amount = (log['amount'] as num?)?.toDouble() ?? 0;
                      final date = log['created_at'] as String? ?? '';
                      final method = log['payment_method'] as String? ?? '-';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _statusColor(status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Iconsax.receipt_item, color: _statusColor(status), size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Order #$orderNumber', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text('$method • ${date.split('T')[0]}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('ETB ${amount.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _statusColor(status).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(status.toUpperCase(), style: GoogleFonts.poppins(fontSize: 8, fontWeight: FontWeight.bold, color: _statusColor(status))),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          );
  }

  void _showTxDetails(Map<String, dynamic> tx) {
    final order = tx['order'] as Map<String, dynamic>?;
    final customer = order?['customer'] as Map<String, dynamic>?;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text('Transaction Details', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _detailRow('Transaction ID', tx['chapa_tx_ref'] ?? tx['transaction_id'] ?? tx['id']),
            _detailRow('Order', '#${order?['order_number'] ?? '-'}'),
            _detailRow('Customer', customer != null ? '${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'.trim() : 'Guest'),
            _detailRow('Amount', 'ETB ${((tx['amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}'),
            _detailRow('Method', tx['payment_method'] ?? '-'),
            _detailRow('Status', (tx['status'] as String? ?? '').toUpperCase()),
            _detailRow('Date', (tx['created_at'] as String? ?? '').split('T')[0]),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey)),
          Flexible(child: Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500), textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.empty_wallet, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(message, style: GoogleFonts.poppins(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
