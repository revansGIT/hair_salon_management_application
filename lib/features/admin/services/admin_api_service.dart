// lib/features/admin/services/admin_api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart'; // Import Get for Get.find()
import 'package:hairsaloon/core/api/api_constants.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';


class AdminApiService {
  // Use a constant for the base URL
  static const String _base = ApiConstants.baseUrl;

  // 🔹 Synchronous method to build headers, retrieving token from the active GetX instance
  Map<String, String> _headers() {
    // Retrieve the initialized AuthStorage instance
    final AuthStorage authStorage = Get.find<AuthStorage>(); 
    
    // Use the synchronous token getter
    final token = authStorage.token;
    
    final headers = {
      'Content-Type': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      // CRITICAL FIX: Add the Authorization header for API access
      headers['Authorization'] = 'Bearer $token'; 
    }
    return headers;
  }

  // --- HTTP Methods ---

  Future<http.Response> get(String path) async {
    final url = Uri.parse('$_base$path');
    final headers = _headers(); // Get headers synchronously
    return http.get(url, headers: headers);
  }

  Future<http.Response> post(String path, Map body) async {
    final url = Uri.parse('$_base$path');
    final headers = _headers(); // Get headers synchronously
    return http.post(url, headers: headers, body: jsonEncode(body));
  }

  Future<http.Response> put(String path, Map body) async {
    final url = Uri.parse('$_base$path');
    final headers = _headers();
    return http.put(url, headers: headers, body: jsonEncode(body));
  }

  Future<http.Response> patch(String path, Map body) async {
    final url = Uri.parse('$_base$path');
    final headers = _headers();
    return http.patch(url, headers: headers, body: jsonEncode(body));
  }

  Future<http.Response> delete(String path) async {
    final url = Uri.parse('$_base$path');
    final headers = _headers();
    return http.delete(url, headers: headers);
  }

  // --- Helper ---
  
  // Helper: check subscription status
  Future<bool> checkSubscription() async {
    final res = await get('/subscription/api/subscriptions/');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      // TODO: adapt logic to API response shape
      return (data is List && data.isNotEmpty);
    }
    return false;
  }
}