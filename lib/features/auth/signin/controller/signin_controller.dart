// lib/features/auth/signin/controller/signin_controller.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/api/api_constants.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:http/http.dart' as http;
import '../model/signin_model.dart';

class SigninController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  late final AuthStorage _auth;

  @override
  void onInit() {
    super.onInit();
    _auth = Get.find<AuthStorage>();
  }

  // Helper function to decode JWT payload safely
  Map<String, dynamic> _decodeToken(String token) {
    // JWT structure: header.payload.signature
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return {};
      }
      // Decode the payload (second part of the token)
      String payload = parts[1];
      
      // Fix for base64 padding issues often found in JWTs
      String normalizedPayload = base64Url.normalize(payload);
      
      final payloadMap = utf8.decode(base64Url.decode(normalizedPayload));
      return jsonDecode(payloadMap);
    } catch (e) {
      debugPrint("Error decoding token payload: $e");
      return {};
    }
  }

  Future<void> handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please enter both email and password", 
        backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }

    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/User/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        debugPrint("API LOGIN RESPONSE DATA: $data");
        final user = SigninModel.fromJson(data);

        // 1️⃣ CHECK TOKEN VALIDITY
        if (user.access == null || user.access!.isEmpty) {
          throw Exception('Server returned login success but missing token.');
        }

        // 🔥 CRITICAL FIX: Extract user_id from the access token
        final payload = _decodeToken(user.access!);
        final int? userIdFromToken = payload['user_id'] is String
          ? int.tryParse(payload['user_id'])
          : payload['user_id'] as int?;

        // 2️⃣ SAVE DATA
        // We temporarily pass the token's user ID as the SigninModel's ID.
        // This ensures AuthStorage saves the correct employee ID.
        user.id = userIdFromToken;

        // This saveUser call will now find and save the user.id (which is the employee ID)
        await _auth.saveUser(user, email, token: user.access);

        // 3️⃣ ROLE BASED LOGIC
        String welcomeMsg = "Welcome ${user.name ?? 'User'}";
        
        if (_auth.isEmployee) {
          // ❌ REMOVED: No need to call fetchEmployeeId anymore!
          // The Employee ID is already saved from the login response (user.id).
          welcomeMsg += " (Employee)";
        } else if (_auth.isOwner) {
          welcomeMsg += " (Owner)";
        }

        // 4️⃣ NAVIGATION
        // Since we fixed HomeScreen to be adaptive, we route to /home.
        // The HomeScreen will auto-detect the role and show the correct view.
        Get.offAllNamed('/home');

        Get.snackbar("Success", welcomeMsg,
          backgroundColor: AppColors.primary, colorText: Colors.white);

      } else {
        // Parse error message safely
        final data = _tryParseJson(response.body);
        final errorMsg = data is Map ? (data['detail'] ?? "Invalid credentials") : "Login failed";
        
        Get.snackbar("Login Failed", errorMsg.toString(),
          backgroundColor: AppColors.error, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Network Error", "Connection failed: $e",
        backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  dynamic _tryParseJson(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
