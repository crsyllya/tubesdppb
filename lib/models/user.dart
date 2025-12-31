class User {
  int? id;
  String name;
  String email;
  String? password; // hanya untuk login/register
  String role;
  String? accessToken;
  bool isActive;

  User({
    this.id,
    required this.name,
    required this.email,
    this.password,
    required this.role,
    this.accessToken,
    this.isActive = true,
  });

  // Factory method dari JSON API
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'pengunjung',
      accessToken: json['access_token'] ?? json['token'],
      isActive: json['is_active'] ?? json['isActive'] ?? true,
    );
  }

  // Convert ke JSON untuk dikirim ke API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'is_active': isActive,
    };
  }

  // Untuk login request
  Map<String, dynamic> toLoginJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  // Untuk register request
  Map<String, dynamic> toRegisterJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'password_confirmation': password,
    };
  }
}