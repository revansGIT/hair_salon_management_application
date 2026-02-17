// lib/features/employee/presentation/dashboard/employee_dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/dashboard_card.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/dashboard_menu_item.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/revenue_chart.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_transaction_controller.dart'; // ADDED
import 'package:hairsaloon/features/employee/employee_routes.dart';
import 'package:intl/intl.dart'; // Needed for date formatting

class MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}

class DashboardSectionHeader extends StatelessWidget {
  final String title;
  const DashboardSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
    );
  }
}

class EmployeeDashboardPage extends StatelessWidget {
  EmployeeDashboardPage({super.key});

  // REMOVED ReportController & Admin TransactionController
  // ADDED EmployeeTransactionController
  final transactionController = Get.find<EmployeeTransactionController>();
  final employeeServiceController = Get.find<EmployeeServiceController>();
  final auth = Get.find<AuthStorage>();

  List<MenuItem> get menuItems => [
    MenuItem(
      icon: Icons.account_balance_wallet_outlined,
      title: 'My Balance',
      onTap: () => Get.toNamed(EmployeeRoutes.balance),
    ),
    MenuItem(
      icon: Icons.local_offer_outlined,
      title: 'My Services',
      onTap: () => Get.toNamed(EmployeeRoutes.services),
    ),
    MenuItem(
      icon: Icons.calendar_month_outlined,
      title: 'New Booking',
      onTap: () => Get.toNamed(EmployeeRoutes.booking),
    ),
    MenuItem(
      icon: Icons.receipt_long_outlined,
      title: 'My Transactions',
      onTap: () => Get.toNamed(EmployeeRoutes.transactions),
    ),
    MenuItem(
      icon: Icons.monetization_on_outlined,
      title: 'My Revenue',
      onTap: () => Get.toNamed(EmployeeRoutes.revenue),
    ),

    // 🔥 NEW FOR EMPLOYEE
    MenuItem(
      icon: Icons.account_balance_outlined,
      title: 'Withdraws',
      onTap: () => Get.toNamed('/employee/withdraw'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Trigger fetch if empty (optional, but good for first load)
    if (transactionController.myTransactions.isEmpty) {
       transactionController.fetchMyTransactions();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Employee Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              transactionController.fetchMyTransactions();
              // FIX: Change fetchServices() to fetchEmployeeServices()
              employeeServiceController.fetchEmployeeServices();
            },
          )
        ],
      ),
      body: Obx(() {
        if (employeeServiceController.isLoading.value ||
            transactionController.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        // --- DATA CALCULATION ---
        final transactions = transactionController.myTransactions;
        final totalServices = employeeServiceController.myServices.length;
        final totalBookings = transactions.length;

        final now = DateTime.now();
        
        // 1. Today's Revenue
        final todayTransactions = transactions.where((t) {
          return t.date.year == now.year && 
                 t.date.month == now.month && 
                 t.date.day == now.day;
        });
        
        final double todayRevenueVal = todayTransactions.fold(0.0, 
          (sum, t) => sum + (t.employeeShare ?? 0.0)
        );

        // 2. Monthly Revenue
        final monthlyTransactions = transactions.where((t) {
          return t.date.year == now.year && 
                 t.date.month == now.month;
        });

        final double monthRevenueVal = monthlyTransactions.fold(0.0, 
          (sum, t) => sum + (t.employeeShare ?? 0.0)
        );

        // 3. Total Lifetime Earnings
        final double totalEmployeeRevenue = transactions.fold(0.0, 
          (sum, t) => sum + (t.employeeShare ?? 0.0)
        );

        // 4. Chart Data (Group by Day)
        // We group transactions by date to show a trend line
        final Map<String, double> groupedData = {};
        
        for (var t in transactions) {
          // Format: 2023-10-25
          String dateKey = DateFormat('yyyy-MM-dd').format(t.date);
          double share = t.employeeShare ?? 0.0;
          
          if (groupedData.containsKey(dateKey)) {
            groupedData[dateKey] = groupedData[dateKey]! + share;
          } else {
            groupedData[dateKey] = share;
          }
        }

        // Convert map to list for the chart widget
        final chartData = groupedData.entries.map((entry) {
          return {
            "date": entry.key, // Ensure your RevenueChart parses this string correctly
            "amount": entry.value,
          };
        }).toList();

        // Sort by date so chart flows correctly
        chartData.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));

        // --- UI ---
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Welcome Banner
              _buildWelcomeBanner(),
              const SizedBox(height: 24),

              // 🔹 Quick Access Section
              const DashboardSectionHeader(title: 'Quick Access'),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: menuItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (_, i) => DashboardMenuItem(
                  icon: menuItems[i].icon,
                  title: menuItems[i].title,
                  onTap: menuItems[i].onTap,
                ),
              ),

              const SizedBox(height: 32),

              // 🔹 Overview Section
              const DashboardSectionHeader(title: 'Performance Overview'),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DashboardCard(
                      title: 'My Services',
                      value: '$totalServices',
                      subtitle: 'Active services',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DashboardCard(
                      title: 'My Bookings',
                      value: '$totalBookings',
                      subtitle: 'Total bookings',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DashboardCard(
                      title: "Today's Revenue",
                      value: '${todayRevenueVal.toStringAsFixed(2)} BDT',
                      subtitle: 'Daily earnings',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DashboardCard(
                      title: 'Monthly Revenue',
                      value: '${monthRevenueVal.toStringAsFixed(2)} BDT',
                      subtitle: 'Month to date',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // 🔹 Total Earnings Card
              if (totalEmployeeRevenue > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DashboardSectionHeader(title: 'Total Earnings'),
                    const SizedBox(height: 16),
                    DashboardCard(
                      title: 'Lifetime Earnings',
                      value: '${totalEmployeeRevenue.toStringAsFixed(2)} BDT',
                      subtitle: 'From all bookings',
                      backgroundColor: AppColors.secondary.withOpacity(0.1),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),

              // 🔹 Revenue Chart
              if (chartData.isNotEmpty) ...[
                const DashboardSectionHeader(title: 'Revenue Trend'),
                const SizedBox(height: 16),
                RevenueChart(data: chartData),
                const SizedBox(height: 16),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildWelcomeBanner() {
    final userName = auth.user?.name ?? auth.getEmail?.split('@').first ?? 'Employee';
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, $userName! 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage your services and track your earnings',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          // Quick Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                icon: Icons.work_outline,
                label: 'Services',
                value: '${employeeServiceController.myServices.length}',
              ),
              _buildStatItem(
                icon: Icons.attach_money,
                label: 'Status',
                value: 'Active',
              ),
              _buildStatItem(
                icon: Icons.check_circle_outline,
                label: 'Mode',
                value: 'Online',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}