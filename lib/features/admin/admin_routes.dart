// lib/features/admin/admin_routes.dart
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/bindings/admin_bindings.dart';
import 'package:hairsaloon/features/admin/controller/organization_balance_controller.dart';
import 'package:hairsaloon/features/admin/presentation/pages/balance/admin_balance_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/dashboard_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/employee/add_employee_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/employee/employees_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/organization/add_organization_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/organization/organization_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/reports/reports_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/service/services_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/service/add_service_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/subscription/subscription_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/expenses/expenses_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/customers/customers_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/transactions/transactions_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/withdraw/admin_withdraw_add_page.dart';
import 'package:hairsaloon/features/admin/presentation/pages/withdraw/admin_withdraw_page.dart';

class AdminRoutes {
  static const dashboard = '/admin/dashboard';
  static const organization = '/admin/organization';
  static const addOrganization = '/admin/organization/add';
  static const employees = '/admin/employees';
  static const addEmployee = '/admin/employees/add';
  static const subscription = '/admin/subscription';
  static const services = '/admin/services';
  static const addService = '/admin/services/add';
  static const transactions = '/admin/transactions';
  static const expenses = '/admin/expenses';
  static const reports = '/admin/reports';
  static const customers = '/admin/customers';
  static const balance = '/admin/balance';
  static const withdraw = '/admin/withdraw';
  static const withdrawAdd = '/admin/withdraw/add';

  static final routes = [
    GetPage(
      name: dashboard,
      page: () => DashboardPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: organization,
      page: () => OrganizationPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: addOrganization, 
      page: () => AddOrganizationPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: employees, 
      page: () => EmployeesPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: addEmployee, 
      page: () => AddEmployeePage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: subscription, 
      page: () => SubscriptionPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: services, 
      page: () => ServicesPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: addService, 
      page: () => AddServicePage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: transactions,
      page: () => AdminTransactionsPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: expenses,
      page: () => ExpensesPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: reports,
      page: () => ReportsPage(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: customers,
      page: () => CustomersPage(),
      binding: AdminBinding(),
    ),

    GetPage(
      name: AdminRoutes.balance,
      page: () => AdminBalancePage(),
      binding: BindingsBuilder(() {
        Get.put(OrganizationBalanceController(Get.find()));
      }),
    ),
    // Withdraws Page
    GetPage(
      name: AdminRoutes.withdraw,
      page: () => AdminWithdrawPage(),
    ),
    GetPage(
      name: AdminRoutes.withdrawAdd,
      page: () => AdminWithdrawAddPage(),
    ),
  ];
}