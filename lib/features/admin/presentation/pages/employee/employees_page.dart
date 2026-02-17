// lib/features/admin/presentation/pages/employee/employees_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/admin_routes.dart';
import 'package:hairsaloon/features/admin/controller/employee_controller.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/admin/model/employee_model.dart';
import 'package:hairsaloon/features/admin/model/organization_model.dart';
import 'utils/employee_card.dart';

class EmployeesPage extends StatelessWidget {
  EmployeesPage({super.key});

  final employeeController = Get.find<EmployeeController>();
  final organizationController = Get.find<OrganizationController>();

  // Helper method to find the organization name
  String _getOrganizationName(int? orgId) {
    if (orgId == null) return 'No Organization';
    final organization = organizationController.organizations
        .firstWhereOrNull((org) => org.id == orgId);
    return organization?.name ?? 'Unknown Organization';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Employee Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: isMobile ? 20 : 22,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: AppColors.primary,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Tooltip(
              message: 'Refresh Employees',
              child: IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: () async {
                  await organizationController.fetchOrganizations();
                  await employeeController.fetchEmployees();
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.secondary,
        elevation: 8,
        icon: const Icon(Icons.person_add_alt_1, size: 24, color: Colors.white),
        label: const Text(
          'Add Employee',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        onPressed: () async {
          await Get.toNamed(AdminRoutes.addEmployee);
          await employeeController.fetchEmployees();
        },
      ),
      body: SafeArea(
        child: Obx(() {
          if (employeeController.isLoading.value || organizationController.isLoading.value) {
            return _buildLoadingState();
          }

          final allEmployees = employeeController.employees;

          if (allEmployees.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Stats
              _buildHeaderStats(allEmployees.length),

              const SizedBox(height: 8),

              // Team title
              const Padding(
                padding: EdgeInsets.only(left: 20.0, top: 16, bottom: 8),
                child: Text(
                  'Your Team',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),

              // Employees Grid
              Expanded(
                child: _buildEmployeesGrid(allEmployees, isMobile, size),
              ),
            ],
          );
        }),
      ),
    );
  }

  // --- Utility Widgets ---

  Widget _buildHeaderStats(int employeeCount) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.groups, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Employees',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$employeeCount',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Active',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeesGrid(List<EmployeeModel> employees, bool isMobile, Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive grid layout
          int crossAxisCount = isMobile ? 1 : (constraints.maxWidth < 900 ? 2 : 3);

          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: employees.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: isMobile ? 1.05 : 0.95,
            ),
            itemBuilder: (context, index) {
              final emp = employees[index];
              return EmployeeCard(
                name: emp.name ?? emp.username ?? 'Unnamed',
                email: emp.email ?? 'No email',
                phone: emp.phone?.isNotEmpty == true ? emp.phone! : 'No phone',
                percentageShare: emp.percentageShare,
                organizationName: _getOrganizationName(emp.organization),
                onEdit: () => _showEditDialog(emp),
                onDelete: () => _showDeleteDialog(emp),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          Text(
            'Loading Employees...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54.withOpacity(0.7),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_off_outlined,
                color: AppColors.primary,
                size: 80,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Employees Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Start building your team by adding the first employee.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.person_add, size: 20, color: Colors.white),
                label: const Text('Add First Employee', style: TextStyle(color: Colors.white)),
                onPressed: () async {
                  await Get.toNamed(AdminRoutes.addEmployee);
                  await employeeController.fetchEmployees();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Dialogs ---

  void _showDeleteDialog(EmployeeModel emp) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 400,
            minWidth: 300,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Delete Employee',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Are you sure you want to delete "${emp.name ?? emp.username}"?',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This action cannot be undone.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black54,
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        await employeeController.deleteEmployee(emp.id ?? 0);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDialog(EmployeeModel emp) {
    final nameCtrl = TextEditingController(text: emp.name ?? '');
    final phoneCtrl = TextEditingController(text: emp.phone ?? '');
    final shareCtrl = TextEditingController(text: emp.percentageShare ?? '');

    Map<String, String> _splitName(String name) {
      final parts = name.trim().split(" ");
      if (parts.length == 1) return {"first": parts[0], "last": ""};
      return {"first": parts.first, "last": parts.sublist(1).join(" ")};
    }

    final isUpdating = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 450,
            minWidth: 320,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Employee',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Form fields
                _buildEditTextField('Full Name', nameCtrl),
                const SizedBox(height: 16),
                _buildEditTextField('Phone', phoneCtrl, TextInputType.phone),
                const SizedBox(height: 16),
                _buildEditTextField('Percentage Share (%)', shareCtrl, TextInputType.number),
                
                const SizedBox(height: 24),
                
                Obx(() {
                  if (isUpdating.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Get.back(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black54,
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () async {
                          if (nameCtrl.text.trim().isEmpty) {
                            Get.snackbar(
                              'Error', 
                              'Please enter a name',
                              backgroundColor: AppColors.error,
                              colorText: Colors.white
                            );
                            return;
                          }

                          isUpdating.value = true;
                          final nameParts = _splitName(nameCtrl.text.trim());

                          try {
                            await employeeController.updateEmployee(
                              id: emp.id!,
                              firstName: nameParts['first'] ?? '',
                              lastName: nameParts['last'] ?? '',
                              phone: phoneCtrl.text.trim(),
                              percentageShare: shareCtrl.text.trim(),
                            );
                          } catch (e) {
                            debugPrint('Error during employee update from dialog: $e');
                          } finally {
                            isUpdating.value = false;
                            Get.back();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Save Changes'),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditTextField(
    String label,
    TextEditingController controller, [
    TextInputType inputType = TextInputType.text,
  ]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: inputType,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.black12, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.black12, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}