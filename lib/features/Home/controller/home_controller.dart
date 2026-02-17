// lib/features/Home/controller/home_controller.dart
import 'package:get/get.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';

class HomeController extends GetxController with StateMixin<List<String>> {
  final AuthStorage authStorage = Get.find<AuthStorage>();

  var userDisplayName = 'Guest'.obs;
  var userRole = ''.obs;
  var userEmail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    initializeUserAndFetchData();
    
  }

  void initializeUserAndFetchData() {
    // 1. Get the email
    final email = authStorage.getEmail ?? '';
    
    // 2. Derive the display name here (Logic moved from AuthStorage)
    // If the user model has a name, use it. Otherwise, split the email.
    String name = authStorage.user?.name ?? '';
    
    if (name.isEmpty && email.isNotEmpty) {
      if (email.contains('@')) {
        name = email.split('@').first;
      } else {
        name = 'Guest';
      }
    }

    // 3. Get the role
    final role = authStorage.getRole.trim(); 

    // 4. Update observables
    userDisplayName.value = name.isNotEmpty ? name : 'Guest';
    userRole.value = role;
    userEmail.value = email;
    final auth = Get.find<AuthStorage>();
    // print("Current Employee ID from Storage: ${auth.employeeId}");
    
  }

  void handleLogout() async {
    await authStorage.logout();
    Get.offAllNamed('/signin');
  }
}