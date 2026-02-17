// lib/features/admin/controller/organization_balance_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/model/organization_balance_model.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';

class OrganizationBalanceController extends GetxController {
  final AdminApiService api;

  OrganizationBalanceController(this.api);

  RxList<OrganizationBalanceModel> records =
      <OrganizationBalanceModel>[].obs;
  Rxn<OrganizationBalanceModel> orgBalance = Rxn<OrganizationBalanceModel>();
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrganizationBalances();
  }

  // GET – List all org balances for the owner
  Future<void> fetchOrganizationBalances() async {
    isLoading.value = true;

    try {
      final res = await api.get('/balance/organization-balances/');

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        records.value =
            data.map((e) => OrganizationBalanceModel.fromJson(e)).toList();

        if (records.isNotEmpty) {
          orgBalance.value = records.first;
        }
      }
    } catch (e) {
      print("fetchOrganizationBalances ERROR: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // POST
  Future<bool> createBalance(OrganizationBalanceModel m) async {
    final res = await api.post(
      '/balance/organization-balances/',
      m.toJson(),
    );

    if (res.statusCode == 201) {
      fetchOrganizationBalances();
      return true;
    }

    print("CREATE ORG BALANCE ERROR: ${res.body}");
    return false;
  }

  // PUT
  Future<bool> updateBalance(int id, OrganizationBalanceModel m) async {
    final res = await api.put(
      '/balance/organization-balances/$id/',
      m.toJson(),
    );

    if (res.statusCode == 200) {
      fetchOrganizationBalances();
      return true;
    }

    print("UPDATE ORG BALANCE ERROR: ${res.body}");
    return false;
  }

  // PATCH
  Future<bool> patchBalance(int id, Map<String, dynamic> data) async {
    final res = await api.patch(
      '/balance/organization-balances/$id/',
      data,
    );

    if (res.statusCode == 200) {
      fetchOrganizationBalances();
      return true;
    }

    print("PATCH ORG BALANCE ERROR: ${res.body}");
    return false;
  }

  // void refreshBalance() async {
  //   await fetchOrganizationBalance();
  // }

  // DELETE
  Future<bool> deleteBalance(int id) async {
    final res =
        await api.delete('/balance/organization-balances/$id/');

    if (res.statusCode == 204) {
      records.removeWhere((b) => b.id == id);
      return true;
    }

    print("DELETE ORG BALANCE ERROR: ${res.body}");
    return false;
  }
}
