// lib/features/employee/presentation/booking/employee_booking_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/model/service_model.dart';
import 'package:hairsaloon/features/employee/controller/employee_booking_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import 'package:hairsaloon/features/employee/model/employee_service_model.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';

class EmployeeBookingPage extends StatefulWidget {
  const EmployeeBookingPage({super.key});

  @override
  State<EmployeeBookingPage> createState() => _EmployeeBookingPageState();
}

class _EmployeeBookingPageState extends State<EmployeeBookingPage> {
  final EmployeeBookingController controller = Get.find<EmployeeBookingController>();
  final EmployeeServiceController serviceController = Get.find<EmployeeServiceController>();

  final TextEditingController customerNameCtrl = TextEditingController();
  final TextEditingController customerPhoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    // Clear form on init to start fresh
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print('DEBUG: Initializing booking page');
      
      // Clear any existing selections
      controller.clearForm();
      
      // Check for passed service argument
      _handleArguments();
      
      // Fetch services
      print('DEBUG: Fetching services...');
      await serviceController.fetchEmployeeServices();
      
      // Check arguments again after services are loaded
      _handleArguments();
    });
  }

  void _handleArguments() {
    try {
      final dynamic args = Get.arguments;
      if (args != null && args is EmployeeServiceModel) {
        print('DEBUG: Pre-selecting service: ${args.serviceName}');
        
        // Convert to ServiceModel
        final serviceModel = ServiceModel(
          id: args.id,
          name: args.serviceName,
          description: args.serviceDescription,
          price: double.tryParse(args.servicePrice ?? '0') ?? 0.0,
        );
        
        // Select the service
        if (!controller.isServiceSelected(serviceModel)) {
          controller.toggleService(serviceModel);
        }
      }
    } catch (e) {
      print('DEBUG: Error handling arguments: $e');
    }
  }

  @override
  void dispose() {
    customerNameCtrl.dispose();
    customerPhoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text("New Booking", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 2,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (serviceController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Info ---
              _buildInfoCard(),
              const SizedBox(height: 20),

              // --- Customer Inputs ---
              _buildSectionTitle("Customer Details"),
              const SizedBox(height: 10),
              _buildTextField("Customer Name", customerNameCtrl, Icons.person,
                capitalization: TextCapitalization.words),

              const SizedBox(height: 12),
              _buildTextField("Phone Number", customerPhoneCtrl, Icons.phone, type: TextInputType.phone),
              
              const SizedBox(height: 20),

              // --- Date & Time ---
              _buildSectionTitle("Date & Time"),
              const SizedBox(height: 10),
              _buildDatePicker(context),

              const SizedBox(height: 20),

              // --- Services ---
              _buildSectionTitle("Select Services"),
              const SizedBox(height: 10),
              _buildServiceList(),

              const SizedBox(height: 20),

              // --- Summary & Price ---
              _buildSectionTitle("Booking Summary"),
              const SizedBox(height: 10),
              _buildSelectedServices(),
              const SizedBox(height: 12),
              _buildPriceCard(),

              const SizedBox(height: 30),

              // --- Submit Button ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: controller.isSaving ? null : _submitBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  child: controller.isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Create Booking", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Icon(Icons.work, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Employee Booking", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Obx(() {
                  final count = controller.selectedServices.length;
                  return Text(
                    count == 1 ? "1 service selected" : "$count services selected",
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        final now = DateTime.now();
        if (date != null) {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
          );

          if (time != null) {
            final selectedDateTime = DateTime(
              date.year, date.month, date.day, time.hour, time.minute);

            if (selectedDateTime.isBefore(now)) {
              Get.snackbar(
                "Invalid Time",
                "You cannot select a past time.",
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            controller.bookingDate = selectedDateTime;
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppColors.primary),
            const SizedBox(width: 12),
            Obx(() => Text(
              controller.bookingDate == null
                  ? "Select Date & Time"
                  : DateFormat('MMM dd, yyyy • hh:mm a').format(controller.bookingDate!),
              style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceList() {
    if (serviceController.myServices.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange.shade600, size: 40),
            const SizedBox(height: 10),
            const Text(
              "No services available",
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              "Add services to your profile first",
              style: TextStyle(color: Colors.orange.shade700, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Column(
      children: serviceController.myServices.map((employeeService) {
        // Map EmployeeServiceModel to ServiceModel for the controller
        final serviceModel = ServiceModel(
          id: employeeService.id,
          name: employeeService.serviceName ?? "Unknown Service",
          description: employeeService.serviceDescription,
          price: double.tryParse(employeeService.servicePrice ?? "0") ?? 0.0,
        );

        return Obx(() {
          final isSelected = controller.isServiceSelected(serviceModel);

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: isSelected ? 2 : 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: isSelected ? 2 : 0,
              ),
            ),
            child: InkWell(
              onTap: () => controller.toggleService(serviceModel),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (_) => controller.toggleService(serviceModel),
                      activeColor: AppColors.primary,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            serviceModel.name ?? "Unknown Service",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: isSelected ? AppColors.primary : Colors.black,
                            ),
                          ),
                          if (employeeService.serviceDescription != null && 
                              employeeService.serviceDescription!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                employeeService.serviceDescription!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "৳${serviceModel.price?.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isSelected ? AppColors.primary : Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      }).toList(),
    );
  }

  Widget _buildSelectedServices() {
    return Obx(() {
      if (controller.selectedServices.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "No services selected",
            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        );
      }
      
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Selected Services (${controller.selectedServices.length})",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.selectedServices.map((service) => Chip(
                label: Text(service.name ?? "Unknown"),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () => controller.toggleService(service),
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                labelStyle: const TextStyle(fontSize: 13),
              )).toList(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPriceCard() {
    return Obx(() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Total Price",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              SizedBox(height: 4),
              Text(
                "Includes all selected services",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          Text(
            "৳${controller.finalPrice.toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildTextField(String label, TextEditingController ctrl, IconData icon,
    {TextInputType type = TextInputType.text,
     TextCapitalization capitalization = TextCapitalization.none}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      textCapitalization: capitalization,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Future<void> _submitBooking() async {
    // Validate inputs
    if (customerNameCtrl.text.isEmpty) {
      Get.snackbar(
        "Missing Information",
        "Please enter customer name",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (customerPhoneCtrl.text.isEmpty) {
      Get.snackbar(
        "Missing Information",
        "Please enter customer phone number",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (controller.bookingDate == null) {
      Get.snackbar(
        "Missing Information",
        "Please select a date and time",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (controller.selectedServices.isEmpty) {
      Get.snackbar(
        "No Services Selected",
        "Please select at least one service",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    print('🎯 Creating booking...');
    
    // Use the simple createBooking method
    final success = await controller.createBooking(
      customerName: customerNameCtrl.text,
      phone: customerPhoneCtrl.text,
      date: controller.bookingDate,
    );

    if (success) {
      customerNameCtrl.clear();
      customerPhoneCtrl.clear();
    }
  }
}