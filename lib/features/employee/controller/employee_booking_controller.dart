// lib/features/employee/controller/employee_booking_controller.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:hairsaloon/features/admin/model/service_model.dart'; 
import 'package:hairsaloon/features/admin/model/booking_model.dart';

class EmployeeBookingController extends GetxController {
  final AuthStorage auth = Get.find<AuthStorage>();
  
  final RxList<ServiceModel> _selectedServices = <ServiceModel>[].obs; 
  List<ServiceModel> get selectedServices => _selectedServices;
  
  final RxList<BookingModel> _savedBookings = <BookingModel>[].obs;
  List<BookingModel> get savedBookings => _savedBookings;
  
  final Rx<DateTime?> _bookingDate = Rx<DateTime?>(null);
  DateTime? get bookingDate => _bookingDate.value;
  set bookingDate(DateTime? value) => _bookingDate.value = value;
  
  final RxDouble _finalPrice = 0.0.obs;
  double get finalPrice => _finalPrice.value;
  set finalPrice(double value) => _finalPrice.value = value;
  
  final RxBool _isSaving = false.obs;
  bool get isSaving => _isSaving.value;
  set isSaving(bool value) => _isSaving.value = value;
  
  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  set isLoading(bool value) => _isLoading.value = value;

  @override
  void onInit() {
    super.onInit();
    fetchEmployeeBookings();
  }

  bool isServiceSelected(ServiceModel service) {
    return _selectedServices.any((s) => s.id == service.id);
  }

  void toggleService(ServiceModel s) {
    if (s.id == null) return;
    
    final existingIndex = _selectedServices.indexWhere((existing) => existing.id == s.id);
    if (existingIndex != -1) {
      _selectedServices.removeAt(existingIndex);
    } else {
      _selectedServices.add(s);
    }
    
    calculateTotal();
  }

  void calculateTotal() {
    final total = _selectedServices.fold(
      0.0,
      (sum, s) => sum + (s.price ?? 0.0), 
    );
    _finalPrice.value = total;
  }

  Future<void> fetchEmployeeBookings() async {
    // Could fetch from local storage or cache
    _isLoading.value = false;
  }

  Future<bool> createBooking({
    required String customerName,
    required String phone,
    required DateTime? date,
  }) async {
    if (isSaving) return false;

    // === PHONE VALIDATION ===
    final phoneRegex = RegExp(r'^(?:\+?88)?01[3-9]\d{8}$');  
    if (!phoneRegex.hasMatch(phone)) {
      Get.snackbar(
        "Invalid Phone Number",
        "Please enter a valid Bangladeshi number.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    // === DATE VALIDATION ===
    if (date == null || date.isBefore(DateTime.now())) {
      Get.snackbar(
        "Invalid Date",
        "Booking time cannot be in the past.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (_selectedServices.isEmpty) {
      Get.snackbar("Error", "Please select at least one service");
      return false;
    }

    _isSaving.value = true;

    try {
      // Format service names consistently
      String formatName(String? n) =>
          n == null || n.isEmpty ? "Service" : "${n[0].toUpperCase()}${n.substring(1)}";

      final serviceIds = _selectedServices.map((e) => e.id ?? 0).where((id) => id > 0).toList();

      final booking = BookingModel(
        employeeId: auth.employeeId ?? 0,
        serviceId: serviceIds.first,
        customerName: formatName(customerName),
        phone: phone,
        date: date,
        serviceName: formatName(_selectedServices.first.name),
        price: finalPrice,
      );

      _savedBookings.add(booking);

      final transactionData = {
        "amount": finalPrice.toStringAsFixed(2),
        "service": serviceIds,
        "customer": 1,
      };

      final api = Get.find<AdminApiService>();
      final res = await api.post('/transaction/transactions/', transactionData);

      if (res.statusCode == 201) {
        clearForm();
        Get.back();
        Get.snackbar(
          "Success",
          "Booking created successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      }

      return false;
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    } finally {
      _isSaving.value = false;
    }
  }

  // Clear form
  void clearForm() {
    _selectedServices.clear();
    _bookingDate.value = null;
    _finalPrice.value = 0.0;
  }
}