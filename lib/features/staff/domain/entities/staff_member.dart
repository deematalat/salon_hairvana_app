class StaffMember {
  final String id;
  final String salonId;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String status;
  final double? hourlyRate;
  final String commissionRate;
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
      id: json['id'] ?? '',
      salonId: json['salon_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      hourlyRate: json['hourly_rate'] != null ? double.tryParse(json['hourly_rate'].toString()) : null,
      commissionRate: json['commission_rate']?.toString() ?? '0.0',
      specializations: List<String>.from(json['specializations'] ?? []),
      bio: json['bio'],
      experienceYears: json['experience_years'] ?? 0,
      hireDate: json['hire_date'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      createdAt: json['createdAt'] ?? '',
      avatar: json['avatar'],
      schedule: Map<String, dynamic>.from(json['schedule'] ?? {}),
      salon: json['salon'] != null ? SalonInfo.fromJson(json['salon']) : null,
    );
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
    String? commissionRate,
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
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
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