// lib/features/admin/model/withdraw_model.dart
class WithdrawModel {
  final int id;
  final double amount;
  final String withdrawType;
  final String? note;
  final DateTime createdAt;
  final int? user;
  final int? organization;
  final int? employee;

  WithdrawModel({
    required this.id,
    required this.amount,
    required this.withdrawType,
    this.note,
    required this.createdAt,
    this.user,
    this.organization,
    this.employee,
  });

  factory WithdrawModel.fromJson(Map<String, dynamic> json) {
    return WithdrawModel(
      id: json['id'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      withdrawType: json['withdraw_type'],
      note: json['note'],
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'],
      organization: json['organization'],
      employee: json['employee'],
    );
  }
}
