// lib/features/admin/controller/transaction_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/admin/model/transaction_model.dart';

class TransactionController extends GetxController {
  final AdminApiService api;

  TransactionController(this.api);

  RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  // ============================
  // LIST ALL TRANSACTIONS (ADMIN)
  // ============================
  Future<void> fetchTransactions() async {
    isLoading.value = true;
    try {
      final res = await api.get('/transaction/transactions/');

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        transactions.value =
            data.map((e) => TransactionModel.fromJson(e)).toList();
      }
    } catch (e) {
      print("Admin fetchTransactions() ERROR: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ============================
  // READ SINGLE TRANSACTION
  // ============================
  Future<TransactionModel?> getTransaction(int id) async {
    final res = await api.get('/transaction/transactions/$id/');

    if (res.statusCode == 200) {
      return TransactionModel.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  // ============================
  // CREATE TRANSACTION
  // ============================
  Future<bool> createTransaction(TransactionModel model) async {
    final body = model.toJson();

    final res = await api.post('/transaction/transactions/', body);

    if (res.statusCode == 201) {
      fetchTransactions();
      return true;
    }

    print("CREATE TRANSACTION ERROR: ${res.body}");
    return false;
  }

  // ============================
  // UPDATE (PUT)
  // ============================
  Future<bool> updateTransaction(int id, TransactionModel model) async {
    final res = await api.put('/transaction/transactions/$id/', model.toJson());

    if (res.statusCode == 200) {
      fetchTransactions();
      return true;
    }

    print("UPDATE ERROR: ${res.body}");
    return false;
  }

  // ============================
  // PATCH UPDATE
  // ============================
  Future<bool> patchTransaction(int id, Map<String, dynamic> fields) async {
    final res =
        await api.patch('/transaction/transactions/$id/', fields);

    if (res.statusCode == 200) {
      fetchTransactions();
      return true;
    }

    print("PATCH ERROR: ${res.body}");
    return false;
  }

  // ============================
  // DELETE
  // ============================
  Future<bool> deleteTransaction(int id) async {
    final res = await api.delete('/transaction/transactions/$id/');

    if (res.statusCode == 204) {
      transactions.removeWhere((t) => t.id == id);
      return true;
    }

    print("DELETE ERROR: ${res.body}");
    return false;
  }
}
