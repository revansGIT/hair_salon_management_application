// lib/features/admin/model/employee_model.dart
class EmployeeModel {
  final int? id;
  final String? username;
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? percentageShare;
  final String? joinedAt;
  // Reverted field name back to 'organization' to match API key exactly
  final int? organization; 
  final int? userId;
  final String? role;

  EmployeeModel({
    this.id,
    this.username,
    this.name,
    this.email,
    this.phone,
    this.address,
    this.percentageShare,
    this.joinedAt,
    this.organization, // Reverted parameter name
    this.userId,
    this.role,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];

    // 🎯 FIXED: Better organization parsing
    int? parseOrganization(dynamic orgData) {
      if (orgData == null) return null;
      if (orgData is int) return orgData;
      if (orgData is String) return int.tryParse(orgData);
      if (orgData is Map) return orgData['id'] is int ? orgData['id'] : int.tryParse('${orgData['id']}');
      return null;
    }

    return EmployeeModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      username: user is Map ? user['username']?.toString() : json['username']?.toString(),
      name: json['name']?.toString(),
      email: user is Map ? user['email']?.toString() : json['email']?.toString(),
      phone: user is Map ? user['phone']?.toString() : json['phone']?.toString(),
      address: user is Map ? user['address']?.toString() : json['address']?.toString(),
      percentageShare: json['percentage_share']?.toString(),
      joinedAt: json['joined_at']?.toString(),
      // Mapping to the 'organization' field
      organization: parseOrganization(json['organization']),
      userId: user is Map ? user['id'] : json['user'],
      role: user is Map ? user['role']?.toString() : json['role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'percentage_share': percentageShare,
        'joined_at': joinedAt,
        // Using the API key name 'organization'
        'organization': organization, 
        'user': userId,
        'role': role,
      };
}