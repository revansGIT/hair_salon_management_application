// lib/routes/routes.dart
import 'package:get/get.dart';
import 'package:hairsaloon/features/Home/presentation/home_wrapper.dart';
import 'package:hairsaloon/features/admin/admin_routes.dart';
import 'package:hairsaloon/features/admin/bindings/admin_bindings.dart';
import 'package:hairsaloon/features/auth/signin/presentation/signin.dart';
import 'package:hairsaloon/features/Home/presentation/EmployeeHomeScreen.dart';
import 'package:hairsaloon/features/auth/signup/presentation/signup.dart';
import 'package:hairsaloon/features/employee/employee_routes.dart';

class AppRoutes {
  static const String signin = '/signin';
  static const String home = '/home';
  static const String signup = '/signup';

  static final routes = [
    GetPage(name: signin, page: () => Signin()),
    GetPage(
        name: home, 
        page: () => const HomeWrapper(), 
        binding: AdminBinding() 
    ),
    GetPage(name: signup, page: () => Signup()),

    ...AdminRoutes.routes,
    ...EmployeeRoutes.routes,
  ];
}
