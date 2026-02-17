// lib/features/admin/controller/expense_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/admin/model/expense_model.dart';

class ExpenseController extends GetxController {
  final AdminApiService api;
  final OrganizationController organizationController;
  ExpenseController(this.api, this.organizationController);

  RxList<ExpenseModel> expenses = <ExpenseModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchExpenses();
    super.onInit();
  }

  // FETCH EXPENSES
  Future<void> fetchExpenses() async {
    isLoading.value = true;
    const path = '/Expense/expenses/';
    
    try {
      final res = await api.get(path);
      
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        expenses.value = data.map((e) => ExpenseModel.fromJson(e)).toList();
      } else {
        Get.snackbar(
          'Error',
          'Failed to load expenses',
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load expenses: ${e.toString()}',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ADD EXPENSE
  Future<bool> addExpense({
    required String title,
    required double amount,
  }) async {
    // Get organization ID
    final orgId = organizationController.selectedOrganization.value?.id;
    if (orgId == null) {
      Get.snackbar(
        'Error',
        'Please select an organization first',
      );
      return false;
    }

    // Prepare request body
    final body = {
      'title': title.trim(),
      'amount': amount.toString(),
      'organization': orgId,
    };

    try {
      const path = '/Expense/expenses/';
      final res = await api.post(path, body);

      if (res.statusCode == 201) {
        await fetchExpenses(); // Refresh the list
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to add expense',
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add expense: ${e.toString()}',
      );
      return false;
    }
  }

  // UPDATE EXPENSE
  Future<bool> updateExpense({
    required int id,
    required String title,
    required double amount,
  }) async {
    final body = {
      'title': title.trim(),
      'amount': amount.toString(),
    };

    try {
      final path = '/Expense/expenses/$id/';
      final res = await api.patch(path, body);

      if (res.statusCode == 200) {
        await fetchExpenses(); // Refresh the list
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to update expense',
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update expense: ${e.toString()}',
      );
      return false;
    }
  }

  // DELETE EXPENSE
  Future<bool> deleteExpense(int id) async {
    try {
      final path = '/Expense/expenses/$id/';
      final res = await api.delete(path);

      if (res.statusCode == 204 || res.statusCode == 200) {
        // Remove from local list
        expenses.removeWhere((expense) => expense.id == id);
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to delete expense',
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete expense: ${e.toString()}',
      );
      return false;
    }
  }

  // GET TOTAL EXPENSES
  double get totalExpenses {
    return expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  // GET EXPENSES BY ORGANIZATION
  List<ExpenseModel> getExpensesByOrganization(int orgId) {
    return expenses.where((expense) => expense.organizationId == orgId).toList();
  }
}