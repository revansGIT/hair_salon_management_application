// lib/features/admin/controller/report_controller.dart

import 'dart:convert';
import 'package:get/get.dart';
import 'package:hairsaloon/features/admin/model/report_model.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';

class ReportController extends GetxController {
  final AdminApiService api;
  final OrganizationController organizationController;

  ReportController(this.api, this.organizationController);

  RxList<ReportModel> dailyReports = <ReportModel>[].obs;
  RxList<ReportModel> weeklyReports = <ReportModel>[].obs;
  RxList<ReportModel> monthlyReports = <ReportModel>[].obs;

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllReports();
  }

  Future<void> fetchAllReports() async {
    isLoading.value = true;
    try {
      final res = await api.get('/report/reports/');
      
      if (res.statusCode != 200) {
        print("Fetch reports failed with status: ${res.statusCode}");
        return;
      }

      final list = jsonDecode(res.body) as List;

      dailyReports.value = list
          .where((e) => e["report_type"] == "daily")
          .map((e) => ReportModel.fromJson(e))
          .toList();

      weeklyReports.value = list
          .where((e) => e["report_type"] == "weekly")
          .map((e) => ReportModel.fromJson(e))
          .toList();

      monthlyReports.value = list
          .where((e) => e["report_type"] == "monthly")
          .map((e) => ReportModel.fromJson(e))
          .toList();
    } catch (e) {
      print("Error fetching reports: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // In ReportController.addReport() - Updated payload
  // Update ReportController.addReport for employees
  Future<void> addReport(ReportModel report) async {
    try {
      final auth = Get.find<AuthStorage>();
      final Map<String, dynamic> payload = report.toJson();
      
      // CHECK: If user is employee, don't send organization field
      if (auth.isEmployee) {
        print('DEBUG: Employee detected, skipping organization field for report');
        // For employees, backend should determine organization from employee ID
      } else {
        // For admin/owner, include organization
        final orgId = organizationController.selectedOrganization.value?.id;
        if (orgId == null) {
          print("ERROR: No organization selected");
          throw Exception("Report failed. No active organization selected.");
        }
        payload['organization'] = orgId;
      }

      print("Attempting to post report: $payload"); 
      
      final res = await api.post('/report/reports/', payload);

      print("Report POST response status: ${res.statusCode}");
      print("Report POST response body: ${res.body}");

      if (res.statusCode == 201) {
        await fetchAllReports(); 
        Get.snackbar("Success", "Report saved successfully!");
      } else {
        String errorDetail = 'Unknown Error';
        try {
          if (res.body.isNotEmpty) {
            final errorResponse = jsonDecode(res.body);
            errorDetail = errorResponse['detail'] ?? 
                        errorResponse['error'] ?? 
                        errorResponse.toString();
          }
        } catch (e) {
          errorDetail = 'Could not parse error response';
        }
        
        print("API Error Details: $errorDetail");
        
        throw Exception("Report post failed with status ${res.statusCode}. Detail: $errorDetail");
      }
    } catch (e) {
      print("Add report error: $e");
      rethrow; 
    }
  }
}