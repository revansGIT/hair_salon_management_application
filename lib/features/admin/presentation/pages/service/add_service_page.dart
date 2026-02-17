// lib/features/admin/presentation/pages/service/add_service_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/service_controller.dart';
import 'package:hairsaloon/features/admin/model/service_model.dart';

class AddServicePage extends StatefulWidget {
  final ServiceModel? service;
  const AddServicePage({super.key, this.service});

  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage> {
  final controller = Get.find<ServiceController>();
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final priceCtrl = TextEditingController();

  bool get isEdit => widget.service != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      nameCtrl.text = widget.service?.name ?? '';
      descriptionCtrl.text = widget.service?.description ?? '';
      priceCtrl.text = widget.service?.price?.toStringAsFixed(2) ?? '';
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    descriptionCtrl.dispose();
    priceCtrl.dispose();
    super.dispose();
  }

  // Beautiful input field
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller,
              validator: validator,
              keyboardType: inputType,
              maxLines: maxLines,
              decoration: InputDecoration(
                hintText: "Enter $label",
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Header card
  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.secondary.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              isEdit ? Icons.edit_outlined : Icons.add_circle_outline,
              color: AppColors.primary,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? 'Edit Service' : 'Add New Service',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isEdit 
                      ? 'Update your service details'
                      : 'Create a new service for your business',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Action button
  Widget _buildActionButton() {
    return Obx(() => SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        onPressed: controller.isLoading.value ? null : _saveService,
        child: controller.isLoading.value
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                isEdit ? "Update Service" : "Add Service",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    ));
  }

  void _saveService() async {
    if (!_formKey.currentState!.validate()) return;
    
    final name = nameCtrl.text.trim();
    final description = descriptionCtrl.text.trim();
    final price = double.tryParse(priceCtrl.text) ?? 0.0;

    if (price <= 0) {
      Get.snackbar(
        "Invalid Price",
        "Please enter a valid price greater than 0",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        colorText: Colors.white,
      );
      return;
    }

    // FIX: Don't assign void methods to variables
    if (isEdit) {
      final updated = widget.service!.copyWith(
        name: name,
        description: description,
        price: price,
      );
      await controller.updateService(updated);
    } else {
      await controller.addService(
        name: name,
        description: description,
        price: price,
      );
    }

    // The success/failure is handled by the controller methods themselves
    // through snackbars, so we don't need to check success here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEdit ? "Edit Service" : "Add Service",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        elevation: 2,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 24),

              _buildInputField(
                controller: nameCtrl,
                label: "Service Name",
                icon: Icons.work_outline,
                validator: (v) =>
                    v == null || v.isEmpty ? "Please enter service name" : null,
              ),
              const SizedBox(height: 16),

              _buildInputField(
                controller: descriptionCtrl,
                label: "Description",
                icon: Icons.description,
                validator: (v) =>
                    v == null || v.isEmpty ? "Please enter description" : null,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              _buildInputField(
                controller: priceCtrl,
                label: "Price",
                icon: Icons.attach_money,
                inputType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) =>
                    v == null || v.isEmpty ? "Please enter price" : null,
              ),
              const SizedBox(height: 30),

              _buildActionButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}