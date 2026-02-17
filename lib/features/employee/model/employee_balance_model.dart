class EmployeeBalanceModel {
  final int? id;
  final double totalEarned;
  final double totalWithdrawn;
  final double totalExpense;
  final int employee;
  final double currentBalance;
  final DateTime? createdAt;

  EmployeeBalanceModel({
    this.id,
    required this.totalEarned,
    required this.totalWithdrawn,
    required this.totalExpense,
    required this.employee,
    required this.currentBalance,
    this.createdAt,
  });

  factory EmployeeBalanceModel.fromJson(Map<String, dynamic> json) {
    return EmployeeBalanceModel(
      id: json["id"],
      totalEarned: double.tryParse(json["total_earned"]?.toString() ?? "0") ?? 0,
      totalWithdrawn: double.tryParse(json["total_withdrawn"]?.toString() ?? "0") ?? 0,
      totalExpense: double.tryParse(json["total_expense"]?.toString() ?? "0") ?? 0,
      employee: json["employee"],
      currentBalance: double.tryParse(json["current_balance"]?.toString() ?? "0") ?? 0,
      createdAt: json["created_at"] != null
          ? DateTime.tryParse(json["created_at"])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "total_earned": totalEarned.toStringAsFixed(2),
        "total_withdrawn": totalWithdrawn.toStringAsFixed(2),
        "total_expense": totalExpense.toStringAsFixed(2),
        "employee": employee,
      };
}
