// Employee service model (matches API)
// lib/features/employee/model/employee_service_model.dart
class EmployeeServiceModel {
  final int? id;
  final int? service; // original service id reference
  final String? serviceName;
  final String? servicePrice;
  final String? serviceDescription;
  final String? organizationName;
  final int? employee;

  EmployeeServiceModel({
    this.id,
    this.service,
    this.serviceName,
    this.servicePrice,
    this.serviceDescription,
    this.organizationName,
    this.employee,
  });

  factory EmployeeServiceModel.fromJson(Map<String, dynamic> json) {
    return EmployeeServiceModel(
      id: json['id'] as int?,
      service: json['service'] as int?,
      serviceName: json['service_name'] as String?,
      servicePrice: json['service_price']?.toString(),
      serviceDescription: json['service_description'] as String?,
      organizationName: json['organization_name'] as String?,
      employee: json['employee'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service': service,
      'service_name': serviceName,
      'service_price': servicePrice,
      'service_description': serviceDescription,
      // organization_name & employee are usually set by backend
    };
  }

  /// Helper to convert to admin ServiceModel for booking reuse
  /// (imports ServiceModel where used)
  T toServiceModel<T>(T Function({
    int? id,
    String? name,
    String? description,
    double? price,
    int? organization,
  }) ctor) {
    double? parsedPrice;
    try {
      parsedPrice = double.tryParse(servicePrice ?? '');
    } catch (_) {
      parsedPrice = 0.0;
    }

    return ctor(
      id: service,
      name: serviceName,
      description: serviceDescription,
      price: parsedPrice,
      organization: null,
    );
  }
}
