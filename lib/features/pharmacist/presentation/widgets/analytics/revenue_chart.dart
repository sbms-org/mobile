import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

enum RevenuePeriod { daily, weekly, monthly }

class RevenueChart extends StatefulWidget {
  final List<Map<String, dynamic>> revenueData;

  const RevenueChart({super.key, required this.revenueData});

  @override
  State<RevenueChart> createState() => _RevenueChartState();
}

class _RevenueChartState extends State<RevenueChart> {
  RevenuePeriod _selectedPeriod = RevenuePeriod.daily;

  List<_RevenuePoint> _getFilteredData() {
    final now = DateTime.now();
    final data = widget.revenueData.map((e) {
      final date = DateTime.parse(e['created_at'] as String);
      final amount = (e['quantity'] as int) * (e['price_at_purchase'] as num).toDouble();
      return _RevenuePoint(date: date, amount: amount);
    }).toList();

    data.sort((a, b) => a.date.compareTo(b.date));

    switch (_selectedPeriod) {
      case RevenuePeriod.daily:
        final cutoff = now.subtract(const Duration(days: 7));
        return data.where((p) => p.date.isAfter(cutoff)).toList();
      case RevenuePeriod.weekly:
        final cutoff = now.subtract(const Duration(days: 30));
        return data.where((p) => p.date.isAfter(cutoff)).toList();
      case RevenuePeriod.monthly:
        final cutoff = now.subtract(const Duration(days: 365));
        return data.where((p) => p.date.isAfter(cutoff)).toList();
    }
  }

  List<FlSpot> _buildSpots(List<_RevenuePoint> points) {
    if (points.isEmpty) return [];

    final Map<String, double> aggregated = {};
    for (final p in points) {
      String key;
      switch (_selectedPeriod) {
        case RevenuePeriod.daily:
          key = '${p.date.month}/${p.date.day}';
          break;
        case RevenuePeriod.weekly:
          final weekStart = p.date.subtract(Duration(days: p.date.weekday - 1));
          key = '${weekStart.month}/${weekStart.day}';
          break;
        case RevenuePeriod.monthly:
          key = '${p.date.year}-${p.date.month.toString().padLeft(2, '0')}';
          break;
      }
      aggregated[key] = (aggregated[key] ?? 0) + p.amount;
    }

    final sortedKeys = aggregated.keys.toList();
    return sortedKeys.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), aggregated[e.value]!);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _getFilteredData();
    final spots = _buildSpots(filtered);
    final days = filtered.map((p) => p.date).toSet().length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Revenue Overview',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Row(
              children: RevenuePeriod.values.map((period) {
                final isSelected = period == _selectedPeriod;
                return Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPeriod = period),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        period.name[0].toUpperCase() + period.name.substring(1),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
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
          child: spots.isEmpty
              ? const Center(
                  child: Text(
                    'No revenue data available',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 22,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= spots.length) {
                              return const SizedBox.shrink();
                            }
                            final keys = filtered
                                .map((p) => '${p.date.month}/${p.date.day}')
                                .toSet()
                                .toList();
                            if (index >= keys.length) {
                              return const SizedBox.shrink();
                            }
                            final label = keys[index];
                            if (spots.length > 7 && index % (spots.length ~/ 5 + 1) != 0) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey,
                                ),
                              ),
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
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: spots.length <= 14,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 3,
                              color: AppColors.primary,
                              strokeWidth: 0,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primary.withOpacity(0.08),
                        ),
                      ),
                    ],
                    minY: 0,
                  ),
                ),
        ),
      ],
    );
  }
}

class _RevenuePoint {
  final DateTime date;
  final double amount;

  const _RevenuePoint({required this.date, required this.amount});
}
