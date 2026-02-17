// lib/features/admin/model/subscription_model.dart

class SubscriptionModel {
  final int? id;
  final String? packageName;
  final double? price;
  final String? duration;
  final String? status;
  final String? startDate;
  final String? endDate;
  final int? packageId;

  SubscriptionModel({
    this.id,
    this.packageName,
    this.price,
    this.duration,
    this.status,
    this.startDate,
    this.endDate,
    this.packageId,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    // Check if package details are nested inside 'package_detail' (based on your logs)
    final pkgDetail = json['package_detail'];
    
    return SubscriptionModel(
      // ⚠️ CRITICAL: The API must return the Subscription ID at the root level (json['id'])
      // If this is null, you cannot cancel the subscription.
      id: json['id'], 
      
      packageName: (pkgDetail != null && pkgDetail['name'] != null)
          ? pkgDetail['name']
          : json['package_name'] ?? 'Unknown Plan',
          
      price: (pkgDetail != null && pkgDetail['price'] != null)
          ? double.tryParse(pkgDetail['price'].toString()) ?? 0.0
          : double.tryParse('${json['price'] ?? 0}') ?? 0.0,
          
      duration: (pkgDetail != null && pkgDetail['duration_days'] != null)
          ? '${pkgDetail['duration_days']} days'
          : json['duration']?.toString() ?? 'N/A',
          
      status: json['status']?.toString() ?? 'Active', // Default to Active if missing
      startDate: json['start_date']?.toString() ?? '-',
      endDate: json['end_date']?.toString() ?? '-',
      
      // The package ID might be directly in 'package' or inside 'package_detail.id'
      packageId: json['package'] is int ? json['package'] : pkgDetail?['id'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'package_name': packageName,
        'price': price,
        'duration': duration,
        'status': status,
        'start_date': startDate,
        'end_date': endDate,
        'package': packageId,
      };
}