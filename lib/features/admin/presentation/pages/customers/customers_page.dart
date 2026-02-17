// lib/features/admin/presentation/pages/customer/customers_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/customer_controller.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final CustomerController c = Get.find<CustomerController>();
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    c.fetchCustomers();
  }

  List filtered() {
    final text = search.text.trim().toLowerCase();
    if (text.isEmpty) return c.customers;

    return c.customers.where((x) {
      return x.name.toLowerCase().contains(text) ||
          x.phone.toLowerCase().contains(text);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Customers",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        onPressed: () => showAddDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Box
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: "Search by name or phone",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: Obx(() {
                if (c.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final list = filtered();

                if (list.isEmpty) {
                  return const Center(child: Text("No customers found."));
                }

                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final customer = list[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text("Phone: ${customer.phone}"),
                                Text("Points: ${customer.points}"),
                              ],
                            ),
                          ),
                          PopupMenuButton(
                            onSelected: (v) {
                              if (v == "edit") showEditDialog(customer);
                              if (v == "delete") showDeleteDialog(customer);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: "edit",
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 20),
                                    SizedBox(width: 8),
                                    Text("Edit"),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: "delete",
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 20),
                                    SizedBox(width: 8),
                                    Text("Delete"),
                                  ],
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                );
              }),
            )
          ],
        ),
      ),
    );
  }

  // ---------------------------
  // Add Customer Dialog
  // ---------------------------

  void showAddDialog() {
    final name = TextEditingController();
    final phone = TextEditingController();
    int? orgId = null;

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Add Customer",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                const SizedBox(height: 16),

                textField(name, "Name"),
                const SizedBox(height: 12),
                textField(phone, "Phone"),
                const SizedBox(height: 12),

                dropdownOrganizations((v) => orgId = v),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () async {
                        if (name.text.isEmpty || phone.text.isEmpty || orgId == null) return;

                        await c.createCustomer(
                          name: name.text.trim(),
                          phone: phone.text.trim(),
                          organization: orgId!,
                          points: 0,
                        );

                        Get.back();
                      },
                      child: const Text("Save", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------
  // Edit Customer Dialog
  // ---------------------------

  void showEditDialog(customer) {
    final name = TextEditingController(text: customer.name);
    final phone = TextEditingController(text: customer.phone);
    int orgId = customer.organization;
    int points = customer.points;

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Edit Customer",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                const SizedBox(height: 16),

                textField(name, "Name"),
                const SizedBox(height: 12),
                textField(phone, "Phone"),
                const SizedBox(height: 12),

                dropdownOrganizations((v) => orgId = v, selected: orgId),
                const SizedBox(height: 12),

                Row(
                  children: [
                    const Text("Points: "),
                    const SizedBox(width: 6),
                    Text(points.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        setState(() => points += 1);
                      },
                      icon: const Icon(Icons.add_circle),
                    ),
                    IconButton(
                      onPressed: () {
                        if (points > 0) setState(() => points -= 1);
                      },
                      icon: const Icon(Icons.remove_circle),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: () async {
                        await c.updateCustomer(
                          id: customer.id,
                          name: name.text.trim(),
                          phone: phone.text.trim(),
                          organization: orgId,
                          points: points,
                        );
                        Get.back();
                      },
                      child: const Text("Save", style: TextStyle(color: Colors.white)),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------
  // Delete Dialog
  // ---------------------------

  void showDeleteDialog(customer) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Delete Customer"),
          content: Text("Remove ${customer.name}?"),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () async {
                await c.deleteCustomer(customer.id);
                Get.back();
              },
              child: const Text("Delete", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------
  // Widgets
  // ---------------------------

  Widget textField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget dropdownOrganizations(Function(int) onChanged, {int? selected}) {
    final orgs = Get.find<OrganizationController>().organizations;

    return Obx(() {
      return DropdownButtonFormField<int>(
        value: selected,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          labelText: "Organization",
        ),
        items: orgs
            .map((e) => DropdownMenuItem(
                  value: e.id,
                  child: Text(e.name ?? "No name"),
                ))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      );
    });
  }
}
