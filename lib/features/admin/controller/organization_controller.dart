// lib/features/admin/controller/organization_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/admin_routes.dart'; // Import for route constants
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import '../model/organization_model.dart';

class OrganizationController extends GetxController {
  final AdminApiService api;
  OrganizationController(this.api);

  var isLoading = false.obs;
  var organizations = <OrganizationModel>[].obs;
  // Reverting to the preferred name: selectedOrganization
  var selectedOrganization = Rxn<OrganizationModel>();

  // Getter for easy access to the selected organization ID
  int? get selectedOrganizationId => selectedOrganization.value?.id;

  // Setter to explicitly set the selected organization
  void setSelectedOrganization(OrganizationModel org) {
    selectedOrganization.value = org;
    debugPrint("DEBUG: Selected Organization set to: ${org.name} (${org.id})");
  }

  @override
  void onInit() {
    super.onInit();
    fetchOrganizations();
  }

  // 🔹 GET - All Organizations
  Future<void> fetchOrganizations() async {
    isLoading.value = true;
    try {
      final res = await api.get('/organizations/api/organizations/');
      debugPrint('🔹 [OrganizationController] fetchOrganizations() status: ${res.statusCode}');
      debugPrint('📦 Response body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        organizations.value = data.map((e) => OrganizationModel.fromJson(e)).toList();

        // CRITICAL: If no organization is selected, set the first one as default
        if (selectedOrganization.value == null && organizations.isNotEmpty) {
          setSelectedOrganization(organizations.first);
        }
      } else {
        Get.snackbar('Error', 'Failed to load organizations', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e, stack) {
      debugPrint('❌ fetchOrganizations() error: $e\n$stack');
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 GET - Single Organization
  Future<void> fetchOrganizationById(int id) async {
    try {
      final res = await api.get('/organizations/api/organizations/$id/');
      debugPrint('🔹 [OrganizationController] fetchOrganizationById($id) status: ${res.statusCode}');
      debugPrint('📦 Response body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // Using setSelectedOrganization to ensure it's tracked
        setSelectedOrganization(OrganizationModel.fromJson(data));
      } else {
        Get.snackbar('Error', 'Failed to fetch organization', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e, stack) {
      debugPrint('❌ fetchOrganizationById() error: $e\n$stack');
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  // 🔹 Check Subscription before Add
  Future<void> checkSubscriptionBeforeAdd() async {
    final isActive = await api.checkSubscription(); 
    if (!isActive) {
      Get.defaultDialog(
        title: "Subscription Expired",
        middleText: "Please renew your subscription to create a new organization.",
        textConfirm: "Go to Subscription",
        confirmTextColor: Colors.white,
        buttonColor: AppColors.primary,
        onConfirm: () {
          Get.back();
          // Using AdminRoutes constant
          Get.toNamed(AdminRoutes.subscription);
        },
      );
    } else {
      selectedOrganization.value = null; // ensure clean form
      // Using AdminRoutes constant
      Get.toNamed(AdminRoutes.addOrganization);
    }
  }

  // 🔹 POST - Add Organization
  Future<void> addOrganization({
    required String name,
    required String address,
    required String phone,
  }) async {
    isLoading.value = true;
    try {
      final body = {"name": name, "address": address, "phone": phone};
      final res = await api.post('/organizations/api/organizations/', body);

      debugPrint('🟢 [OrganizationController] Add organization → ${res.statusCode}');
      debugPrint('📦 Response: ${res.body}');

      if (res.statusCode == 201) {
        final org = OrganizationModel.fromJson(jsonDecode(res.body));
        organizations.add(org); // Keep local add

        // 🔑 FIX: Navigate back first to clear the navigation stack
        Get.back(); 
        
        // Then, await the refresh which updates the previous screen's data
        await fetchOrganizations(); 

        Get.snackbar('Success', 'Organization added successfully', snackPosition: SnackPosition.BOTTOM);
      } else if (res.statusCode == 403) {
        final data = jsonDecode(res.body);
        Get.defaultDialog(
          title: "Subscription Expired",
          middleText: data["detail"] ?? "Your subscription is not active.",
          textConfirm: "Go to Subscription",
          confirmTextColor: Colors.white,
          buttonColor: AppColors.primary,
          onConfirm: () {
            Get.back();
            // Using AdminRoutes constant
            Get.toNamed(AdminRoutes.subscription);
          },
        );
      } else {
        Get.snackbar('Error', 'Failed to add organization: ${res.body}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e, stack) {
      debugPrint('❌ addOrganization() error: $e\n$stack');
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 PATCH - Update Organization
  Future<void> updateOrganization(OrganizationModel org) async {
    isLoading.value = true;
    try {
      final body = org.toJson();
      final res = await api.patch('/organizations/api/organizations/${org.id}/', body);
      debugPrint('🟣 updateOrganization(${org.id}) → ${res.statusCode}');
      debugPrint('📦 Body: ${res.body}');

      if (res.statusCode == 200) {
        final updatedOrg = OrganizationModel.fromJson(jsonDecode(res.body));
        final index = organizations.indexWhere((o) => o.id == org.id);
        if (index != -1) organizations[index] = updatedOrg;
        Get.snackbar('Success', 'Organization updated successfully', snackPosition: SnackPosition.BOTTOM);
        Get.back();
      } else {
        Get.snackbar('Error', 'Failed to update organization: ${res.body}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e, stack) {
      debugPrint('❌ updateOrganization() error: $e\n$stack');
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 DELETE - Organization
  Future<void> deleteOrganization(int id) async {
    try {
      final res = await api.delete('/organizations/api/organizations/$id/');
      debugPrint('🔻 deleteOrganization($id) → ${res.statusCode}');
      if (res.statusCode == 204) {
        organizations.removeWhere((o) => o.id == id);
        Get.snackbar('Deleted', 'Organization removed successfully', snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Error', 'Failed to delete organization: ${res.body}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e, stack) {
      debugPrint('❌ deleteOrganization() error: $e\n$stack');
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  void onClose() {
    selectedOrganization.value = null;
    super.onClose();
  }
}