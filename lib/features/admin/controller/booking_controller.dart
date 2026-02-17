// // lib/features/admin/controller/booking_controller.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hairsaloon/features/admin/controller/report_controller.dart';
// import 'package:hairsaloon/features/admin/controller/transaction_controller.dart';
// import 'package:hairsaloon/features/admin/controller/employee_controller.dart';
// import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
// import 'package:hairsaloon/features/admin/model/booking_model.dart';
// import 'package:hairsaloon/features/admin/model/report_model.dart';
// import 'package:hairsaloon/features/admin/model/transaction_model.dart';
// import 'package:hairsaloon/features/admin/model/service_model.dart';
// import 'package:hairsaloon/features/auth/storage/auth_storage.dart';

// class BookingController extends GetxController {
//   RxBool isSaving = false.obs;
  
//   RxList<ServiceModel> selectedServices = <ServiceModel>[].obs;
//   Rx<DateTime?> bookingDate = Rx<DateTime?>(null);
//   RxDouble finalPrice = 0.0.obs;

//   RxList<BookingModel> savedBookings = <BookingModel>[].obs;

//   void startBookingWithService(ServiceModel s) {
//     selectedServices.clear();
//     selectedServices.add(s);
//     calculateTotal();
//   }

//   void toggleService(ServiceModel s) {
//     final existingIndex = selectedServices.indexWhere((existing) => existing.id == s.id);

//     if (existingIndex != -1) {
//       selectedServices.removeAt(existingIndex);
//     } else {
//       selectedServices.add(s);
//     }
//     calculateTotal();
//   }

//   void calculateTotal() {
//     finalPrice.value = selectedServices.fold(
//       0.0,
//       (sum, s) => sum + (s.price ?? 0.0),
//     );
//   }

//   Future<void> saveBooking({
//     required String name,
//     required String phone,
//     required DateTime? date,
//     required double finalPrice,
//     required int? organizationId,
//     required int employeeId, // NEW: Required employee ID parameter
//   }) async {
//     if (isSaving.value) return;

//     if (organizationId == null || organizationId == 0) {
//       Get.snackbar("Error", "Organization ID is missing.");
//       return;
//     }
    
//     if (employeeId == 0) {
//       Get.snackbar("Error", "Employee ID is missing.");
//       return;
//     }
    
//     if (name.isEmpty || phone.isEmpty || date == null) {
//       Get.snackbar("Error", "Please fill all required fields");
//       return;
//     }

//     isSaving.value = true;

//     final employeeController = Get.find<EmployeeController>();
//     final reportController = Get.find<ReportController>();
//     final transactionController = Get.find<TransactionController>();
//     final organizationController = Get.find<OrganizationController>();

//     // Verify employee exists in the organization
//     final employee = employeeController.employees
//         .firstWhereOrNull((e) => e.id == employeeId && e.organization == organizationId);

//     if (employee == null) {
//       Get.snackbar(
//         "Employee Error", 
//         "Selected employee not found in this organization.",
//         backgroundColor: Colors.red, 
//         colorText: Colors.white
//       );
//       isSaving.value = false;
//       return;
//     }

//     print("DEBUG: Using employee ID: $employeeId (${employee.name}) for booking");

//     // Set organization context
//     final orgModel = organizationController.organizations
//         .firstWhereOrNull((o) => o.id == organizationId);
    
//     if (orgModel == null) {
//       Get.snackbar("Error", "Failed to retrieve organization context.");
//       isSaving.value = false;
//       return;
//     }
    
//     organizationController.setSelectedOrganization(orgModel);

//     // Calculate revenue share
//     double percent = double.tryParse(employee.percentageShare ?? "0") ?? 0.0;
//     double employeeRevenue = (finalPrice * percent) / 100;
//     double companyRevenue = finalPrice - employeeRevenue;

//     // Prepare API data
//     final List<int> serviceIds = selectedServices
//         .map((s) => s.id ?? 0)
//         .where((id) => id > 0)
//         .toList();
        
//     if (serviceIds.isEmpty) {
//       Get.snackbar("Error", "No valid services selected. Cannot save booking.");
//       isSaving.value = false; 
//       return;
//     }

//     // Create booking locally
//     final service = selectedServices.first;
//     final booking = BookingModel(
//       id: null,
//       employeeId: employeeId,
//       serviceId: service.id ?? 0,
//       customerName: name,
//       phone: phone,
//       date: date,
//       serviceName: service.name ?? "",
//       price: finalPrice,
//     );
//     savedBookings.add(booking);

//     try {
//       // 1. SAVE DAILY REPORT (with valid employee ID)
//       await reportController.addReport(
//         ReportModel(
//           reportType: "daily",
//           totalServices: selectedServices.length,
//           totalAmount: finalPrice.toStringAsFixed(2),
//           employee: employeeId, // Use selected employee ID
//         ),
//       );

//       // Use a default customer ID or create a temporary customer
//       final int customerId = 1;

//       // 2. CREATE EMPLOYEE REVENUE TRANSACTION
//       await transactionController.addTransaction(
//         TransactionModel(
//           type: "employee_revenue",
//           amount: employeeRevenue,
//           employee: employeeId,
//           date: DateTime.now(),
//           details: "Revenue share from booking for $name",
//           serviceIds: serviceIds, 
//           customerId: customerId, // ✅ Add customer ID
//         ),
//       );

//       // 3. CREATE COMPANY REVENUE TRANSACTION
//       await transactionController.addTransaction(
//         TransactionModel(
//           type: "company_revenue",
//           amount: companyRevenue,
//           employee: employeeId,
//           date: DateTime.now(),
//           details: "Company earnings from booking for $name",
//           serviceIds: serviceIds, 
//           customerId: customerId, // ✅ Add customer ID
//         ),
//       );

//       // SUCCESS CLEANUP
//       selectedServices.clear();
//       this.finalPrice.value = 0.0;

//       Get.back();
//       Get.snackbar("Success", "Booking + Transactions + Report saved.");

//     } catch (e) {
//       print("Booking failed due to error: $e");
//       Get.snackbar("Error", "Booking failed. ${e.toString()}");
//     } finally {
//       isSaving.value = false;
//     }
//   }
// }