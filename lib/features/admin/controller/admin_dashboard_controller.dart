// lib/features/admin/controller/admin_dashboard_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import '../services/admin_api_service.dart';

class AdminDashboardController extends GetxController {
  final AdminApiService api;
  AdminDashboardController(this.api);

  var isLoading = false.obs;
  var employeeCount = 0.obs;
  var serviceCount = 0.obs;
  var customerCount = 0.obs;
  var transactionCount = 0.obs;
  var expenseCount = 0.obs;
  var totalRevenue = 0.0.obs;
  var totalExpenses = 0.0.obs;

  var revenueChartData = <Map<String, dynamic>>[].obs;
  var recentTransactions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    isLoading.value = true;
    try {
      // Fetch all data concurrently
      final eRes = await api.get('/employee/employees/');
      final sRes = await api.get('/service/services/');
      final tRes = await api.get('/transaction/transactions/');
      final expRes = await api.get('/Expense/expenses/');
      final cRes = await api.get('/customer/customers/');

      // Process employee count
      if (eRes.statusCode == 200) {
        employeeCount.value = (jsonDecode(eRes.body) as List).length;
      }

      // Process service count
      if (sRes.statusCode == 200) {
        serviceCount.value = (jsonDecode(sRes.body) as List).length;
      }

      if (cRes.statusCode == 200) {
        customerCount.value = (jsonDecode(cRes.body) as List).length;
      }

      // Process expenses
      if (expRes.statusCode == 200) {
        final expenses = jsonDecode(expRes.body) as List<dynamic>;
        expenseCount.value = expenses.length;
        
        // Calculate total expenses
        double expensesTotal = 0;
        for (var expense in expenses) {
          final amount = double.tryParse(expense['amount']?.toString() ?? '0') ?? 0;
          expensesTotal += amount;
        }
        totalExpenses.value = expensesTotal;
      }

      // Process transactions
      if (tRes.statusCode == 200) {
        final tx = jsonDecode(tRes.body) as List<dynamic>;
        transactionCount.value = tx.length;
        
        // Calculate total revenue and prepare chart/recent data
        double revenueTotal = 0;
        List<Map<String, dynamic>> recent = [];
        Map<String, double> dailyTotals = {};

        for (Map<String, dynamic> item in tx.cast<Map<String, dynamic>>()) {
          final amt = double.tryParse(item['amount']?.toString() ?? '0') ?? 0;
          revenueTotal += amt;

          // Get date for chart grouping
          String rawDate = (item['created_at'] ?? '').toString();
          String date = rawDate.contains('T') ? rawDate.split('T').first : rawDate;
          dailyTotals[date] = (dailyTotals[date] ?? 0) + amt;

          // Build recent list (limit to 5)
          if (recent.length < 5) {
            recent.add({
              'service': item['service_name'] ?? 'Unknown',
              'amount': amt,
              'date': date,
              'employee': item['employee_name'] ?? 'N/A',
            });
          }
        }
        
        totalRevenue.value = revenueTotal;
        recentTransactions.value = recent;
        
        // Prepare chart data
        revenueChartData.value = dailyTotals.entries
            .map((e) => {'date': e.key, 'amount': e.value})
            .toList()
            ..sort((a, b) {
              final dateA = a['date'] as String;
              final dateB = b['date'] as String;
              return dateA.compareTo(dateB);
            });
      }
    } catch (e) {
      print('Dashboard fetch error: $e');
      Get.snackbar('Error', 'Failed to load dashboard data');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Optional: Refresh dashboard
  Future<void> refreshDashboard() async {
    await fetchDashboard();
  }
}