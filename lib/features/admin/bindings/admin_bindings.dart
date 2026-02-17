// lib/features/admin/bindings/admin_bindings.dart
import 'package:get/get.dart';
import 'package:hairsaloon/features/Home/controller/home_controller.dart';
import 'package:hairsaloon/features/admin/controller/customer_controller.dart';
import 'package:hairsaloon/features/admin/controller/employee_controller.dart';
import 'package:hairsaloon/features/admin/controller/expense_controller.dart';
import 'package:hairsaloon/features/admin/controller/organization_balance_controller.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/admin/controller/report_controller.dart';
import 'package:hairsaloon/features/admin/controller/service_controller.dart';
import 'package:hairsaloon/features/admin/controller/subscription_controller.dart';
import 'package:hairsaloon/features/admin/controller/transaction_controller.dart';
import 'package:hairsaloon/features/admin/controller/withdraw_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import '../controller/admin_dashboard_controller.dart';
import '../services/admin_api_service.dart';
import '../../auth/storage/auth_storage.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    // 1️⃣ Auth storage
    final AuthStorage authStorage = Get.find<AuthStorage>();
    final token = authStorage.token ?? '';

    // 2️⃣ Admin API service
    Get.lazyPut<AdminApiService>(
      () => AdminApiService(),
      fenix: true,
    );
    
    // 3️⃣ Core Dependencies
    Get.lazyPut<SubscriptionController>(
      () => SubscriptionController(Get.find<AdminApiService>()),
      fenix: true,
    );
    
    Get.lazyPut<OrganizationController>(
      () => OrganizationController(Get.find<AdminApiService>()), 
      fenix: true,
    );

    // Balance controllers (required globally)
    Get.lazyPut<OrganizationBalanceController>(
      () => OrganizationBalanceController(Get.find()),
      fenix: true,
    );

    // 4️⃣ Controllers
    Get.lazyPut<AdminDashboardController>(
      () => AdminDashboardController(Get.find<AdminApiService>()),
      fenix: true,
    );
    
    Get.lazyPut<EmployeeController>(
      () => EmployeeController(
        Get.find<AdminApiService>(),
        Get.find<OrganizationController>(),
        Get.find<SubscriptionController>(), 
      ),
      fenix: true,
    );
    
    Get.lazyPut<ServiceController>(
      () => ServiceController(
          Get.find<AdminApiService>(), 
          Get.find<OrganizationController>()
      ),
      fenix: true,
    );
    
    Get.lazyPut<TransactionController>(
      () => TransactionController(Get.find<AdminApiService>()),
      fenix: true,
    );
    
    Get.lazyPut<ExpenseController>(
      () => ExpenseController(
          Get.find<AdminApiService>(),
          Get.find<OrganizationController>()
      ),
      fenix: true,
    );

    Get.lazyPut<CustomerController>(
      () => CustomerController(
        Get.find<AdminApiService>(),
        Get.find<OrganizationController>(),
        Get.find<AuthStorage>(),
      ),
      fenix: true,
    );
    
    Get.lazyPut<ReportController>(
      () => ReportController(
          Get.find<AdminApiService>(),
          Get.find<OrganizationController>()
      ),
      fenix: true,
    );

    Get.lazyPut<EmployeeServiceController>(
      () => EmployeeServiceController(),
      fenix: true,
    );

    // Withdraw controller must be global (IMPORTANT)
    Get.lazyPut<WithdrawController>(
      () => WithdrawController(Get.find()),
      fenix: true,
    );

    Get.lazyPut<HomeController>(
      () => HomeController(),
      fenix: true,
    );
  }
}
