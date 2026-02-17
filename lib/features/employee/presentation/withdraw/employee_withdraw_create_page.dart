// lib/features/employee/presentation/withdraw/employee_withdraw_create_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/withdraw_controller.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';

class EmployeeWithdrawCreatePage extends StatelessWidget {
  final controller = Get.find<WithdrawController>();
  final auth = Get.find<AuthStorage>();

  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();

  final withdrawTypes = ["cash", "bkash", "bank"];
  String selectedType = "cash";

  EmployeeWithdrawCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Use employeeId instead of userId
    final employeeId = auth.employeeId;  // Changed from userId to employeeId

    // Check if employeeId is available
    if (employeeId == null) {
      // Show error if employeeId is not set
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.snackbar("Error", "Employee ID not found. Please login again.",
          backgroundColor: Colors.red,
          colorText: Colors.white);
        Get.back(); // Go back to history page
      });
      
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Request Withdraw"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField(
              value: selectedType,
              items: withdrawTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              decoration: const InputDecoration(labelText: "Withdraw Type"),
              onChanged: (v) => selectedType = v.toString(),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: "Note (optional)"),
            ),

            const SizedBox(height: 20),

            Obx(() {
              if (controller.isLoading.value) {
                return const CircularProgressIndicator();
              }

              return ElevatedButton(
                onPressed: () async {
                  if (amountCtrl.text.isEmpty) {
                    Get.snackbar("Error", "Amount is required",
                      backgroundColor: Colors.red,
                      colorText: Colors.white);
                    return;
                  }

                  // Convert amount to double/int for backend
                  final amount = double.tryParse(amountCtrl.text);
                  if (amount == null) {
                    Get.snackbar("Error", "Invalid amount",
                      backgroundColor: Colors.red,
                      colorText: Colors.white);
                    return;
                  }

                  final data = {
                    "amount": amount.toString(),
                    "withdraw_type": selectedType,
                    "note": noteCtrl.text.isNotEmpty ? noteCtrl.text : "",
                    "employee": employeeId,  // Use employeeId
                    "organization": null,
                  };

                  print("📤 Withdraw data: $data");
                  final ok = await controller.createWithdraw(data);
                  if (!ok) {
                    // Error already shown in controller
                    return;
                  }
                },
                child: const Text("Submit"),
              );
            }),
          ],
        ),
      ),
    );
  }
}