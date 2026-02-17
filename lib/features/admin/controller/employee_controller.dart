// lib/features/admin/controller/employee_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/admin/controller/subscription_controller.dart';
import 'package:hairsaloon/features/admin/model/organization_model.dart';
import '../model/employee_model.dart';
import '../services/admin_api_service.dart';

class EmployeeController extends GetxController {
  final AdminApiService api;
  final OrganizationController organizationController;
  final SubscriptionController subscriptionController;

  EmployeeController(
    this.api,
    this.organizationController,
    this.subscriptionController,
  );

  var isLoading = false.obs;
  var employees = <EmployeeModel>[].obs;
  var isEmployeeListEmpty = false.obs;

  @override
  void onInit() {
    fetchEmployees();
    super.onInit();
  }

  /// FETCH EMPLOYEES
  Future<void> fetchEmployees() async {
    isLoading.value = true;
    isEmployeeListEmpty.value = false;

    try {
      final res = await api.get("/employee/employees/");
      // debugPrint("📥 fetchEmployees -> ${res.statusCode}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        
        employees.value = data.map((e) => EmployeeModel.fromJson(e)).toList();

        if (employees.isEmpty) isEmployeeListEmpty.value = true;
      } else {
        isEmployeeListEmpty.value = true;
        Get.snackbar("Error", "Failed to load employees");
      }
    } catch (e) {
      isEmployeeListEmpty.value = true;
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// 🟢 CREATE EMPLOYEE
  Future<void> addEmployee({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String percentageShare,
  }) async {
    // Get the currently selected organization ID
    final int? targetOrganizationId = organizationController.selectedOrganization.value?.id;

    if (targetOrganizationId == null) {
      Get.snackbar(
        'Error',
        'No organization selected. Please select an organization first.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Get organization name for better messaging
    final targetOrg = organizationController.organizations
        .firstWhere((org) => org.id == targetOrganizationId, 
            orElse: () => OrganizationModel(id: 0, name: 'Selected Organization'));

    // 1. 🛑 SUBSCRIPTION LIMIT CHECK
    final activeSub = subscriptionController.activeSubscription.value;
    int? maxAllowed;

    if (activeSub != null && activeSub.packageId != null) {
      final package = subscriptionController.packages.firstWhereOrNull(
        (p) => p.id == activeSub.packageId,
      );
      maxAllowed = package?.maxEmployees;
    }

    // Count employees for the current organization
    final currentCount = employees.where((emp) => emp.organization == targetOrganizationId).length;

    // Check subscription limit
    if (maxAllowed != null && maxAllowed > 0 && currentCount >= maxAllowed) {
      Get.snackbar(
        'Subscription Limit Reached',
        'Your plan allows a maximum of $maxAllowed employees in "${targetOrg.name}".\nPlease upgrade your plan.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    isLoading.value = true;
    try {
      // STEP 1: Create employee user account
      final Map<String, dynamic> signupBody = {
        "email": email.trim(),
        "username": username.trim(),
        "first_name": firstName.trim(),
        "last_name": lastName.trim(),
        "password": password.trim(),
        "role": "employee",
        "phone": phone.trim(),
        "address": "",
        "percentage_share": percentageShare.trim(),
      };

      debugPrint("📤 Creating employee...");
      final res = await api.post('/User/signup/employee/', signupBody);
      
      debugPrint("➕ signupEmployee -> ${res.statusCode}");

      if (res.statusCode == 201) {
        // STEP 2: Find the new employee and update organization
        final bool updateSuccess = await _updateEmployeeOrganizationByEmail(
          email: email.trim(),
          organizationId: targetOrganizationId,
          orgName: targetOrg.name ?? 'Selected Organization',
        );

        if (updateSuccess) {
          // STEP 3: Refresh the list one last time to ensure UI is in sync
          await fetchEmployees();
          
          Get.back(); // Go back to employee list
          Get.snackbar('Success', 'Employee added to "${targetOrg.name}" successfully',
              snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white);
        } else {
          Get.snackbar('Warning', 'Employee created but organization assignment failed. Check backend logs.');
        }
      } else {
        final err = jsonDecode(res.body);
        Get.snackbar('Error', err.toString());
      }
    } catch (e) {
      debugPrint("❌ Error creating employee: $e");
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔧 HELPER: Update Employee Organization by Email
  Future<bool> _updateEmployeeOrganizationByEmail({
    required String email,
    required int organizationId,
    required String orgName, 
  }) async {
    const int maxRetries = 3;
    const Duration retryDelay = Duration(seconds: 1);
    
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        debugPrint("🔄 Attempt $attempt: Finding employee: $email");
        
        // Refresh employees list to find the newly created one
        await fetchEmployees();
        
        final newEmployee = employees.firstWhere(
          (emp) => emp.email?.toLowerCase() == email.toLowerCase(),
          orElse: () => EmployeeModel(),
        );
        
        if (newEmployee.id == null) {
          if (attempt < maxRetries) {
            await Future.delayed(retryDelay);
            continue;
          } else {
            debugPrint("❌ Failed to find employee after $maxRetries attempts");
            return false;
          }
        }

        debugPrint("🎯 Found employee ID: ${newEmployee.id}. Patching Organization to: $organizationId");

        // 🔥 FIX: Send both 'organization' and 'organization_id' to cover different backend expectations
        final updateBody = {
          "organization": organizationId,
          "organization_id": organizationId, 
        };

        final updateRes = await api.patch("/employee/employees/${newEmployee.id}/", updateBody);
        
        debugPrint("🔄 Organization update status: ${updateRes.statusCode}");
        debugPrint("📄 Organization update BODY: ${updateRes.body}"); 

        if (updateRes.statusCode == 200) {
          final responseData = jsonDecode(updateRes.body);
          
          // Verify if the backend actually accepted the change
          final returnedOrg = responseData['organization'];
          if (returnedOrg != null && returnedOrg != organizationId) {
             debugPrint("⚠️ WARNING: Backend returned Org $returnedOrg, but we sent $organizationId. Update might be ignored.");
          }

          // 🕒 Add delay to allow DB propagation
          await Future.delayed(const Duration(milliseconds: 1000));
          return true;
        } else {
          return false;
        }
      } catch (e) {
        debugPrint("❌ Error on attempt $attempt: $e");
        if (attempt < maxRetries) await Future.delayed(retryDelay);
      }
    }
    
    return false;
  }

  /// UPDATE EMPLOYEE (General Update)
  Future<void> updateEmployee({
    required int id,
    required String firstName,
    required String lastName,
    required String phone,
    required String percentageShare,
  }) async {
    isLoading.value = true;

    try {
      final body = {
        "name": "$firstName $lastName",
        "phone": phone,
        "percentage_share": percentageShare,
      };

      final res = await api.patch("/employee/employees/$id/", body);

      if (res.statusCode == 200) {
        await fetchEmployees(); // Refresh list to get clean data
        Get.snackbar("Updated", "Employee updated successfully", 
          backgroundColor: Colors.green, colorText: Colors.white);
        // NOTE: Removed Get.back() - the UI now handles dialog closure.
      } else {
        Get.snackbar("Error", "Failed to update employee: ${res.body}",
          backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Exception updating employee: $e",
        backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  /// DELETE EMPLOYEE
  Future<void> deleteEmployee(int id) async {
    try {
      final res = await api.delete("/employee/employees/$id/");

      if (res.statusCode == 204) {
        // Optimistic UI update
        employees.removeWhere((e) => e.id == id);
        if (employees.isEmpty) isEmployeeListEmpty.value = true;
        Get.snackbar("Deleted", "Employee removed", 
          backgroundColor: Colors.green, colorText: Colors.white);
        // NOTE: Removed Get.back() - the UI now handles dialog closure.
      } else {
        Get.snackbar("Error", res.body, 
          backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", e.toString(), 
        backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}