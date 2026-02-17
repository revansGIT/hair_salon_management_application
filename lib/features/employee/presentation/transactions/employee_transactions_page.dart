// lib/features/employee/presentation/transactions/employee_transactions_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/employee/controller/employee_transaction_controller.dart';

class EmployeeTransactionsPage extends StatelessWidget {
  const EmployeeTransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller locally since it's specific to this page
    final controller = Get.put(EmployeeTransactionController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Transactions"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchMyTransactions(),
          )
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.myTransactions.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text("No transactions found", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        // Calculate Employee's Total Earnings from the list
        final totalEarnings = controller.myTransactions.fold(0.0, 
          (sum, t) => sum + (t.employeeShare ?? 0.0)
        );

        return Column(
          children: [
            // Earnings Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppColors.primary.withValues(alpha: 0.1),
              child: Column(
                children: [
                  const Text("Total Earnings", style: TextStyle(fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    "${totalEarnings.toStringAsFixed(2)} BDT",
                    style: TextStyle(
                      fontSize: 24, 
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary
                    ),
                  ),
                ],
              ),
            ),

            // List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: controller.myTransactions.length,
                itemBuilder: (context, index) {
                  final t = controller.myTransactions[index];
                  final isRevenue = t.type.contains('revenue') || t.employeeShare != null;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('MMM dd, yyyy').format(t.date),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                DateFormat('hh:mm a').format(t.date),
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Total Amount", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  Text(
                                    "${t.amount.toStringAsFixed(2)} BDT",
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green.withValues(alpha: 0.3))
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text("My Share", style: TextStyle(fontSize: 10, color: Colors.green)),
                                    Text(
                                      "+ ${(t.employeeShare ?? 0).toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                        fontSize: 16
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (t.serviceIds != null && t.serviceIds!.isNotEmpty) ...[
                             const SizedBox(height: 8),
                             Text(
                               "Services ID: ${t.serviceIds!.join(", ")}",
                               style: const TextStyle(fontSize: 12, color: Colors.grey),
                             )
                          ]
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}