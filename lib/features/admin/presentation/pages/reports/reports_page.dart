import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/report_controller.dart';
import 'package:hairsaloon/features/admin/model/report_model.dart';
import 'package:intl/intl.dart';

class ReportsPage extends StatelessWidget {
  final ReportController controller = Get.find<ReportController>();

  ReportsPage({super.key});

  // Beautiful date formatting
  String _formatDate(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString);
      return DateFormat('MMM dd, yyyy • HH:mm').format(dateTime);
    } catch (e) {
      return "Date not available";
    }
  }

  // Format amount with currency
  String _formatAmount(String amount) {
    try {
      final parsed = double.tryParse(amount) ?? 0;
      return '${parsed.toStringAsFixed(2)}৳';
    } catch (e) {
      return '$amount৳';
    }
  }

  // Get icon based on report type
  IconData _getReportIcon(String reportType) {
    switch (reportType.toLowerCase()) {
      case 'daily':
        return Icons.today;
      case 'weekly':
        return Icons.calendar_view_week;
      case 'monthly':
        return Icons.calendar_today;
      default:
        return Icons.assessment;
    }
  }

  // Get color based on report type
  Color _getReportColor(String reportType) {
    switch (reportType.toLowerCase()) {
      case 'daily':
        return Colors.blue;
      case 'weekly':
        return Colors.green;
      case 'monthly':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Beautiful report card widget
  Widget _buildReportCard(ReportModel report) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getReportColor(report.reportType).withOpacity(0.1),
              _getReportColor(report.reportType).withOpacity(0.05),
            ],
          ),
        ),
        child: ListTile(
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _getReportColor(report.reportType).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getReportIcon(report.reportType),
              color: _getReportColor(report.reportType),
              size: 24,
            ),
          ),
          title: Row(
            children: [
              Text(
                _formatAmount(report.totalAmount),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getReportColor(report.reportType).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  report.reportType.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _getReportColor(report.reportType),
                  ),
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.work_outline, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${report.totalServices} services',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _formatDate(report.dateGenerated ?? ''),
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getReportColor(report.reportType).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_ios,
              color: _getReportColor(report.reportType),
              size: 16,
            ),
          ),
        ),
      ),
    );
  }

  // Section header with statistics
  Widget _buildSectionHeader(String title, List<ReportModel> reports) {
    final totalAmount = reports.fold(0.0, (sum, report) {
      return sum + (double.tryParse(report.totalAmount) ?? 0);
    });
    
    final totalServices = reports.fold(0, (sum, report) => sum + report.totalServices);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.purple.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$totalServices services',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatAmount(totalAmount.toString()),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                'Total Revenue',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Empty state widget
  Widget _buildEmptyState(String message) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.assessment_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Report section
  Widget _buildReportSection(String title, RxList<ReportModel> reports) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (reports.isEmpty) {
        return _buildEmptyState("No $title reports available");
      }

      // Sort reports by date (newest first)
      final sortedReports = List<ReportModel>.from(reports)
        ..sort((a, b) {
          try {
            final dateA = DateTime.parse(a.dateGenerated ?? '');
            final dateB = DateTime.parse(b.dateGenerated ?? '');
            return dateB.compareTo(dateA);
          } catch (e) {
            return 0;
          }
        });

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(title, sortedReports),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedReports.length,
            itemBuilder: (context, index) => _buildReportCard(sortedReports[index]),
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }

  // Summary statistics
  Widget _buildSummaryStats() {
    return Obx(() {
      final allReports = [
        ...controller.dailyReports,
        ...controller.weeklyReports,
        ...controller.monthlyReports,
      ];

      if (allReports.isEmpty) return const SizedBox();

      final totalRevenue = allReports.fold(0.0, (sum, report) {
        return sum + (double.tryParse(report.totalAmount) ?? 0);
      });

      final totalServices = allReports.fold(0, (sum, report) => sum + report.totalServices);

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue, Colors.purple],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(Icons.attach_money, 'Total Revenue', _formatAmount(totalRevenue.toString())),
            _buildStatItem(Icons.work, 'Total Services', totalServices.toString()),
            _buildStatItem(Icons.assessment, 'Total Reports', allReports.length.toString()),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          "Financial Reports",
          style: TextStyle(fontWeight: FontWeight.bold),
          ),
        centerTitle: true,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchAllReports,
            tooltip: 'Refresh Reports',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.fetchAllReports,
        color: Colors.blueAccent,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildSummaryStats(),
              _buildReportSection("Daily Reports", controller.dailyReports),
              _buildReportSection("Weekly Reports", controller.weeklyReports),
              _buildReportSection("Monthly Reports", controller.monthlyReports),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.fetchAllReports,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.refresh),
        tooltip: 'Refresh Reports',
      ),
    );
  }
}