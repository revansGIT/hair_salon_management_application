// lib/features/admin/presentation/pages/withdraw/admin_withdraw_add_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import '../../../controller/withdraw_controller.dart';
import '../../../controller/organization_controller.dart';

class AdminWithdrawAddPage extends StatelessWidget {
  final withdrawCtrl = Get.find<WithdrawController>();
  final orgCtrl = Get.find<OrganizationController>();

  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();

  AdminWithdrawAddPage({super.key});

  final types = ["cash", "bkash", "bank"];
  String selectedType = "cash";

  @override
  Widget build(BuildContext context) {
    final orgId = orgCtrl.selectedOrganizationId;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Withdraw"),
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
              items: types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              decoration: const InputDecoration(labelText: "Withdraw Type"),
              onChanged: (v) => selectedType = v.toString(),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: "Note"),
            ),

            const SizedBox(height: 20),

            Obx(() {
              if (withdrawCtrl.isLoading.value) {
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

                  final data = {
                    "amount": amountCtrl.text,
                    "withdraw_type": selectedType,
                    "note": noteCtrl.text,
                    "organization": orgId,
                    "employee": null
                  };

                  final ok = await withdrawCtrl.createWithdraw(data);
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
