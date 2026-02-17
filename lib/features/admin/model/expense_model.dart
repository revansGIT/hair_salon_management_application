// lib/features/admin/model/expense_model.dart
class ExpenseModel {
  final int? id;
  final String title;  // Required by API
  final double amount; // Required by API
  final DateTime? createdAt;
  final int? organizationId;
  final String? organizationName;

  ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    this.createdAt,
    this.organizationId,
    this.organizationName,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    // Parse amount safely
    double parseAmount(dynamic value) {
      if (value == null) return 0.0;
      if (value is int) return value.toDouble();
      if (value is double) return value;
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Parse date safely
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return ExpenseModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      title: json['title']?.toString() ?? 'Untitled Expense', // Default value
      amount: parseAmount(json['amount']),
      createdAt: parseDate(json['created_at']),
      organizationId: json['organization'] is int ? json['organization'] : int.tryParse(json['organization']?.toString() ?? ''),
      organizationName: json['organization_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'amount': amount.toString(), // API expects string decimal
      };

  // Helper getter for display
  String get formattedDate {
    if (createdAt == null) return 'No date';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }
}