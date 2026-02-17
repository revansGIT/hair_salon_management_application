// lib/features/admin/model/booking_model.dart
class BookingModel {
  final int? id;
  final int employeeId;        // 🔥 REQUIRED FOR EMPLOYEE DASHBOARD
  final int serviceId;        // 🔥 Which service was booked
  final String customerName;
  final String phone;
  final DateTime date;
  final String serviceName;   // For displaying in lists
  final double price;

  BookingModel({
    this.id,
    required this.employeeId,
    required this.serviceId,
    required this.customerName,
    required this.phone,
    required this.date,
    required this.serviceName,
    required this.price,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json["id"],
      employeeId: json["employee"] ?? json["employee_id"] ?? 0,
      serviceId: json["service"] ?? 0,
      customerName: json["customer_name"] ?? "",
      phone: json["phone"] ?? "",
      date: DateTime.parse(json["date"]),
      serviceName: json["service_name"] ?? "",
      price: double.tryParse(json["price"].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "employee": employeeId,
        "service": serviceId,
        "customer_name": customerName,
        "phone": phone,
        "date": date.toIso8601String(),
        "service_name": serviceName,
        "price": price,
      };
}
