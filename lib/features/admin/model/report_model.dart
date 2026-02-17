// lib/features/admin/model/report_model.dart
class ReportModel {
  final String reportType;
  final int totalServices;
  final String totalAmount;
  final int employee;
  final String? dateGenerated; // Make it nullable since it's readonly

  ReportModel({
    required this.reportType,
    required this.totalServices,
    required this.totalAmount,
    required this.employee,
    this.dateGenerated, // Make it optional in constructor
  });

  // Factory constructor for fromJson (when fetching reports)
  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      reportType: json['report_type'] as String,
      totalServices: json['total_services'] as int,
      totalAmount: json['total_amount'] as String,
      employee: json['employee'] as int,
      dateGenerated: json['date_generated'] as String?, // Now nullable
    );
  }

  // toJson method (used when posting the report) - REMOVE date_generated
  Map<String, dynamic> toJson() {
    return {
      "report_type": reportType,
      "total_services": totalServices,
      "total_amount": totalAmount,
      // "employee": employee,
      // REMOVED: "date_generated": dateGenerated, // API generates this automatically
    };
  }
}