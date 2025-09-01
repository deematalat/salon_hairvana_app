import '../../../../core/models/shared_models.dart';

class SalonOwner {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final List<Salon> salons;

  SalonOwner({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.salons,
  });

  factory SalonOwner.fromJson(Map<String, dynamic> json) {
    return SalonOwner(
      id: json['owner_id'] ?? '',
      name: json['owner_name'] ?? '',
      email: json['owner_email'] ?? '',
      phone: json['owner_phone'] ?? '',
      role: json['owner_role'] ?? '',
      salons: (json['data'] as List<dynamic>?)
          ?.map((salonJson) => Salon.fromJson(salonJson))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'owner_id': id,
      'owner_name': name,
      'owner_email': email,
      'owner_phone': phone,
      'owner_role': role,
      'data': salons.map((salon) => salon.toJson()).toList(),
    };
  }

  SalonOwner copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    List<Salon>? salons,
  }) {
    return SalonOwner(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      salons: salons ?? this.salons,
    );
  }
}

 