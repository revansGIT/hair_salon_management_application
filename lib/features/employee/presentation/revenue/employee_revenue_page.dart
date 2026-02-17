// lib/features/employee/presentation/revenue/employee_revenue_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/employee/controller/employee_transaction_controller.dart';
import 'package:hairsaloon/features/admin/model/transaction_model.dart';
import 'package:intl/intl.dart';

class EmployeeRevenuePage extends StatelessWidget {
  EmployeeRevenuePage({super.key});
  
  // Use EmployeeTransactionController instead of TransactionController
  final employeeTransactionController = Get.find<EmployeeTransactionController>();

  // Calculate earnings with proper date filtering
  // Since we're using EmployeeTransactionController, it only returns employee's transactions
  double _calculateEarnings(List<DateTime> dateRange) {
    final myEarnings = employeeTransactionController.myTransactions
        .where((t) => 
            t.type == 'employee_revenue' &&
            t.date != null &&
            _isDateInRange(t.date!, dateRange)
        )
        .toList();

    return myEarnings.fold(0.0, (sum, t) => sum + (t.amount ?? 0.0));
  }

  bool _isDateInRange(DateTime date, List<DateTime> range) {
    return date.isAfter(range.last) && date.isBefore(range.first.add(const Duration(days: 1)));
  }

  // Date ranges
  List<DateTime> _getTodayRange() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return [startOfDay, now];
  }

  List<DateTime> _getWeekRange() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return [startOfDay, now];
  }

  List<DateTime> _getMonthRange() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return [startOfMonth, now];
  }

  // Get recent transactions for employee
  // Since we're using EmployeeTransactionController, all transactions are for this employee
  List<TransactionModel> _getRecentTransactions() {
    return employeeTransactionController.myTransactions
        .where((t) => t.type == 'employee_revenue')
        .toList()
      ..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
  }

  // Format date nicely
  String _formatDate(DateTime? date) {
    if (date == null) return "Unknown date";
    return DateFormat('MMM dd, yyyy • HH:mm').format(date);
  }

  // Format amount with currency
  String _formatAmount(double amount) {
    return '${amount.toStringAsFixed(2)}৳';
  }

  // Beautiful revenue card
  Widget _buildRevenueCard(String title, double amount, Color color, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.1),
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  _formatAmount(amount),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Your earnings share",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Transaction list item
  Widget _buildTransactionItem(TransactionModel transaction) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.attach_money,
            color: Colors.green,
            size: 20,
          ),
        ),
        title: Text(
          transaction.details ?? "Booking Revenue",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          _formatDate(transaction.date),
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatAmount(transaction.amount ?? 0),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                "Revenue",
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Empty state for transactions
  Widget _buildEmptyTransactions() {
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
            Icons.attach_money_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            "No Revenue Yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Your revenue will appear here after completed bookings",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // Loading state
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            "Loading your revenue...",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // Header with total earnings
  Widget _buildHeader(double totalEarnings) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.secondary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_wallet,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Total Earnings",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatAmount(totalEarnings),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Your total revenue share from all bookings",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "My Revenue",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        elevation: 2,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: employeeTransactionController.fetchMyTransactions,
            tooltip: 'Refresh Revenue',
          ),
        ],
      ),
      body: Obx(() {
        if (employeeTransactionController.isLoading.value) {
          return _buildLoadingState();
        }

        // Calculate earnings
        final todayEarnings = _calculateEarnings(_getTodayRange());
        final weekEarnings = _calculateEarnings(_getWeekRange());
        final monthEarnings = _calculateEarnings(_getMonthRange());
        final recentTransactions = _getRecentTransactions();
        final totalEarnings = recentTransactions.fold(0.0, (sum, t) => sum + (t.amount ?? 0.0));

        return RefreshIndicator(
          onRefresh: () async {
            await employeeTransactionController.fetchMyTransactions();
          },
          color: AppColors.primary,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with total earnings
                _buildHeader(totalEarnings),

                // Revenue Overview Cards
                const Text(
                  "Revenue Overview",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),

                // Today and Week cards
                Row(
                  children: [
                    Expanded(
                      child: _buildRevenueCard(
                        "Today",
                        todayEarnings,
                        Colors.blue,
                        Icons.today,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildRevenueCard(
                        "This Week",
                        weekEarnings,
                        Colors.green,
                        Icons.calendar_view_week,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Month card
                _buildRevenueCard(
                  "This Month",
                  monthEarnings,
                  Colors.orange,
                  Icons.calendar_today,
                ),

                const SizedBox(height: 24),

                // Recent Transactions
                Row(
                  children: [
                    const Text(
                      "Recent Transactions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "Total: ${recentTransactions.length}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Transactions List
                if (recentTransactions.isEmpty)
                  _buildEmptyTransactions()
                else
                  ...recentTransactions.take(10).map(_buildTransactionItem).toList(),

                const SizedBox(height: 20),

                // View All Button if there are more transactions
                if (recentTransactions.length > 10)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // You could implement a full transactions list page here
                        Get.snackbar(
                          "Info",
                          "All transactions view coming soon!",
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      child: Text(
                        "View All Transactions (${recentTransactions.length})",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }
}