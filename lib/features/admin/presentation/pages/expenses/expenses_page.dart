// lib/features/admin/presentation/pages/transactions/expenses_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/controller/expense_controller.dart';
import 'package:hairsaloon/features/admin/model/expense_model.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:intl/intl.dart';

class ExpensesPage extends StatelessWidget {
  ExpensesPage({super.key});

  final ExpenseController controller = Get.find<ExpenseController>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  ExpenseModel? _editingExpense; // Store the expense being edited

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          "Expenses",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchExpenses(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () => _showAddExpenseDialog(),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.fetchExpenses(),
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (controller.expenses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.money_off, size: 64, color: AppColors.hint),
                  const SizedBox(height: 16),
                  Text(
                    "No expenses yet",
                    style: TextStyle(fontSize: 16, color: AppColors.hint),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tap + to add your first expense",
                    style: TextStyle(fontSize: 14, color: AppColors.hint),
                  ),
                ],
              ),
            );
          }

          // Calculate total expenses
          final totalExpenses = controller.totalExpenses;

          return Column(
            children: [
              // Total Expenses Card
              Padding(
                padding: const EdgeInsets.all(12),
                child: Card(
                  color: theme.colorScheme.surface,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.money_off, color: Colors.red, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Total Expenses",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.hint,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "৳${totalExpenses.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${controller.expenses.length} items",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.hint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Expenses List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.expenses.length,
                  itemBuilder: (_, i) {
                    final expense = controller.expenses[i];
                    return Card(
                      color: theme.colorScheme.surface,
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getColorForExpense(expense),
                          child: Icon(
                            Icons.money_off,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          expense.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (expense.organizationName != null)
                              Text(
                                expense.organizationName!,
                                style: TextStyle(fontSize: 12, color: AppColors.hint),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              expense.formattedDate,
                              style: TextStyle(fontSize: 12, color: AppColors.hint),
                            ),
                          ],
                        ),
                        trailing: Text(
                          "৳${expense.amount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                        onTap: () => _showExpenseActions(expense),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Color _getColorForExpense(ExpenseModel expense) {
    if (expense.organizationId != null) {
      final colors = [
        Colors.purple,
        Colors.blue,
        Colors.orange,
        Colors.green,
        Colors.brown,
        Colors.pink,
        Colors.teal,
        Colors.indigo,
      ];
      return colors[expense.organizationId! % colors.length];
    }
    return AppColors.primary;
  }

  void _showExpenseActions(ExpenseModel expense) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Theme.of(Get.context!).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.info, color: AppColors.primary),
              title: const Text('View Details'),
              onTap: () {
                Get.back();
                _showExpenseDetails(expense);
              },
            ),
            ListTile(
              leading: Icon(Icons.edit, color: AppColors.secondary),
              title: const Text('Edit Expense'),
              onTap: () {
                Get.back();
                _showEditExpenseDialog(expense);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: AppColors.error),
              title: const Text('Delete Expense'),
              onTap: () {
                Get.back();
                _showDeleteDialog(expense);
              },
            ),
            ListTile(
              leading: Icon(Icons.close, color: AppColors.hint),
              title: const Text('Cancel'),
              onTap: () => Get.back(),
            ),
          ],
        ),
      ),
    );
  }

  void _showExpenseDetails(ExpenseModel expense) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Theme.of(Get.context!).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Amount: ৳${expense.amount.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (expense.organizationName != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Organization",
                    style: TextStyle(fontSize: 12, color: AppColors.hint),
                  ),
                  Text(
                    expense.organizationName!,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            Text(
              "Date",
              style: TextStyle(fontSize: 12, color: AppColors.hint),
            ),
            Text(
              expense.formattedDate,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              "ID",
              style: TextStyle(fontSize: 12, color: AppColors.hint),
            ),
            Text(
              expense.id.toString(),
              style: const TextStyle(fontSize: 16, fontFamily: 'monospace'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              "Close",
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditExpenseDialog(ExpenseModel expense) {
    _editingExpense = expense;
    _titleController.text = expense.title;
    _amountController.text = expense.amount.toString();
    
    Get.dialog(
      AlertDialog(
        backgroundColor: Theme.of(Get.context!).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Edit Expense"),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: "Title/Description",
                    hintText: "e.g., Rent, Supplies, Utilities",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Amount",
                    hintText: "e.g., 1000.00",
                    prefixText: "৳ ",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an amount';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid amount';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _editingExpense = null;
              Get.back();
            },
            child: Text(
              "Cancel",
              style: TextStyle(color: AppColors.hint),
            ),
          ),
          Obx(() {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: controller.isLoading.value
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        final title = _titleController.text.trim();
                        final amount = double.parse(_amountController.text.trim());
                        
                        final success = await controller.updateExpense(
                          id: expense.id!,
                          title: title,
                          amount: amount,
                        );
                        
                        if (success) {
                          Get.back(); // Close dialog on success
                          // Clear controllers and editing state
                          _titleController.clear();
                          _amountController.clear();
                          _editingExpense = null;
                        }
                      }
                    },
              child: controller.isLoading.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Update"),
            );
          }),
        ],
      ),
    );
  }

  void _showDeleteDialog(ExpenseModel expense) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Theme.of(Get.context!).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Delete Expense"),
        content: Text("Are you sure you want to delete '${expense.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              "Cancel",
              style: TextStyle(color: AppColors.hint),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Get.back(); // Close dialog first
              final success = await controller.deleteExpense(expense.id!);
              if (success) {
                Get.snackbar(
                  "Success",
                  "Expense deleted successfully",
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseDialog() {
    // Clear controllers and editing state
    _titleController.clear();
    _amountController.clear();
    _editingExpense = null;
    
    Get.dialog(
      AlertDialog(
        backgroundColor: Theme.of(Get.context!).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Add Expense"),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: "Title/Description",
                    hintText: "e.g., Rent, Supplies, Utilities",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Amount",
                    hintText: "e.g., 1000.00",
                    prefixText: "৳ ",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an amount';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid amount';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              "Cancel",
              style: TextStyle(color: AppColors.hint),
            ),
          ),
          Obx(() {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: controller.isLoading.value
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        final title = _titleController.text.trim();
                        final amount = double.parse(_amountController.text.trim());
                        
                        final success = await controller.addExpense(
                          title: title,
                          amount: amount,
                        );
                        
                        if (success) {
                          Get.back(); // Close dialog on success
                          // Clear controllers
                          _titleController.clear();
                          _amountController.clear();
                        }
                      }
                    },
              child: controller.isLoading.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Save"),
            );
          }),
        ],
      ),
    );
  }
}