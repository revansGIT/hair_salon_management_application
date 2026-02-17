import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:hairsaloon/core/api/api_constants.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/auth/signup/model/signup_model.dart';
import 'package:hairsaloon/routes/routes.dart';

class SignupController extends GetxController {
  // Constants
  static const int _minPasswordLength = 8;
  static const int _maxFieldLength = 100;
  static const int _maxAddressLength = 255;
  static const Duration _requestTimeout = Duration(seconds: 30);

  // Text controllers
  final emailController = TextEditingController();
  final usernameController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();

  // Observables
  final isLoading = false.obs;

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  /// Validate phone format (basic check for digits)
  bool _isValidPhone(String phone) {
    return RegExp(r'^[0-9\-\+\s]{7,15}$').hasMatch(phone);
  }

  /// Validate all inputs
  bool _validateInputs() {
    final email = emailController.text.trim();
    final username = usernameController.text.trim();
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();
    final password = passwordController.text.trim();

    // Check for empty fields
    if (email.isEmpty ||
        username.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty ||
        phone.isEmpty ||
        address.isEmpty ||
        password.isEmpty) {
      Get.snackbar(
        "Missing Fields",
        "Please fill in all fields.",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return false;
    }

    // Validate email format
    if (!_isValidEmail(email)) {
      Get.snackbar(
        "Invalid Email",
        "Please enter a valid email address.",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return false;
    }

    // Validate phone format
    if (!_isValidPhone(phone)) {
      Get.snackbar(
        "Invalid Phone",
        "Please enter a valid phone number (7-15 digits).",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return false;
    }

    // Validate password strength
    if (password.length < _minPasswordLength) {
      Get.snackbar(
        "Weak Password",
        "Password must be at least $_minPasswordLength characters.",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return false;
    }

    // Validate field lengths
    if (username.length > _maxFieldLength ||
        firstName.length > _maxFieldLength ||
        lastName.length > _maxFieldLength) {
      Get.snackbar(
        "Input Too Long",
        "Some fields exceed maximum length.",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return false;
    }

    if (address.length > _maxAddressLength) {
      Get.snackbar(
        "Address Too Long",
        "Address cannot exceed $_maxAddressLength characters.",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  /// Parse error response safely
  String _parseErrorMessage(String? responseBody) {
    try {
      if (responseBody == null || responseBody.isEmpty) {
        return 'An error occurred. Please try again.';
      }

      final errorData = jsonDecode(responseBody);
      if (errorData is Map && errorData.containsKey('detail')) {
        return errorData['detail'].toString();
      }

      return 'An error occurred. Please try again.';
    } catch (e) {
      debugPrint('Error parsing response: $e');
      return 'An error occurred. Please try again.';
    }
  }

  /// Main Signup Logic (API + Local Save)
  Future<void> signupUser() async {
    if (!_validateInputs()) return;

    isLoading.value = true;

    final email = emailController.text.trim();

    try {
      final signupModel = SignupModel(
        email: email,
        username: usernameController.text.trim(),
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        password: passwordController.text.trim(),
        role: "owner",
      );

      final url = Uri.parse('${ApiConstants.baseUrl}/User/signup/owner/');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(signupModel.toJson()),
          )
          .timeout(
            _requestTimeout,
            onTimeout: () =>
                throw TimeoutException('Signup request timeout after $_requestTimeout'),
          );

      debugPrint("🔹 Signup Status Code: ${response.statusCode}");
      debugPrint("🔹 Signup Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          "Success",
          "Account created successfully! Please sign in.",
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        // ✅ Don't save token or auto-login
        // ✅ Redirect to Sign In page instead of Home
        Get.offAllNamed(AppRoutes.signin);
      } else {
        final errorMessage = _parseErrorMessage(response.body);

        Get.snackbar(
          "Signup Failed",
          errorMessage,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on TimeoutException catch (e) {
      debugPrint("⏱ Timeout error: $e");
      Get.snackbar(
        "Request Timeout",
        "The request took too long. Please try again.",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint("❌ Signup error: $e");
      Get.snackbar(
        "Error",
        "Signup failed: ${e.toString()}",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Cleanup controllers
  @override
  void onClose() {
    emailController.dispose();
    usernameController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}