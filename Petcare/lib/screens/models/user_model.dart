class UserModel {
  int? id;

  String name;
  String email;
  String phone;
  String role;
  String password;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.password,
  });

  // FROM JSON (Backend → Flutter)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_id'] ?? json['id'],
      name: json['full_name'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
      password: json['password_hash'] ?? '',
    );
  }

  // TO JSON (Flutter → Backend)
  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'full_name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'password_hash': password,
    };
  }
}
