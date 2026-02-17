// lib/features/admin/controller/service_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import '../model/service_model.dart';

class ServiceController extends GetxController {
  final AdminApiService api;
  final OrganizationController organizationController;
  
  ServiceController(this.api, this.organizationController);

  var isLoading = false.obs;
  var services = <ServiceModel>[].obs;
  var selectedService = Rxn<ServiceModel>();

  @override
  void onInit() {
    super.onInit();
    fetchServices();
  }

  // 🔹 GET - All Services
  Future<void> fetchServices() async {
    isLoading.value = true;
    try {
      final res = await api.get('/service/services/');
      debugPrint('🔹 [ServiceController] fetchServices() → ${res.statusCode}');
      debugPrint('📦 Body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          services.value = data
              .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      } else {
        Get.snackbar('Error', 'Failed to load services (${res.statusCode})');
      }
    } catch (e, stack) {
      debugPrint('❌ fetchServices() error: $e\n$stack');
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 GET - Single Service
  Future<void> fetchServiceById(int id) async {
    try {
      final res = await api.get('/service/services/$id/');
      debugPrint('🔹 [ServiceController] fetchServiceById($id) → ${res.statusCode}');
      debugPrint('📦 Body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        selectedService.value = ServiceModel.fromJson(data);
      } else {
        Get.snackbar('Error', 'Failed to fetch service details');
      }
    } catch (e) {
      debugPrint('❌ fetchServiceById() error: $e');
      Get.snackbar('Error', e.toString());
    }
  }

  // 🔹 POST - Add Service (only name, description, price)
  Future<void> addService({
    required String name,
    required String description,
    required double price,
  }) async {
    isLoading.value = true;
    try {
      final body = {
        "name": name,
        "description": description,
        "price": price,
        // REFINEMENT: Explicitly link to organization if selected
        if (organizationController.selectedOrganization.value?.id != null)
           "organization": organizationController.selectedOrganization.value!.id,
      };

      final res = await api.post('/service/services/', body);
      debugPrint('🟢 [ServiceController] addService → ${res.statusCode}');
      debugPrint('📦 Response: ${res.body}');

      if (res.statusCode == 201) {
        Get.snackbar('Success', 'Service added successfully');

        await fetchServices(); // Refresh list

        Get.offNamed('/admin/services');
      } else {
        Get.snackbar('Error', 'Failed to add service: ${res.body}');
      }
    } catch (e, stack) {
      debugPrint('❌ addService() error: $e\n$stack');
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 PATCH - Update Service (only name, description, price)
  Future<void> updateService(ServiceModel service) async {
    isLoading.value = true;
    try {
      final body = {
        if (service.name != null) "name": service.name,
        if (service.description != null) "description": service.description,
        if (service.price != null) "price": service.price,
      };

      final res = await api.patch('/service/services/${service.id}/', body);

      debugPrint('🟣 updateService(${service.id}) → ${res.statusCode}');
      debugPrint('📦 Response: ${res.body}');

      if (res.statusCode == 200) {
        Get.snackbar('Success', 'Service updated successfully');

        await fetchServices(); // Refresh list

        Get.offNamed('/admin/services');
      } else {
        Get.snackbar('Error', 'Update failed: ${res.body}');
      }
    } catch (e, stack) {
      debugPrint('❌ updateService() error: $e\n$stack');
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 DELETE - Remove Service
  Future<void> deleteService(int id) async {
    try {
      final res = await api.delete('/service/services/$id/');
      debugPrint('🔴 deleteService($id) → ${res.statusCode}');

      if (res.statusCode == 204) {
        services.removeWhere((s) => s.id == id);
        Get.snackbar('Deleted', 'Service removed successfully');
      } else {
        Get.snackbar('Error', 'Failed to delete service: ${res.body}');
      }
    } catch (e, stack) {
      debugPrint('❌ deleteService() error: $e\n$stack');
      Get.snackbar('Error', e.toString());
    }
  }
}
