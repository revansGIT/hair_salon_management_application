// lib/features/admin/controller/subscription_controller.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/subscription_model.dart';
import '../model/subscription_package_model.dart';
import '../services/admin_api_service.dart';

class SubscriptionController extends GetxController {
  final AdminApiService api;
  SubscriptionController(this.api);

  var isLoading = false.obs;
  var packages = <SubscriptionPackageModel>[].obs;
  var activeSubscription = Rxn<SubscriptionModel>();

  @override
  void onInit() {
    super.onInit();
    fetchPackages();
    fetchActiveSubscription();
  }

  // ==================================================
  // 📦 PACKAGE MANAGEMENT (Owner/Admin Features)
  // ==================================================

  /// 🟢 READ: Fetch available subscription packages
  Future<void> fetchPackages() async {
    isLoading.value = true;
    try {
      final res = await api.get('/subscription/api/packages/');
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          packages.value =
              data.map((e) => SubscriptionPackageModel.fromJson(e)).toList();
        }
      } else {
        print('Error fetching packages: ${res.statusCode}');
      }
    } catch (e) {
      print('Error fetching packages: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// 🟡 CREATE/UPDATE: Save a package
  Future<bool> savePackage(SubscriptionPackageModel package, {bool isUpdate = false}) async {
    isLoading.value = true;
    try {
      final path = isUpdate 
          ? '/subscription/api/packages/${package.id}/' 
          : '/subscription/api/packages/';
      
      // Use PUT for update, POST for create
      final res = isUpdate
          ? await api.put(path, package.toJson()) 
          : await api.post(path, package.toJson());

      if (res.statusCode == 201 || res.statusCode == 200) {
        Get.snackbar('Success', 'Package ${isUpdate ? 'updated' : 'created'} successfully!');
        await fetchPackages(); // Refresh list
        return true;
      } else {
        final body = jsonDecode(res.body);
        Get.snackbar('Error', 'Failed: ${body['detail'] ?? res.body}');
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔴 DELETE: Remove a package
  Future<void> deletePackage(int id) async {
    isLoading.value = true;
    try {
      final res = await api.delete('/subscription/api/packages/$id/');
      if (res.statusCode == 204) {
        Get.snackbar('Deleted', 'Package removed successfully');
        packages.removeWhere((p) => p.id == id);
      } else {
        Get.snackbar('Error', 'Delete failed: ${res.statusCode}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ==================================================
  // 💳 CLIENT SUBSCRIPTION ACTIONS
  // ==================================================

  /// 🟢 READ: Fetch current active subscription
  Future<void> fetchActiveSubscription() async {
    try {
      final res = await api.get('/subscription/api/subscriptions/');
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // Log data to verify structure
        print('DEBUG subscription data: $data'); 

        if (data is List && data.isNotEmpty) {
          // Assuming the last item in the list is the most recent subscription
          activeSubscription.value = SubscriptionModel.fromJson(data.last);
        } else {
          activeSubscription.value = null;
        }
      }
    } catch (e) {
      print('Error fetching active subscription: $e');
    }
  }

  /// 🔵 CREATE: Buy or renew subscription
  Future<void> buyOrRenewSubscription(int packageId) async {
    isLoading.value = true;
    try {
      final res = await api.post('/subscription/api/subscriptions/', {
        'package': packageId,
      });

      if (res.statusCode == 201 || res.statusCode == 200) {
        Get.snackbar('Success', 'Subscription activated successfully', 
          backgroundColor: Colors.green, colorText: Colors.white);
        await fetchActiveSubscription();
      } else {
        final body = jsonDecode(res.body);
        Get.snackbar('Error', body['detail']?.toString() ?? 'Action failed');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔴 DELETE: Cancel active subscription
  Future<void> cancelSubscription(int id) async {
    isLoading.value = true;
    try {
      final res = await api.delete('/subscription/api/subscriptions/$id/');
      if (res.statusCode == 204) {
        Get.snackbar('Cancelled', 'Subscription has been cancelled',
          backgroundColor: Colors.green, colorText: Colors.white);
        activeSubscription.value = null;
      } else {
        Get.snackbar('Error', 'Cancellation failed: ${res.statusCode}');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}