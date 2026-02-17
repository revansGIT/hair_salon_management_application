// lib/features/employee/employee_routes.dart
import 'package:get/get.dart';
import 'package:hairsaloon/features/employee/bindings/employee_bindings.dart';
import 'package:hairsaloon/features/employee/presentation/balance/employee_balance_page.dart';
import 'package:hairsaloon/features/employee/presentation/booking/employee_booking_page.dart';
import 'package:hairsaloon/features/employee/presentation/dashboard/employee_dashboard_page.dart';
import 'package:hairsaloon/features/employee/presentation/services/employee_services_page.dart';
import 'package:hairsaloon/features/employee/presentation/services/add_employee_service_page.dart';
import 'package:hairsaloon/features/employee/presentation/revenue/employee_revenue_page.dart';
import 'package:hairsaloon/features/employee/presentation/transactions/employee_transactions_page.dart';
import 'package:hairsaloon/features/employee/presentation/withdraw/employee_withdraw_create_page.dart';
import 'package:hairsaloon/features/employee/presentation/withdraw/employee_withdraw_history_page.dart'; 

class EmployeeRoutes {
  static const dashboard = '/employee/dashboard';
  static const services = '/employee/services';
  static const addService = '/employee/service/add';
  static const booking = '/employee/booking';
  static const revenue = '/employee/revenue';
  static const transactions = '/employee/transactions';
  static const balance = '/employee/balance';
  static const withdraw = '/employee/withdraw';
  static const withdrawAdd = '/employee/withdraw/add';

  static final routes = [
    GetPage(
      name: dashboard,
      page: () => EmployeeDashboardPage(),
      binding: EmployeeBinding(),
    ),
    GetPage(
      name: services,
      page: () => EmployeeServicesPage(),
      binding: EmployeeBinding(),
    ),
    GetPage(
      name: addService,
      page: () => AddEmployeeServicePage(),
      binding: EmployeeBinding(),
    ),
    GetPage(
      name: booking,
      page: () => EmployeeBookingPage(),
      binding: EmployeeBinding(),
    ),
    GetPage(
      name: revenue,
      page: () => EmployeeRevenuePage(),
      binding: EmployeeBinding(),
    ),
    // Transactions Page
    GetPage(
      name: transactions,
      page: () => const EmployeeTransactionsPage(),
      binding: EmployeeBinding(),
    ),
    // Balance Page - ADD BINDING
    GetPage(
      name: balance,
      page: () => EmployeeBalancePage(),
      binding: EmployeeBinding(), // Add this line
    ),
    // Withdraw History Page - ADD BINDING
    GetPage(
      name: withdraw,
      page: () => EmployeeWithdrawHistoryPage(),
      binding: EmployeeBinding(), // Add this line
    ),
    // Withdraw Create Page - ADD BINDING
    GetPage(
      name: withdrawAdd,
      page: () => EmployeeWithdrawCreatePage(),
      binding: EmployeeBinding(), // Add this line
    ),
  ];
}