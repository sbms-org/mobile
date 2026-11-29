import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/loyalty_model.dart';
import '../../../../core/providers/loyalty_provider.dart';

class LoyaltyPointsPage extends ConsumerStatefulWidget {
  const LoyaltyPointsPage({super.key});

  @override
  ConsumerState<LoyaltyPointsPage> createState() => _LoyaltyPointsPageState();
}

class _LoyaltyPointsPageState extends ConsumerState<LoyaltyPointsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(loyaltyProvider.notifier).loadPoints();
      ref.read(loyaltyProvider.notifier).loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loyaltyProvider);

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: Text(
          'Loyalty Points',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(loyaltyProvider.notifier).loadPoints();
          ref.read(loyaltyProvider.notifier).loadTransactions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildPointsCard(state),
              const SizedBox(height: 16),
              _buildTierSection(state),
              const SizedBox(height: 16),
              if (state.points != null && state.points!.pointsBalance > 0)
                _buildRedeemButton(),
              if (state.points != null && state.points!.pointsBalance > 0)
                const SizedBox(height: 16),
              _buildTransactionHistory(state),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPointsCard(LoyaltyState state) {
    final points = state.points;
    final balance = points?.pointsBalance ?? 0;
    final tier = points?.tier ?? 'bronze';
    final tierInfo = _tierInfo(tier);

    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D61E7), Color(0xFF3852B4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D61E7).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: state.isLoadingPoints
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white))
          : Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Points',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: tierInfo.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: tierInfo.color.withOpacity(0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(tierInfo.icon, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            tierInfo.label,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$balance',
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Icon(
                        Iconsax.star,
                        size: 28,
                        color: Colors.amber.shade300,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${balance} point${balance == 1 ? '' : 's'} available',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildTierSection(LoyaltyState state) {
    final points = state.points;
    final tier = points?.tier ?? 'bronze';
    final lifetime = points?.lifetimePoints ?? 0;
    final tierInfo = _tierInfo(tier);

    final nextTier = _nextTier(tier);
    final progress =
        nextTier != null ? (lifetime / nextTier.threshold).clamp(0.0, 1.0) : 1.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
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
            children: [
              Icon(tierInfo.icon, size: 20, color: tierInfo.color),
              const SizedBox(width: 8),
              Text(
                '${tierInfo.label} Member',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (nextTier != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${tierInfo.label}',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  '${nextTier.label}',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(tierInfo.color),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${nextTier.threshold - lifetime} more points to ${nextTier.label}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ] else
            Text(
              'Highest tier reached!',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.green.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRedeemButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: () => _showRedeemDialog(),
          icon: const Icon(Iconsax.gift, color: Colors.white),
          label: Text(
            'Redeem Points',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFB74D),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionHistory(LoyaltyState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'Transaction History',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          if (state.isLoadingTransactions)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.transactions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Iconsax.receipt, size: 48, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text(
                      'No transactions yet',
                      style: GoogleFonts.poppins(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Start earning points with your orders!',
                      style: GoogleFonts.poppins(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._groupedTransactions(state.transactions).entries.map(
                  (entry) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                        child: Text(
                          _formatDateHeader(entry.key),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      ...entry.value.map((txn) => _buildTransactionTile(txn)),
                    ],
                  ),
                ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(LoyaltyTransaction txn) {
    final isCredit = txn.type == 'earn' || txn.points > 0;
    final sign = isCredit ? '+' : '';
    final txnColor = isCredit ? Colors.green.shade600 : AppColors.error;

    return ListTile(
      dense: true,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (isCredit ? Colors.green : Colors.red).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          isCredit ? Iconsax.add_circle : Iconsax.minus_cirlce,
          color: txnColor,
          size: 20,
        ),
      ),
      title: Text(
        txn.description ?? _typeLabel(txn.type),
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        _formatDateTime(txn.createdAt),
        style: GoogleFonts.poppins(
          fontSize: 11,
          color: Colors.grey.shade500,
        ),
      ),
      trailing: Text(
        '$sign${txn.points}',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: txnColor,
        ),
      ),
    );
  }

  void _showRedeemDialog() {
    final state = this.ref.read(loyaltyProvider);
    final balance = state.points?.pointsBalance ?? 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Iconsax.gift, color: Color(0xFFFFB74D)),
            const SizedBox(width: 8),
            Text(
              'Redeem Points',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You have $balance points available.',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Text(
              'Enter the number of points to redeem (min: 100):',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'e.g. 100',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
              ),
              controller: TextEditingController(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Redeem feature coming soon'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB74D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Redeem',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Map<DateTime, List<LoyaltyTransaction>> _groupedTransactions(
      List<LoyaltyTransaction> transactions) {
    final map = <DateTime, List<LoyaltyTransaction>>{};
    for (final txn in transactions) {
      final date = DateTime(txn.createdAt.year, txn.createdAt.month, txn.createdAt.day);
      map.putIfAbsent(date, () => []).add(txn);
    }
    return map;
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) return 'Today';
    if (date == yesterday) return 'Yesterday';
    return DateFormat('MMM dd, yyyy').format(date);
  }

  String _formatDateTime(DateTime dt) {
    return DateFormat('MMM dd, yyyy  h:mm a').format(dt);
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'earn':
        return 'Points Earned';
      case 'redeem':
        return 'Points Redeemed';
      case 'bonus':
        return 'Bonus Points';
      case 'expired':
        return 'Points Expired';
      default:
        return type;
    }
  }

  ({String label, Color color, IconData icon}) _tierInfo(String tier) {
    switch (tier.toLowerCase()) {
      case 'bronze':
        return (
          label: 'Bronze',
          color: const Color(0xFFCD7F32),
          icon: Iconsax.award,
        );
      case 'silver':
        return (
          label: 'Silver',
          color: const Color(0xFFC0C0C0),
          icon: Iconsax.award,
        );
      case 'gold':
        return (
          label: 'Gold',
          color: const Color(0xFFFFD700),
          icon: Iconsax.star,
        );
      case 'platinum':
        return (
          label: 'Platinum',
          color: const Color(0xFFE5E4E2),
          icon: Iconsax.award,
        );
      default:
        return (
          label: 'Bronze',
          color: const Color(0xFFCD7F32),
          icon: Iconsax.award,
        );
    }
  }

  ({String label, int threshold})? _nextTier(String tier) {
    switch (tier.toLowerCase()) {
      case 'bronze':
        return (label: 'Silver', threshold: 500);
      case 'silver':
        return (label: 'Gold', threshold: 2000);
      case 'gold':
        return (label: 'Platinum', threshold: 5000);
      case 'platinum':
        return null;
      default:
        return (label: 'Silver', threshold: 500);
    }
  }
}
