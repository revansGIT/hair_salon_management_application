// lib/features/admin/model/subscription_package_model.dart
class SubscriptionPackageModel {
  final int? id;
  final String name;
  final double price;
  final int? durationDays;
  final int? maxEmployees;
  final int? maxAdmin;
  final String? description;

  String get duration => durationDays != null ? "$durationDays days" : "N/A";

  SubscriptionPackageModel({
    this.id,
    required this.name,
    required this.price,
    this.durationDays,
    this.maxEmployees,
    this.maxAdmin,
    this.description,
  });

  factory SubscriptionPackageModel.fromJson(Map<String, dynamic> json) {
    // Handle cases where data might come directly or inside 'package_detail'
    final data = json['package_detail'] ?? json;

    return SubscriptionPackageModel(
      id: data['id'],
      name: data['name'] ?? 'Unnamed Plan',
      price: double.tryParse('${data['price'] ?? 0}') ?? 0.0,
      durationDays: data['duration_days'],
      maxEmployees: data['max_employees'],
      maxAdmin: data['max_admin'],
      description: data['description'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'duration_days': durationDays,
        'max_employees': maxEmployees,
        'max_admin': maxAdmin,
        'description': description,
      };
}
