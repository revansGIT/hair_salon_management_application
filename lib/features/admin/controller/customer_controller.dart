import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/model/customer_model.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';

class CustomerController extends GetxController {
  final AdminApiService _api;
  final OrganizationController _orgController;
  final AuthStorage _authStorage;

  CustomerController(
    this._api,
    this._orgController,
    this._authStorage,
  );

  final RxList<CustomerModel> customers = <CustomerModel>[].obs;
  final Rxn<CustomerModel> selectedCustomer = Rxn<CustomerModel>();
  final RxBool isLoading = false.obs;
  final RxString lastError = ''.obs;

  static const String _basePath = '/customer/customers/';

  // ---------------------------------------------------------------------------
  // READ ALL
  // ---------------------------------------------------------------------------
  @override
  void onInit() {
    super.onInit();
    print("CustomerController initialized.");
  }

  Future<bool> fetchCustomers({bool force = false}) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    lastError.value = '';

    print("➡️ FETCH CUSTOMERS...");

    try {
      final res = await _api.get(_basePath);
      print("🔵 fetchCustomers() status: ${res.statusCode}");
      print("📦 Response: ${res.body}");

      if (res.statusCode == 200) {
        final dynamic body = jsonDecode(res.body);
        if (body is List) {
          customers.value = body
              .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
              .toList();

          print("✅ Customers loaded: ${customers.length}");
          isLoading.value = false;
          return true;
        } else {
          lastError.value = 'Unexpected payload shape';
          print("❌ Unexpected payload shape");
          customers.clear();
          isLoading.value = false;
          return false;
        }
      } else {
        lastError.value = 'Failed to load customers: ${res.statusCode}';
        print("❌ Failed to load customers: ${res.statusCode}");
        customers.clear();
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      lastError.value = 'Error fetching customers: $e';
      print("❌ Exception: $e");
      customers.clear();
      isLoading.value = false;
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // READ ONE
  // ---------------------------------------------------------------------------
  Future<CustomerModel?> fetchCustomer(int id) async {
    isLoading.value = true;
    lastError.value = '';

    print("➡️ FETCH CUSTOMER $id...");

    try {
      final res = await _api.get('$_basePath$id/');
      print("🔵 fetchCustomer($id) status: ${res.statusCode}");
      print("📦 Response: ${res.body}");

      if (res.statusCode == 200) {
        final cm = CustomerModel.fromJson(jsonDecode(res.body));
        selectedCustomer.value = cm;

        print("✅ Customer $id loaded.");
        isLoading.value = false;
        return cm;
      } else {
        lastError.value = 'Failed to load customer: ${res.statusCode}';
        print("❌ Failed to load customer: ${res.statusCode}");
        selectedCustomer.value = null;
        isLoading.value = false;
        return null;
      }
    } catch (e) {
      lastError.value = 'Error fetching customer: $e';
      print("❌ Exception while fetching: $e");
      selectedCustomer.value = null;
      isLoading.value = false;
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------
  Future<CustomerModel?> createCustomer({
    required String name,
    required int organization,
    required String phone,
    int points = 0,
  }) async {
    isLoading.value = true;
    lastError.value = '';

    print("➡️ CREATE CUSTOMER: $name");

    final body = {
      'name': name,
      'organization': organization,
      'phone': phone,
      'points': points,
    };

    try {
      final res = await _api.post(_basePath, body);
      print("🔵 createCustomer() status: ${res.statusCode}");
      print("📦 Response: ${res.body}");

      if (res.statusCode == 201 || res.statusCode == 200) {
        final cm = CustomerModel.fromJson(jsonDecode(res.body));
        customers.insert(0, cm);

        print("✅ Customer created with ID: ${cm.id}");
        isLoading.value = false;
        return cm;
      } else {
        lastError.value = 'Failed: ${res.statusCode} ${res.body}';
        print("❌ Failed to create customer: ${res.statusCode}");
        isLoading.value = false;
        return null;
      }
    } catch (e) {
      lastError.value = 'Exception: $e';
      print("❌ Exception creating customer: $e");
      isLoading.value = false;
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------
  Future<bool> updateCustomer({
    required int id,
    required String name,
    required int organization,
    required String phone,
    required int points,
  }) async {
    isLoading.value = true;
    lastError.value = '';

    print("➡️ UPDATE CUSTOMER $id...");

    final body = {
      'name': name,
      'organization': organization,
      'phone': phone,
      'points': points,
    };

    try {
      final res = await _api.put('$_basePath$id/', body);

      print("🔵 updateCustomer($id) status: ${res.statusCode}");
      print("📦 Response: ${res.body}");

      if (res.statusCode == 200 || res.statusCode == 204) {
        final idx = customers.indexWhere((c) => c.id == id);
        if (idx != -1) {
          if (res.body.isNotEmpty) {
            customers[idx] =
                CustomerModel.fromJson(jsonDecode(res.body));
          } else {
            customers[idx] = customers[idx].copyWith(
              name: name,
              organization: organization,
              phone: phone,
              points: points,
            );
          }
        }

        print("✅ Customer $id updated.");
        isLoading.value = false;
        return true;
      } else {
        lastError.value = 'Failed: ${res.statusCode} ${res.body}';
        print("❌ Failed to update customer: ${res.statusCode}");
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      lastError.value = 'Exception: $e';
      print("❌ Exception updating customer: $e");
      isLoading.value = false;
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // PATCH
  // ---------------------------------------------------------------------------
  Future<bool> patchCustomer(int id, Map<String, dynamic> body) async {
    isLoading.value = true;
    lastError.value = '';

    print("➡️ PATCH CUSTOMER $id...");

    try {
      final res = await _api.patch('$_basePath$id/', body);

      print("🔵 patchCustomer($id) status: ${res.statusCode}");
      print("📦 Response: ${res.body}");

      if (res.statusCode == 200 || res.statusCode == 204) {
        if (res.body.isNotEmpty) {
          final updated = CustomerModel.fromJson(jsonDecode(res.body));
          final idx = customers.indexWhere((c) => c.id == id);
          if (idx != -1) customers[idx] = updated;
          if (selectedCustomer.value?.id == id) selectedCustomer.value = updated;
        } else {
          final idx = customers.indexWhere((c) => c.id == id);
          if (idx != -1) {
            customers[idx] = customers[idx].copyWith(
              name: body['name'] ?? customers[idx].name,
              phone: body['phone'] ?? customers[idx].phone,
              organization:
                  body['organization'] ?? customers[idx].organization,
              points: body['points'] ?? customers[idx].points,
            );
          }
        }

        print("✅ Customer $id patched.");
        isLoading.value = false;
        return true;
      } else {
        lastError.value = 'Failed: ${res.statusCode} ${res.body}';
        print("❌ Failed to patch customer: ${res.statusCode}");
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      lastError.value = 'Exception: $e';
      print("❌ Exception patching customer: $e");
      isLoading.value = false;
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------
  Future<bool> deleteCustomer(int id) async {
    isLoading.value = true;
    lastError.value = '';

    print("➡️ DELETE CUSTOMER $id...");

    try {
      final res = await _api.delete('$_basePath$id/');

      print("🔵 deleteCustomer($id) status: ${res.statusCode}");
      print("📦 Response: ${res.body}");

      if (res.statusCode == 204 || res.statusCode == 200) {
        customers.removeWhere((c) => c.id == id);
        if (selectedCustomer.value?.id == id) selectedCustomer.value = null;

        print("🗑️ Customer $id deleted.");
        isLoading.value = false;
        return true;
      } else {
        lastError.value = 'Failed: ${res.statusCode} ${res.body}';
        print("❌ Failed to delete customer: ${res.statusCode}");
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      lastError.value = 'Exception: $e';
      print("❌ Exception deleting customer: $e");
      isLoading.value = false;
      return false;
    }
  }
}
