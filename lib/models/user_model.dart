class UserModel {
  final String id;
  final String email;
  final String name;
  final int age;
  final int phone;
  final String? imageUrl;
  final bool isActive;
  final String role;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.age,
    required this.phone,
    this.imageUrl,
    required this.isActive,
    this.role = 'user',
    required this.createdAt,
    this.lastLoginAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      age: json['age'] is int
          ? json['age']
          : (json['age'] != null
                ? int.tryParse(json['age'].toString()) ?? 0
                : 0),
      phone: json['phone'] is int
          ? json['phone']
          : (json['phone'] != null
                ? int.tryParse(json['phone'].toString()) ?? 0
                : 0),
      imageUrl: json['image_url']?.toString(),
      isActive: json['is_active'] ?? true,
      role: json['role']?.toString() ?? 'user',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'age': age,
      'phone': phone,
      'image_url': imageUrl,
      'is_active': isActive,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    int? age,
    int? phone,
    String? imageUrl,
    bool? isActive,
    String? role,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isSuperAdmin => role == 'super_admin';
  bool get isUser => role == 'user';
  bool get isAdminOrSuperAdmin => isAdmin || isSuperAdmin;
}
