import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hairsaloon/core/themes/themes.dart';

class RevenueChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const RevenueChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Text('No revenue data available for charting.'),
      );
    }

    // Determine the max Y value for appropriate scaling (add 20% margin)
    final double maxY = data.map((e) => e['amount'] as double).reduce((a, b) => a > b ? a : b) * 1.2;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revenue Trend',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  // Set max Y value
                  maxY: maxY,
                  minY: 0,
                  
                  titlesData: FlTitlesData(
                    show: true,
                    // Top and right titles are hidden by passing AxisTitles() with no SideTitles.
                    topTitles: const AxisTitles(), 
                    rightTitles: const AxisTitles(), 
                    
                    // Bottom Titles (X-axis labels)
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < 0 || value.toInt() >= data.length) return const SizedBox.shrink();
                          return SideTitleWidget(
                            meta: meta, // FIXED: Use meta parameter
                            space: 8,
                            child: Text(
                              // Show only the date part (skip year if present)
                              _formatDate(data[value.toInt()]['date'].toString()),
                              style: const TextStyle(fontSize: 10, color: AppColors.hint),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // Left Titles (Y-axis labels)
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          // Format to show 0, max/2, and max labels
                          if (value == 0 || value == maxY / 2 || value == maxY) {
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                value.toStringAsFixed(0),
                                style: const TextStyle(fontSize: 10, color: AppColors.hint)
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawHorizontalLine: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => const FlLine(
                      color: AppColors.surface,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(enabled: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data
                          .asMap()
                          .entries
                          .map((e) => FlSpot(
                                e.key.toDouble(),
                                e.value['amount'] * 1.0,
                              ))
                          .toList(),
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primary.withOpacity(0.1), // Shaded area
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to format date for display
  String _formatDate(String dateString) {
    try {
      // If date is in format "2024-01-15", show "Jan 15"
      final parts = dateString.split('-');
      if (parts.length >= 3) {
        final month = int.parse(parts[1]);
        final day = int.parse(parts[2]);
        final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        return '${monthNames[month - 1]} $day';
      }
      return dateString;
    } catch (e) {
      return dateString;
    }
  }
}