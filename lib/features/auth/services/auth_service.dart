import 'package:get/get.dart';
import 'package:hairsaloon/features/auth/signin/model/signin_model.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';

class AuthService {
  final AuthStorage _auth = Get.find<AuthStorage>();

  /// Save user after successful sign-in
  Future<void> saveUserData(SigninModel user, email, {String? token}) async {
    await _auth.saveUser(user, email, token: token);
    print("User role after login: ${_auth.getRole}");
  }

  /// Save user after successful sign-up
  Future<void> saveSignupUser(SigninModel user, email, {String? token}) async {
    await _auth.saveUser(user, email, token: token);
    print("User role after signup: ${_auth.getRole}");
  }

  /// Logout and clear session
  Future<void> logoutUser() async {
    await _auth.logout();
    Get.offAllNamed('/signin');
  }

  /// Access stored user (optional helper)
  SigninModel? get currentUser => _auth.user;
  String? get token => _auth.token;
  bool get isLoggedIn => _auth.isLoggedIn.value;
}
