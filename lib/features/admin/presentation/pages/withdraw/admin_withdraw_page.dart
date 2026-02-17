// lib/features/admin/presentation/pages/withdraw/admin_withdraw_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/admin_routes.dart';
import 'package:hairsaloon/features/admin/controller/withdraw_controller.dart';
import 'package:hairsaloon/features/admin/model/withdraw_model.dart';

class AdminWithdrawPage extends StatelessWidget {
  final controller = Get.find<WithdrawController>();

  AdminWithdrawPage({super.key}) {
    controller.fetchAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Organization Withdraws"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Get.toNamed(AdminRoutes.withdrawAdd),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.withdraws.isEmpty) {
          return const Center(child: Text("No withdraws yet"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.withdraws.length,
          itemBuilder: (_, index) {
            WithdrawModel w = controller.withdraws[index];

            return Card(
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
