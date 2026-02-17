// lib/features/admin/presentation/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/admin_routes.dart';
import 'package:hairsaloon/features/admin/controller/admin_dashboard_controller.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/dashboard_card.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/dashboard_menu_item.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/revenue_chart.dart';
import 'package:hairsaloon/features/admin/presentation/widgets/recent_transactions.dart';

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

// Helper Widget for consistent section titles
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

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});
  final controller = Get.find<AdminDashboardController>();

  List<MenuItem> get menuItems => [
    MenuItem(
      icon: Icons.business_outlined,
      title: 'Organization',
      onTap: () => Get.toNamed('/admin/organization'),
    ),
    MenuItem(
      icon: Icons.group_add_outlined,
      title: 'Employees',
      onTap: () => Get.toNamed('/admin/employees'),
    ),
    MenuItem(
      icon: Icons.subscriptions_outlined,
      title: 'Subscription',
      onTap: () => Get.toNamed('/admin/subscription'),
    ),
    MenuItem(
      icon: Icons.design_services_outlined,
      title: 'Services',
      onTap: () => Get.toNamed('/admin/services'),
    ),
    MenuItem(
      icon: Icons.people_outlined,
      title: 'Customers',
      onTap: () => Get.toNamed('/admin/customers'),
    ),
    MenuItem(
      icon: Icons.attach_money_outlined,
      title: 'Transactions',
      onTap: () => Get.toNamed('/admin/transactions'),
    ),

    // 🔥 NEW
    MenuItem(
      icon: Icons.account_balance_outlined,
      title: 'Withdraws',
      onTap: () => Get.toNamed(AdminRoutes.withdraw),
    ),

    MenuItem(
      icon: Icons.money_off_outlined,
      title: 'Expenses',
      onTap: () => Get.toNamed('/admin/expenses'),
    ),
    MenuItem(
      icon: Icons.bar_chart_outlined,
      title: 'Reports',
      onTap: () => Get.toNamed('/admin/reports'),
    ),
    MenuItem(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Balance',
      onTap: () => Get.toNamed('/admin/balance'),
    ),
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Get.back(),
          tooltip: 'Back',
        ),
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Top Grid Buttons (Quick Access)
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

              // 🔹 Stats & Chart Section (Overview)
              const DashboardSectionHeader(title: 'Overview'),
              const SizedBox(height: 16),
              
              // Stats Row 1
              Row(
                children: [
                  Expanded(child: DashboardCard(title: 'Employees', value: '${controller.employeeCount.value}')),
                  const SizedBox(width: 16),
                  Expanded(child: DashboardCard(title: 'Services', value: '${controller.serviceCount.value}')),
                ],
              ),
              const SizedBox(height: 16),
              // Stats Row 2
              Row(
                children: [
                  Expanded(child: DashboardCard(title: 'Transactions', value: '${controller.transactionCount.value}')),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DashboardCard(
                      title: 'Total Revenue',
                      value: '\$${controller.totalRevenue.value.toStringAsFixed(2)}',
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),

              // 🔹 Revenue Chart
              const DashboardSectionHeader(title: 'Revenue Trend'),
              const SizedBox(height: 16),
              RevenueChart(data: controller.revenueChartData),
              
              const SizedBox(height: 32),

              // 🔹 Recent Transactions
              const DashboardSectionHeader(title: 'Recent Activity'),
              const SizedBox(height: 16),
              RecentTransactions(transactions: controller.recentTransactions),
              
              const SizedBox(height: 16),
            ],
          ),
        );
      }),
    );
  }
}