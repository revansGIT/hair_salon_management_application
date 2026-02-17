// lib/features/employee/controller/employee_transaction_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/admin/model/transaction_model.dart';

class EmployeeTransactionController extends GetxController {
  final AdminApiService api = Get.find<AdminApiService>();

  RxList<TransactionModel> myTransactions = <TransactionModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyTransactions();
  }

  Future<void> fetchMyTransactions() async {
    isLoading.value = true;
    try {
      // The backend should return only transactions associated with the 
      // Employee Token used in the header.
      final res = await api.get('/transaction/transactions/');
      
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        myTransactions.value = data.map((e) => TransactionModel.fromJson(e)).toList();
      }
    } catch (e) {
      print("Error fetching employee transactions: $e");
    } finally {
      isLoading.value = false;
    }
  }
}