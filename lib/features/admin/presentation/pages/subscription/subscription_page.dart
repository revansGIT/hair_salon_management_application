// lib/features/admin/presentation/pages/subscription/subscription_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/subscription_controller.dart';
import 'package:hairsaloon/features/admin/model/subscription_model.dart';
import 'package:hairsaloon/features/admin/model/subscription_package_model.dart';

class SubscriptionPage extends StatelessWidget {
  SubscriptionPage({super.key});

  final controller = Get.put(SubscriptionController(Get.find()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Subscription Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: Obx(() {
        // Show loading only if we have no data yet
        if (controller.isLoading.value && controller.packages.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final active = controller.activeSubscription.value;
        final packages = controller.packages;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              // 1️⃣ Active Subscription Details
              _buildActiveSubscriptionCard(active, context),
              
              const SizedBox(height: 24),

              // 2️⃣ Available Packages Header & Add Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Available Packages",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  // 🔥 Owner Feature: Add New Package
                  ElevatedButton.icon(
                    onPressed: controller.isLoading.value 
                        ? null 
                        : () => _showPackageForm(context, null), 
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text("Add New"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  )
                ],
              ),
              const Divider(height: 20),

              // 3️⃣ Packages List
              if (packages.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text("No subscription packages available."),
                  ),
                )
              else
                ...packages.map((p) => _buildPackageTile(p, context)).toList(),
                
              const SizedBox(height: 40), // Bottom padding
            ],
          ),
        );
      }),
    );
  }

  // --- UI Helpers ---

  Widget _buildActiveSubscriptionCard(SubscriptionModel? active, BuildContext context) {
    if (active == null) {
      return Card(
        color: Colors.orange.shade50,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orange),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "No active subscription. Please buy a package below.",
                  style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Current Plan: ${active.packageName}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            _detailRow("Status", active.status ?? 'N/A',
                color: (active.status == 'Active') ? Colors.green : Colors.red),
            _detailRow("Duration", active.duration ?? 'N/A'),
            _detailRow("Start Date", active.startDate ?? '-'),
            _detailRow("End Date", active.endDate ?? '-'),
            _detailRow("Price", "\$${active.price?.toStringAsFixed(2) ?? '0.00'}"),
            
            const SizedBox(height: 16),
            
            // 🔥 Cancel Button with Safety Check
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                // 🛑 SAFETY CHECK: Only enable if ID exists
                onPressed: (active.id != null && !controller.isLoading.value)
                    ? () => _confirmCancel(context, active.id!)
                    : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text("Cancel Subscription"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color color = Colors.black87}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPackageTile(SubscriptionPackageModel p, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.workspace_premium, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${p.durationDays} Days  •  \$${p.price.toStringAsFixed(2)}",
                        style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Max Employees: ${p.maxEmployees ?? 'N/A'} | Admins: ${p.maxAdmin ?? 'N/A'}",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                // Buy Button
                ElevatedButton(
                  onPressed: controller.isLoading.value 
                      ? null 
                      : () => controller.buyOrRenewSubscription(p.id ?? 0),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  child: const Text('Buy'),
                ),
              ],
            ),
            const Divider(height: 20),
            // Owner Actions (Edit/Delete)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showPackageForm(context, p),
                  icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                  label: const Text("Edit", style: TextStyle(color: Colors.blue)),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context, p),
                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                  label: const Text("Delete", style: TextStyle(color: Colors.red)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // --- Dialogs ---

  void _confirmCancel(BuildContext context, int id) {
    Get.defaultDialog(
      title: "Cancel Subscription?",
      middleText: "This will cancel your current active plan immediately. Are you sure?",
      textConfirm: "Yes, Cancel",
      textCancel: "Back",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back(); 
        controller.cancelSubscription(id);
      },
    );
  }
  
  void _confirmDelete(BuildContext context, SubscriptionPackageModel package) {
    Get.defaultDialog(
      title: "Delete Package?",
      middleText: "Are you sure you want to delete '${package.name}'? This cannot be undone.",
      textConfirm: "Delete",
      textCancel: "Cancel",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back(); 
        if (package.id != null) {
          controller.deletePackage(package.id!);
        }
      },
    );
  }

  // Simple Form Dialog for Creating/Editing Package
  void _showPackageForm(BuildContext context, SubscriptionPackageModel? package) {
    final isUpdate = package != null;
    final nameCtrl = TextEditingController(text: package?.name ?? '');
    final priceCtrl = TextEditingController(text: package?.price.toString() ?? '');
    final daysCtrl = TextEditingController(text: package?.durationDays?.toString() ?? '');
    final empCtrl = TextEditingController(text: package?.maxEmployees?.toString() ?? '');
    final adminCtrl = TextEditingController(text: package?.maxAdmin?.toString() ?? '');

    Get.defaultDialog(
      title: isUpdate ? "Edit Package" : "New Package",
      content: Column(
        children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Package Name")),
          TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price")),
          TextField(controller: daysCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Duration (Days)")),
          TextField(controller: empCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Max Employees")),
          TextField(controller: adminCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Max Admins")),
        ],
      ),
      textConfirm: "Save",
      textCancel: "Cancel",
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primary,
      onConfirm: () {
        final newPackage = SubscriptionPackageModel(
          id: package?.id,
          name: nameCtrl.text,
          price: double.tryParse(priceCtrl.text) ?? 0.0,
          durationDays: int.tryParse(daysCtrl.text),
          maxEmployees: int.tryParse(empCtrl.text),
          maxAdmin: int.tryParse(adminCtrl.text),
          description: package?.description, // Keep existing or add field
        );
        
        controller.savePackage(newPackage, isUpdate: isUpdate);
        Get.back();
      },
    );
  }
}