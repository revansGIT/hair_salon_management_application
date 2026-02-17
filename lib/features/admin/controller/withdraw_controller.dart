// lib/features/admin/controller/withdraw_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/model/withdraw_model.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/admin/controller/organization_balance_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_balance_controller.dart';

class WithdrawController extends GetxController {
  final AdminApiService api;
  WithdrawController(this.api);

  var isLoading = false.obs;
  var withdraws = <WithdrawModel>[].obs;
  var employeeHistory = <WithdrawModel>[].obs;

  /// ADMIN: Fetch all withdrawals
  Future<void> fetchAll() async {
    try {
      isLoading.value = true;

      final res = await api.get('/withdraw/withdraws/');
      print("🔍 fetchAll() -> status: ${res.statusCode}");

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        withdraws.value = data.map((e) => WithdrawModel.fromJson(e)).toList();
        print("✅ fetchAll() success, loaded ${withdraws.length} items");
      } else {
        print("❌ fetchAll() failed");
        Get.snackbar("Error", "Failed to load withdrawals");
      }
    } catch (e) {
      print("❌ fetchAll() exception: $e");
      Get.snackbar("Error", "Something went wrong while loading data");
    } finally {
      isLoading.value = false;
    }
  }

  /// EMPLOYEE: Fetch personal withdraw history
  Future<void> fetchEmployeeHistory() async {
    try {
      isLoading.value = true;

      final res = await api.get('/withdraw/withdraws/employee_history/');
      print("🔍 fetchEmployeeHistory() -> status: ${res.statusCode}");
      print("📦 Body: ${res.body}");

      final decoded = jsonDecode(res.body);

      if (decoded is List) {
        // Correct response
        employeeHistory.value =
            decoded.map((e) => WithdrawModel.fromJson(e)).toList();

        print("✅ Employee history loaded: ${employeeHistory.length}");

      } else if (decoded is Map) {
        // Backend returned an object instead of list
        print("⚠ employee_history returned Map instead of List");
        print("⚠ Using empty list as fallback");

        employeeHistory.value = [];

        // Show error from server if exists
        if (decoded["message"] != null) {
          Get.snackbar("Notice", decoded["message"]);
        }
      } else {
        print("❌ Unexpected response type: ${decoded.runtimeType}");
        Get.snackbar("Error", "Unexpected server response.");
      }

    } catch (e) {
      print("❌ fetchEmployeeHistory() exception: $e");
      Get.snackbar("Error", "Unable to load history");
    } finally {
      isLoading.value = false;
    }
  }

  /// CREATE WITHDRAW (EMPLOYEE OR ORGANIZATION)
  Future<bool> createWithdraw(Map<String, dynamic> body) async {
    try {
      isLoading.value = true;

      print("📤 Creating withdraw... body: $body");

      final res = await api.post('/withdraw/withdraws/', body);
      print("🔍 createWithdraw() -> status: ${res.statusCode}");

      if (res.statusCode == 201) {
        print("✅ Withdraw created successfully");

        // Get the message from backend if available
        String successMessage = "Withdraw request created successfully";
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map && decoded["message"] != null) {
            successMessage = decoded["message"];
          }
        } catch (e) {
          print("Could not parse success message: $e");
        }

        // Show success message
        Get.snackbar("Success", successMessage,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2)
        );

        // Wait a bit for snackbar to show, then navigate back
        await Future.delayed(const Duration(milliseconds: 800));
        
        // Force navigation back to history page
        Get.back();
        
        // IMPORTANT: Use this alternative if Get.back() doesn't work
        // Get.offNamedUntil(EmployeeRoutes.withdraw, (route) => false);

        // Refresh data in background
        if (body["employee"] != null) {
          // Employee withdraw
          await fetchEmployeeHistory();
          try {
            final empBalance = Get.find<EmployeeBalanceController>();
            await empBalance.fetchMyBalance();
          } catch (e) {
            print("Could not refresh employee balance: $e");
          }
        } else if (body["organization"] != null) {
          // Organization withdraw
          await fetchAll();
          try {
            final orgBalance = Get.find<OrganizationBalanceController>();
            await orgBalance.fetchOrganizationBalances();
          } catch (e) {
            print("Could not refresh organization balance: $e");
          }
        }

        return true;
      } else {
        print("❌ Withdraw create failed: ${res.body}");
        String errorMsg = "Unable to create withdraw request";
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map && decoded["message"] != null) {
            errorMsg = decoded["message"];
          } else if (decoded is Map && decoded["error"] != null) {
            errorMsg = decoded["error"];
          }
        } catch (e) {
          // ignore parsing error
        }
        Get.snackbar("Failed", errorMsg,
          backgroundColor: Colors.red,
          colorText: Colors.white);
        return false;
      }

    } catch (e) {
      print("❌ createWithdraw() exception: $e");
      Get.snackbar("Error", "Something went wrong: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white);
      return false;

    } finally {
      isLoading.value = false;
    }
  }
}
