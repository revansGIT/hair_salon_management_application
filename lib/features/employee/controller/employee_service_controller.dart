// lib/features/employee/controller/employee_service_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/employee/model/employee_service_model.dart';

class EmployeeServiceController extends GetxController {
  final AdminApiService api = Get.find<AdminApiService>();

  RxBool isLoading = false.obs;
  RxList<EmployeeServiceModel> myServices = <EmployeeServiceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchEmployeeServices();
  }

  Future<void> fetchEmployeeServices() async {
    isLoading.value = true;
    try {
      final res = await api.get("/service/employee-services/");
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        myServices.value = list
            .map((e) => EmployeeServiceModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _handleError(res.statusCode);
      }
    } catch (e) {
      _handleNetworkError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addEmployeeService(int adminServiceId) async {
    isLoading.value = true;
    try {
        final res = await api.post("/service/employee-services/", {
            // Send ONLY the required 'service' ID
            "service": adminServiceId,
        });

        if (res.statusCode == 201) {
            Get.snackbar("Success", "Service added!");
            await fetchEmployeeServices();
            return true;
        } else {
            // Improved error reporting
            String detail = jsonDecode(res.body)['detail'] ?? "Unknown error.";
            Get.snackbar("Error (400)", "Failed to add service: $detail");
            return false;
        }
    } catch (e) {
        Get.snackbar("Error", "Network error: $e");
        return false;
    } finally {
        isLoading.value = false;
    }
  }

  Future<bool> deleteEmployeeService(int? id) async {
    // 1. Safety Check: Ensure ID is valid before calling API
    if (id == null || id <= 0) {
      Get.snackbar('Error', 'Invalid Service ID. Cannot delete.', 
        backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint("❌ Delete failed: ID is null or 0");
      return false;
    }

    isLoading.value = true;
    
    // 2. Debug: Print the URL we are about to hit
    final url = "/service/employee-services/$id/";
    debugPrint("🚀 Attempting DELETE: $url");

    try {
      final res = await api.delete(url);

      debugPrint("📡 Response Status: ${res.statusCode}");

      // 3. Handle Success (204 = No Content, 200 = OK)
      if (res.statusCode == 204 || res.statusCode == 200) {
        
        // Optimistically remove from list immediately for better UX
        myServices.removeWhere((service) => service.id == id);
        
        Get.snackbar('Success', 'Service deleted successfully!',
            backgroundColor: Colors.green.shade400, colorText: Colors.white);
            
        return true;
      } else {
        // 4. Handle Server Errors
        String detail = "Unknown error";
        try {
            final body = jsonDecode(res.body);
            detail = body['detail'] ?? body.toString();
        } catch (_) {}

        Get.snackbar('Delete Failed', 'Server Error (${res.statusCode}): $detail',
            backgroundColor: Colors.red.shade400, colorText: Colors.white);
            
        debugPrint("❌ Server Error Body: ${res.body}");
        return false;
      }
    } catch (e) {
      _handleNetworkError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Helpers to reduce code duplication
  void _handleError(int statusCode) {
    String msg = "Failed to load data ($statusCode)";
    if (statusCode == 403) msg = "Access Denied";
    if (statusCode == 401) msg = "Session expired";
    Get.snackbar('Error', msg, backgroundColor: Colors.red.shade400, colorText: Colors.white);
  }

  void _handleNetworkError(Object e) {
    Get.snackbar('Network Error', '$e', backgroundColor: Colors.red.shade400, colorText: Colors.white);
    debugPrint("❌ Network Exception: $e");
  }
}
