// Update lib/features/auth/storage/auth_storage.dart

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hairsaloon/features/auth/signin/model/signin_model.dart';

class AuthStorage extends GetxService {
  static final GetStorage _box = GetStorage();
  final RxBool isLoggedIn = false.obs;

  SigninModel? _user;
  String? _token;
  String? _userEmail;
  int? _userId;          // User ID from SigninModel/Token
  int? _employeeId;      // Employee ID (fetched separately)
  int? _organizationId;

  Future<AuthStorage> init() async {
    await GetStorage.init();

    final storedUser = _box.read('user');
    final storedToken = _box.read('token');
    final storedEmail = _box.read('userEmail');
    final storedUserId = _box.read('userId');
    final storedEmployeeId = _box.read('employeeId'); 
    final storedOrganizationId = _box.read('organizationId');

    if (storedUser != null && storedToken != null) {
      _user = SigninModel.fromJson(Map<String, dynamic>.from(storedUser));
      _token = storedToken;
      print('DEBUG: Loaded TOKEN from storage: $_token');

      _userEmail = storedEmail;

      // Load User ID
      _userId = storedUserId is int
          ? storedUserId
          : int.tryParse(storedUserId.toString());
      
      if (_userId != null) {
          print('DEBUG: Loaded USER ID from storage: $_userId'); 
      }
      
      // Load Employee ID (Restored)
      _employeeId = storedEmployeeId is int
          ? storedEmployeeId
          : int.tryParse(storedEmployeeId.toString());
      
      if (_employeeId != null) {
          print('DEBUG: Loaded EMPLOYEE ID from storage: $_employeeId'); 
      }

      _organizationId = storedOrganizationId is int
          ? storedOrganizationId
          : int.tryParse(storedOrganizationId.toString());

      if (_user?.role != null) {
        isLoggedIn.value = true;
      }
    }
    return this;
  }

  Future<void> saveUser(SigninModel user, String email, {String? token}) async {
    _user = user;
    _userEmail = email;

    if (token != null) {
      _token = token;
      await _box.write('token', token);
      print('DEBUG: Saved TOKEN: $token');
    }

    // Store USER ID
    if (user.id != null) {
      _userId = user.id;
      await _box.write('userId', user.id); 
      print('DEBUG: Saved USER ID: ${_userId}'); 
    }

    await _box.write('user', user.toJson());
    await _box.write('userEmail', email);

    isLoggedIn.value = true;
  }

  // Restore saveEmployeeId function
  Future<void> saveEmployeeId(int employeeId) async {
    _employeeId = employeeId;
    await _box.write('employeeId', employeeId);
    print('DEBUG: Saved EMPLOYEE ID: $employeeId');
  }

  Future<void> saveOrganizationId(int organizationId) async {
    _organizationId = organizationId;
    await _box.write('organizationId', organizationId);
    print('DEBUG: Saved organization ID: $organizationId');
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _userEmail = null;
    _userId = null;
    _employeeId = null; // Reset employee ID
    _organizationId = null;
    isLoggedIn.value = false;

    await _box.remove('user');
    await _box.remove('token');
    await _box.remove('userEmail');
    await _box.remove('userId');
    await _box.remove('employeeId'); // Remove employee ID from storage
    await _box.remove('organizationId');
  }

  // --- Getters ---
  int? get userId => _userId;
  int? get employeeId => _employeeId; // Restore employeeId getter
  int? get organizationId => _organizationId;
  SigninModel? get user => _user;
  String? get token => _token;
  String? get getEmail => _userEmail;

  String get getRole => _user?.role ?? '';
  bool get isEmployee => getRole.toLowerCase() == 'employee';
  bool get isOwner => getRole.toLowerCase() == 'owner' || getRole.toLowerCase() == 'admin';
}