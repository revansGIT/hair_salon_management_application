// lib/features/auth/signin/model/signin_model.dart
class SigninModel {
  int? id;
  String? refresh;
  String? access;
  String? role;
  String? name;
  String? email;

  SigninModel({
    this.id,
    this.refresh,
    this.access,
    this.role,
    this.name,
    this.email,
  });

  SigninModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    refresh = json['refresh'];
    access = json['access'];
    role = json['role'];
    name = json['name'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'refresh': refresh,
      'access': access,
      'role': role,
      'name': name,
      'email': email,
    };
  }
}
