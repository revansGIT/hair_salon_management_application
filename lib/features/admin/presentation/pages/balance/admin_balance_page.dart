// lib/features/admin/presentation/pages/balance/admin_balance_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/organization_balance_controller.dart';
import 'package:intl/intl.dart';

class AdminBalancePage extends StatelessWidget {
  AdminBalancePage({super.key});

  final controller = Get.find<OrganizationBalanceController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text("Organization Balance"),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.orgBalance.value == null) {
          return const Center(
            child: Text("No balance record found"),
          );
        }

        final b = controller.orgBalance.value!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _statCard("Total Income", "${b.totalIncome.toStringAsFixed(2)} BDT"),
              const SizedBox(height: 16),
              _statCard("Total Expenses", "${b.totalExpense.toStringAsFixed(2)} BDT"),
              const SizedBox(height: 16),
              _statCard("Total Withdrawn", "${b.totalWithdrawn.toStringAsFixed(2)} BDT"),
              const SizedBox(height: 16),
              _statCard("Current Balance", "${b.currentBalance.toStringAsFixed(2)} BDT",
                  color: Colors.green),
              const SizedBox(height: 30),

              Text(
                "Created At: ${b.createdAt != null ? DateFormat('MMM dd, yyyy').format(b.createdAt!) : '-'}",
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _statCard(String title, String value, {Color color = AppColors.primary}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
