// lib/features/employee/presentation/withdraw/employee_withdraw_history_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/employee/employee_routes.dart';  // Add this import
import 'package:hairsaloon/features/admin/controller/withdraw_controller.dart';
import 'package:hairsaloon/features/admin/model/withdraw_model.dart';

class EmployeeWithdrawHistoryPage extends StatelessWidget {
  final controller = Get.find<WithdrawController>();

  EmployeeWithdrawHistoryPage({super.key}) {
    controller.fetchEmployeeHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Withdraw History"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      // Add FloatingActionButton here
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Get.toNamed(EmployeeRoutes.withdrawAdd),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.employeeHistory.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text("No withdrawals yet"),
                SizedBox(height: 8),
                Text(
                  "Tap the + button to request a withdraw",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: controller.employeeHistory.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (_, index) {
            WithdrawModel w = controller.employeeHistory[index];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text("${w.amount} BDT"),
                subtitle: Text("${w.withdrawType} • ${w.note ?? ''}"),
                trailing: Text(
                  "${w.createdAt.toLocal()}".split(' ')[0],
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}