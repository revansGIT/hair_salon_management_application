//lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart'; 
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart'; 
import 'package:hairsaloon/features/auth/signin/controller/signin_controller.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:hairsaloon/routes/routes.dart';

// --- Permission Request Function ---
Future<void> _requestPermissions() async {
  final List<Permission> permissionsToRequest = [
    Permission.location, 
    Permission.bluetoothConnect,
    Permission.storage, 
    Permission.camera,
    Permission.microphone,
  ];

  await permissionsToRequest.request();
}
// -----------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  
  await _requestPermissions();

  // 1. Initialize AuthStorage globally
  final auth = await Get.putAsync(() => AuthStorage().init(), permanent: true);

  // 2. 🔑 CRITICAL FIX: Register AdminApiService permanently.
  // This must happen BEFORE SigninController is put, as SigninController 
  // uses this service right after a successful login.
  Get.put(AdminApiService(), permanent: true); 

  // 3. Put SigninController as permanent
  Get.put(SigninController(), permanent: true);

  // Set initial route
  String initialRoute = AppRoutes.signin;

  if (auth.isLoggedIn.value) {
    initialRoute = '/home';   
  }

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: initialRoute,
      getPages: AppRoutes.routes,
    );
  }
}