// lib/features/admin/model/transaction_model.dart
class TransactionModel {
  final int? id;
  final String type;
  final double amount;
  final DateTime date;
  final int employee;
  final String? details;
  final List<int>? serviceIds;
  final int? customerId;
  
  // Added fields for shares
  final double? employeeShare;
  final double? organizationShare;

  TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.employee,
    this.details,
    this.serviceIds,
    this.customerId,
    this.employeeShare,
    this.organizationShare,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      type: json['type'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      employee: json['employee'] is int 
          ? json['employee'] 
          : int.tryParse(json['employee']?.toString() ?? '0') ?? 0,
      details: json['details'] ?? '',
      serviceIds: json['service'] != null 
          ? List<int>.from(json['service']) 
          : null,
      customerId: json['customer'],
      // Map the shares from API
      employeeShare: double.tryParse(json['employee_share']?.toString() ?? '0'),
      organizationShare: double.tryParse(json['organization_share']?.toString() ?? '0'),
    );
  }

  Map<String, dynamic> toJson() => {
    "amount": amount.toStringAsFixed(2),
    "service": serviceIds ?? [],
    "customer": customerId ?? 1,
    // Note: We do NOT send employee, organization, or shares to backend
  };
}