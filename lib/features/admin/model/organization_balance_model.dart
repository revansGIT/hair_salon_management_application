class OrganizationBalanceModel {
  final int? id;
  final double totalIncome;
  final double totalExpense;
  final double totalWithdrawn;
  final int organization;
  final double currentBalance;
  final DateTime? createdAt;

  OrganizationBalanceModel({
    this.id,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalWithdrawn,
    required this.organization,
    required this.currentBalance,
    this.createdAt,
  });

  factory OrganizationBalanceModel.fromJson(Map<String, dynamic> json) {
    return OrganizationBalanceModel(
      id: json["id"],
      totalIncome: double.tryParse(json["total_income"]?.toString() ?? "0") ?? 0,
      totalExpense:
          double.tryParse(json["total_expense"]?.toString() ?? "0") ?? 0,
      totalWithdrawn:
          double.tryParse(json["total_withdrawn"]?.toString() ?? "0") ?? 0,
      organization: json["organization"],
      currentBalance:
          double.tryParse(json["current_balance"]?.toString() ?? "0") ?? 0,
      createdAt: json["created_at"] != null
          ? DateTime.tryParse(json["created_at"])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "total_income": totalIncome.toStringAsFixed(2),
        "total_expense": totalExpense.toStringAsFixed(2),
        "total_withdrawn": totalWithdrawn.toStringAsFixed(2),
        "organization": organization,
      };
}
