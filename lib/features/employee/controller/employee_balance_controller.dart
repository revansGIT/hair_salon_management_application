// lib/features/employee/controller/employee_balance_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/employee/model/employee_balance_model.dart';

class EmployeeBalanceController extends GetxController {
  final AdminApiService api = Get.find();

  RxList<EmployeeBalanceModel> balances = <EmployeeBalanceModel>[].obs;
  Rxn<EmployeeBalanceModel> myBalance = Rxn<EmployeeBalanceModel>();
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyBalance();
  }

  // GET – list all balances for this employee (token-based)
  Future<void> fetchMyBalance() async {
    isLoading.value = true;
    try {
      final res = await api.get('/balance/employee-balances/');

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        balances.value =
            data.map((e) => EmployeeBalanceModel.fromJson(e)).toList();

        // Usually employee has 1 balance record
        if (balances.isNotEmpty) {
          myBalance.value = balances.first;
        }
      }
    } catch (e) {
      print("fetchMyBalance() ERROR: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // POST
  Future<bool> createBalance(EmployeeBalanceModel balance) async {
    final res = await api.post(
      '/balance/employee-balances/',
      balance.toJson(),
    );

    if (res.statusCode == 201) {
      fetchMyBalance();
      return true;
    }

    print("ERROR creating employee balance: ${res.body}");
    return false;
  }

  // PUT
  Future<bool> updateBalance(int id, EmployeeBalanceModel balance) async {
    final res = await api.put(
      '/balance/employee-balances/$id/',
      balance.toJson(),
    );

    if (res.statusCode == 200) {
      fetchMyBalance();
      return true;
    }

    print("ERROR updating employee balance: ${res.body}");
    return false;
  }

  // PATCH
  Future<bool> patchBalance(int id, Map<String, dynamic> data) async {
    final res = await api.patch(
      '/balance/employee-balances/$id/',
      data,
    );

    if (res.statusCode == 200) {
      fetchMyBalance();
      return true;
    }

    print("ERROR patching employee balance: ${res.body}");
    return false;
  }

  // DELETE
  Future<bool> deleteBalance(int id) async {
    final res = await api.delete('/balance/employee-balances/$id/');

    if (res.statusCode == 204) {
      balances.removeWhere((b) => b.id == id);
      return true;
    }

    print("ERROR deleting employee balance: ${res.body}");
    return false;
  }
}
