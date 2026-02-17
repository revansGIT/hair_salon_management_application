// lib/features/employee/presentation/services/employee_services_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import 'package:hairsaloon/features/employee/employee_routes.dart';

class EmployeeServicesPage extends StatelessWidget {
  EmployeeServicesPage({super.key});

  final controller = Get.find<EmployeeServiceController>();

  // Format price with currency
  String _formatPrice(String? price) {
    final parsed = double.tryParse(price ?? "0") ?? 0;
    return '৳${parsed.toStringAsFixed(2)}';
  }

  // Service card (fully theme aligned)
  Widget _buildServiceCard(dynamic service) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 3,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.08),
              AppColors.secondary.withValues(alpha: 0.08),
            ],
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
            child: const Icon(
              Icons.design_services,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          title: Text(
            service.serviceName ?? 'Unnamed Service',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Text(
                service.serviceDescription ?? 'No description available',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.hint,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              if (service.organizationName != null)
                Row(
                  children: [
                    const Icon(Icons.business, size: 12, color: AppColors.hint),
                    const SizedBox(width: 4),
                    Text(
                      service.organizationName!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.hint,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatPrice(service.servicePrice),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.primary.withValues(alpha: 0.12),
                ),
                child: const Text(
                  "Active",
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          onTap: () => _showDeleteDialog(service),
          onLongPress: () => _showDeleteDialog(service),
        ),
      ),
    );
  }

  // Delete confirmation popup
  void _showDeleteDialog(dynamic service) {
    if (service.id == null) {
      Get.snackbar("Error", "Invalid service ID",
          backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning, color: AppColors.secondary),
            const SizedBox(width: 10),
            const Text("Delete Service"),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${service.serviceName}"?',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: AppColors.hint)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Get.back();
              await controller.deleteEmployeeService(service.id);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // Empty list UI
  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: const [
          Icon(Icons.design_services, size: 64, color: AppColors.hint),
          SizedBox(height: 16),
          Text(
            "No Services Assigned",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.hint,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "You haven't been assigned any services yet.\nContact your administrator to get started.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.hint,
            ),
          ),
        ],
      ),
    );
  }

  // Loading spinner
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            "Loading services...",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          "My Services",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchEmployeeServices,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onPressed: () async {
          await Get.toNamed(EmployeeRoutes.addService);
          controller.fetchEmployeeServices();
        },
      ),
      body: Obx(() {
        if (controller.isLoading.value) return _buildLoadingState();
        if (controller.myServices.isEmpty) return _buildEmptyState();

        return Column(
          children: [
            // Stats Header
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: .12),
                    AppColors.secondary.withValues(alpha: .12),
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(Icons.work, "Total Services",
                      controller.myServices.length.toString()),
                  _buildStatItem(
                      Icons.currency_exchange, "Average Price", _calculateAveragePrice()),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => controller.fetchEmployeeServices(),
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: controller.myServices.length,
                  itemBuilder: (_, index) =>
                      _buildServiceCard(controller.myServices[index]),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Stats item widget
  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.hint,
          ),
        ),
      ],
    );
  }

  // Calculate average service price
  String _calculateAveragePrice() {
    if (controller.myServices.isEmpty) return "৳0.00";

    double total = 0;
    for (var service in controller.myServices) {
      total += double.tryParse(service.servicePrice ?? "0") ?? 0;
    }

    return "৳${(total / controller.myServices.length).toStringAsFixed(2)}";
  }
}
