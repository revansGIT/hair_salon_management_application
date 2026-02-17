// lib/features/employee/bindings/employee_bindings.dart
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/controller/withdraw_controller.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:hairsaloon/features/employee/controller/employee_balance_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_booking_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_transaction_controller.dart';

class EmployeeBinding extends Bindings {
  @override
  void dependencies() {
    // Auth and API Services (should be registered globally already)
    if (!Get.isRegistered<AuthStorage>()) {
      Get.lazyPut(() => AuthStorage(), fenix: true);
    }

    if (!Get.isRegistered<AdminApiService>()) {
      Get.lazyPut(() => AdminApiService(), fenix: true);
    }

    // Employee-specific controllers
    Get.lazyPut<EmployeeBalanceController>(
      () => EmployeeBalanceController(),
      fenix: true,
    );

    // Withdraw controller - needs AdminApiService dependency
    Get.lazyPut<WithdrawController>(
      () => WithdrawController(Get.find<AdminApiService>()),
      fenix: true,
    );

    // Employee Service Controller
    Get.lazyPut<EmployeeServiceController>(
      () => EmployeeServiceController(),
      fenix: true,
    );

    // Employee Booking Controller
    Get.lazyPut<EmployeeBookingController>(
      () => EmployeeBookingController(),
      fenix: true,
    );

    // Employee Transaction Controller
    Get.lazyPut<EmployeeTransactionController>(
      () => EmployeeTransactionController(),
      fenix: true,
    );
  }
}