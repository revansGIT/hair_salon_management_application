// lib/features/admin/model/organization_model.dart
class OrganizationModel {
  final int? id;
  final int? owner;
  final String? name;
  final String? address;
  final String? phone;
  final String? createdAt;
  final String? subscriptionSummary;

  OrganizationModel({
    this.id,
    this.owner,
    this.name,
    this.address,
    this.phone,
    this.createdAt,
    this.subscriptionSummary,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      id: json['id'],
      owner: json['owner'],
      name: json['name'],
      address: json['address'],
      phone: json['phone'],
      createdAt: json['created_at']?.toString(),
      subscriptionSummary: json['subscription_summary']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (address != null) 'address': address,
        if (phone != null) 'phone': phone,
        if (subscriptionSummary != null)
          'subscription_summary': subscriptionSummary,
      };

  OrganizationModel copyWith({
    int? id,
    int? owner,
    String? name,
    String? address,
    String? phone,
    String? createdAt,
    String? subscriptionSummary,
  }) {
    return OrganizationModel(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      subscriptionSummary: subscriptionSummary ?? this.subscriptionSummary,
    );
  }
}
