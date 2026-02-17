// lib/features/employee/presentation/balance/employee_balance_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/employee/controller/employee_balance_controller.dart';

class EmployeeBalancePage extends StatelessWidget {
  EmployeeBalancePage({super.key});

  final controller = Get.find<EmployeeBalanceController>();

  String _fmt(double v) => "${v.toStringAsFixed(2)}৳";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("My Balance",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        elevation: 1,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchMyBalance,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final b = controller.myBalance.value;
        if (b == null) {
          return Center(
            child: Text(
              "No balance data found",
              style:
                  Theme.of(context).textTheme.bodyLarge!.copyWith(color: Colors.grey),
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => controller.fetchMyBalance(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _headerCard(context, b.currentBalance),
                const SizedBox(height: 22),

                Text(
                  "Balance Summary",
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 16),

                _balanceCard(context, "Total Earned", _fmt(b.totalEarned),
                    icon: Icons.arrow_upward_rounded,
                    color: Colors.green),
                const SizedBox(height: 12),

                _balanceCard(context, "Total Withdrawn", _fmt(b.totalWithdrawn),
                    icon: Icons.arrow_downward_rounded,
                    color: Colors.redAccent),
                const SizedBox(height: 12),

                _balanceCard(context, "Total Expenses", _fmt(b.totalExpense),
                    icon: Icons.receipt_long,
                    color: Colors.orange),
                const SizedBox(height: 20),

                Text(
                  "Created: ${b.createdAt != null ? DateFormat('MMM dd, yyyy').format(b.createdAt!) : '-'}",
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ------------------------------------------------------------
  // HEADER CARD (Current Balance Big Card)
  // ------------------------------------------------------------
  Widget _headerCard(BuildContext context, double balance) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.12),
            AppColors.secondary.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary.withValues(alpha: 0.2),
            child: Icon(Icons.account_balance_wallet_outlined,
                color: AppColors.primary, size: 30),
          ),
          const SizedBox(width: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Current Balance",
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                "${balance.toStringAsFixed(2)}৳",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.green, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // REUSABLE BALANCE CARD
  // ------------------------------------------------------------
  Widget _balanceCard(
    BuildContext context,
    String title,
    String value, {
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shadowColor: color.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.12),
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withValues(alpha: 0.18),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
