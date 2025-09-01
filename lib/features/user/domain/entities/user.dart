class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatar;
  final String status;
  final String role;
  final String createdAt;
  final String updatedAt;
  final String? joinDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatar,
    required this.status,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
    this.joinDate,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Handle role object or string
    String roleName = 'salon';
    if (json['role'] != null) {
      if (json['role'] is Map<String, dynamic>) {
        // Role is an object with name property
        roleName = json['role']['name'] ?? 'salon';
      } else if (json['role'] is String) {
        // Role is a string
        roleName = json['role'];
      }
    }
    

    
    return User(
      id: json['id'] ?? json['owner_id'] ?? '',
      name: json['name'] ?? json['owner_name'] ?? '',
      email: json['email'] ?? json['owner_email'] ?? '',
      phone: json['phone'] ?? json['owner_phone'] ?? '',
      avatar: json['avatar'] ?? json['owner_avatar'],
      status: json['status'] ?? 'active',
      role: roleName,
      createdAt: json['createdAt'] ?? json['join_date'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      joinDate: json['join_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'status': status,
      'role': role,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'join_date': joinDate,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? status,
    String? role,
    String? createdAt,
    String? updatedAt,
    String? joinDate,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      status: status ?? this.status,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      joinDate: joinDate ?? this.joinDate,
    );
  }
} 