class SignupModel {
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String phone;
  final String address;
  final String password;
  final String role;

  SignupModel({
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.address,
    required this.password,
    required this.role,
  });

  // Convert model to JSON (useful for API calls)
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'address': address,
      'password': password,
      'role': role,
    };
  }

  // Factory for easy object creation from JSON
  factory SignupModel.fromJson(Map<String, dynamic> json) {
    return SignupModel(
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      password: json['password'] ?? '',
      role: json['role'] ?? '',
    );
  }
}
