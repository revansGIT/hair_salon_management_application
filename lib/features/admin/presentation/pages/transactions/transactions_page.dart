// lib/features/admin/presentation/pages/transactions/transactions_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/transaction_controller.dart';

class AdminTransactionsPage extends StatelessWidget {
  const AdminTransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TransactionController(Get.find()));

    return Scaffold(
      appBar: AppBar(
        title: const Text("All Transactions"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchTransactions(),
          ),
        ],
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.transactions.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text("No transactions found",
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        // SUM TOTAL ORGANIZATION EARNINGS
        final totalOrgRevenue = controller.transactions.fold(
          0.0,
          (sum, t) => sum + (t.organizationShare ?? 0.0),
        );

        return Column(
          children: [
            // Summary Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppColors.secondary.withOpacity(0.15),
              child: Column(
                children: [
                  const Text("Total Organization Revenue",
                      style: TextStyle(fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    "${totalOrgRevenue.toStringAsFixed(2)} BDT",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),

            // Transaction List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: controller.transactions.length,
                itemBuilder: (context, index) {
                  final t = controller.transactions[index];

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // DATE HEADER
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('MMM dd, yyyy').format(t.date),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                DateFormat('hh:mm a').format(t.date),
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),

                          const Divider(),

                          // AMOUNT + ORG SHARE
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Total Amount",
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                  Text(
                                    "${t.amount.toStringAsFixed(2)} BDT",
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppColors.primary.withOpacity(0.3)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text("Org Share",
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.primary)),
                                    Text(
                                      "+ ${(t.organizationShare ?? 0).toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // DETAILS ROWS
                          Text("Employee ID: ${t.employee}",
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                          if (t.customerId != null)
                            Text("Customer ID: ${t.customerId}",
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          Text("Type: ${t.type}",
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),

                          if (t.serviceIds != null &&
                              t.serviceIds!.isNotEmpty)
                            Text("Service IDs: ${t.serviceIds!.join(", ")}",
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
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
