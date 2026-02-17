// lib/features/admin/model/customer_model.dart

class CustomerModel {
  final int id;
  final String name;
  final int organization;
  final String phone;
  final int points;

  CustomerModel({
    required this.id,
    required this.name,
    required this.organization,
    required this.phone,
    required this.points,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      organization: json['organization'] is int
          ? json['organization']
          : int.tryParse(json['organization']?.toString() ?? '') ?? 0,
      phone: json['phone']?.toString() ?? '',
      points: json['points'] is int
          ? json['points']
          : int.tryParse(json['points']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != 0) 'id': id,
      'name': name,
      'organization': organization,
      'phone': phone,
      'points': points,
    };
  }

  CustomerModel copyWith({
    int? id,
    String? name,
    int? organization,
    String? phone,
    int? points,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      organization: organization ?? this.organization,
      phone: phone ?? this.phone,
      points: points ?? this.points,
    );
  }
}
