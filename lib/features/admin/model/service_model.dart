// lib/features/admin/model/service_model.dart

class ServiceModel {
  final int? id;
  final String? name;
  final String? description;
  final double? price;

  ServiceModel({
    this.id,
    this.name,
    this.description,
    this.price,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    double parsedPrice = 0.0;

    final priceVal = json['price'];
    if (priceVal != null) {
      if (priceVal is String) {
        parsedPrice = double.tryParse(priceVal) ?? 0.0;
      } else if (priceVal is num) {
        parsedPrice = priceVal.toDouble();
      }
    }

    return ServiceModel(
      id: json['id'],
      name: json['name'] ?? 'Unnamed Service',
      description: json['description'] ?? '',
      price: parsedPrice,
    );
  }

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (price != null) 'price': price,
      };

  ServiceModel copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
    );
  }
}
