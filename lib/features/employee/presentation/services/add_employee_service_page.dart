// lib/features/employee/presentation/services/add_employee_service_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/service_controller.dart';
import 'package:hairsaloon/features/admin/model/service_model.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import 'package:hairsaloon/features/employee/model/employee_service_model.dart';

class AddEmployeeServicePage extends StatelessWidget {
  AddEmployeeServicePage({super.key});

  final controller = Get.find<EmployeeServiceController>();
  final adminServices = Get.find<ServiceController>();

  // selected service (nullable)
  final Rx<ServiceModel?> selectedAdminService = Rx<ServiceModel?>(null);

  @override
  Widget build(BuildContext context) {
    // Always "add" mode for employees
    const EmployeeServiceModel? editing = null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          "Add New Service",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        elevation: 2,
        centerTitle: true,
      ),
      body: Obx(() {
        // show loading while admin services load
        if (adminServices.isLoading.value) {
          return _buildLoadingState();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header Card (static add UI)
              _buildHeaderCard(),

              const SizedBox(height: 20),

              // Service Selection Card
              _buildServiceSelectionCard(),

              const SizedBox(height: 16),

              // Selected Service Preview
              Obx(() {
                if (selectedAdminService.value != null) {
                  return Column(
                    children: [
                      _buildServicePreviewCard(),
                      const SizedBox(height: 16),
                    ],
                  );
                } else {
                  return const SizedBox.shrink();
                }
              }),

              // Smaller gap (removed large Spacer to avoid excessive empty space)
              const SizedBox(height: 8),

              // Action Button
              _buildActionButton(),
            ],
          ),
        );
      }),
    );
  }

  // Header card (static, no edit text)
  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.08),
              AppColors.secondary.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.add_circle_outline,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add New Service',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select a base service from available options',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Service selection card with fixed dropdown constraints and improved item layout
  Widget _buildServiceSelectionCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.work_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Text(
                  "Select Service",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Container around the dropdown for visual border + background
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ConstrainedBox(
                // prevent the dropdown from growing beyond a reasonable height
                constraints: const BoxConstraints(maxHeight: 300),
                child: Obx(() {
                  // Use null value so hint shows when nothing selected.
                  return DropdownButtonHideUnderline(
                    child: DropdownButton<ServiceModel>(
                      isExpanded: true,
                      value: selectedAdminService.value,
                      dropdownColor: Colors.white,
                      elevation: 6,
                      // limit menu height to avoid overlay issues
                      menuMaxHeight: 300,
                      icon: Icon(Icons.arrow_drop_down, color: AppColors.primary),
                      hint: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text("Choose a service"),
                      ),
                      items: adminServices.services.map((svc) {
                        // Each item: name left, price right
                        final price = svc.price ?? 0.0;
                        final priceLabel = '${price.toStringAsFixed(2)} ৳'; // <-- space before ৳
                        return DropdownMenuItem<ServiceModel>(
                          value: svc,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                            child: Row(
                              children: [
                                // Service name
                                Expanded(
                                  child: Text(
                                    svc.name ?? 'Unnamed Service',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Price aligned to right
                                Text(
                                  priceLabel,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (ServiceModel? value) {
                        // select service
                        selectedAdminService.value = value;
                      },
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Choose from available services to assign to your profile",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Preview card for selected service (keeps layout consistent)
  Widget _buildServicePreviewCard() {
    final svc = selectedAdminService.value!;
    final price = svc.price ?? 0.0;
    final priceLabel = '${price.toStringAsFixed(2)} ৳'; // space before ৳

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: AppColors.primary.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.work_outline,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    svc.name ?? '',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    svc.description ?? 'No description',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              priceLabel,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  // Action button for saving (adding) a service — only add allowed
  Widget _buildActionButton() {
    return Obx(() {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          onPressed: controller.isLoading.value ? null : _saveService,
          child: controller.isLoading.value
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  "Save Service",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
        ),
      );
    });
  }

  // Loading state (when admin service list fetching)
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            "Loading services...",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // Save action: call controller.addEmployeeService with selected admin service id
  void _saveService() async {
    if (selectedAdminService.value == null) {
      Get.snackbar(
        "Select Service",
        "Please choose a base service",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        colorText: Colors.white,
      );
      return;
    }

    final svcId = selectedAdminService.value!.id;
    if (svcId == null) {
      Get.snackbar(
        "Invalid Service",
        "Selected service is invalid.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    final success = await controller.addEmployeeService(svcId);
    if (success) {
      // close and notify
      Get.back();
      Get.snackbar(
        "Success",
        "Service added successfully!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        "Error",
        "Operation failed. Please try again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }
}
