class StaffMember {
  final String id;
  final String salonId;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String status;
  final double? hourlyRate;
  final double commissionRate;
  final List<String> specializations;
  final String? bio;
  final int experienceYears;
  final String hireDate;
  final String updatedAt;
  final String createdAt;
  final String? avatar;
  final Map<String, dynamic> schedule;
  final SalonInfo? salon;

  const StaffMember({
    required this.id,
    required this.salonId,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    this.hourlyRate,
    required this.commissionRate,
    required this.specializations,
    this.bio,
    required this.experienceYears,
    required this.hireDate,
    required this.updatedAt,
    required this.createdAt,
    this.avatar,
    this.schedule = const {},
    this.salon,
  });

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id']?.toString() ?? '',
      salonId: json['salon_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      hourlyRate: json['hourly_rate'] != null ? double.tryParse(json['hourly_rate'].toString()) : null,
      commissionRate: _parseDouble(json['commission_rate']),
      specializations: _parseSpecializations(json['specializations']),
      bio: json['bio']?.toString(),
      experienceYears: _parseExperienceYears(json['experience_years']),
      hireDate: json['hire_date']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      avatar: json['avatar']?.toString(),
      schedule: Map<String, dynamic>.from(json['schedule'] ?? {}),
      salon: json['salon'] != null ? SalonInfo.fromJson(json['salon']) : null,
    );
  }

  static List<String> _parseSpecializations(dynamic specializations) {
    if (specializations == null) return [];
    if (specializations is List) {
      return specializations.map((e) => e.toString()).toList();
    }
    return [];
  }

  static int _parseExperienceYears(dynamic experienceYears) {
    if (experienceYears == null) return 0;
    if (experienceYears is int) return experienceYears;
    if (experienceYears is String) {
      return int.tryParse(experienceYears) ?? 0;
    }
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salon_id': salonId,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'hourly_rate': hourlyRate,
      'commission_rate': commissionRate,
      'specializations': specializations,
      'bio': bio,
      'experience_years': experienceYears,
      'hire_date': hireDate,
      'updatedAt': updatedAt,
      'createdAt': createdAt,
      'avatar': avatar,
      'schedule': schedule,
      'salon': salon?.toJson(),
    };
  }

  StaffMember copyWith({
    String? id,
    String? salonId,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? status,
    double? hourlyRate,
    double? commissionRate,
    List<String>? specializations,
    String? bio,
    int? experienceYears,
    String? hireDate,
    String? updatedAt,
    String? createdAt,
    String? avatar,
    Map<String, dynamic>? schedule,
    SalonInfo? salon,
  }) {
    return StaffMember(
      id: id ?? this.id,
      salonId: salonId ?? this.salonId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      commissionRate: commissionRate ?? this.commissionRate,
      specializations: specializations ?? this.specializations,
      bio: bio ?? this.bio,
      experienceYears: experienceYears ?? this.experienceYears,
      hireDate: hireDate ?? this.hireDate,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      avatar: avatar ?? this.avatar,
      schedule: schedule ?? this.schedule,
      salon: salon ?? this.salon,
    );
  }
}

// Salon info class for nested salon data
class SalonInfo {
  final String id;
  final String name;
  final String phone;
  final String email;

  const SalonInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
  });

  factory SalonInfo.fromJson(Map<String, dynamic> json) {
    return SalonInfo(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
    };
  }
} 