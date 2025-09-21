import '../../../../core/models/shared_models.dart';

class Service {
  final String id;
  final String name;
  final String description;
  final String price;
  final int duration;
  final bool isPopular;
  final String? imagePath;
  final Map<String, dynamic>? specialOffers;
  final String? salonId;
  final SalonService? salonService;
  final List<Salon>? salons;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.isPopular,
    this.imagePath,
    this.specialOffers,
    this.salonId,
    this.salonService,
    this.salons,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '',
      duration: json['duration'] ?? 0,
      isPopular: json['is_popular'] ?? false,
      imagePath: json['image_url'] ?? json['image_path'], // Handle both field names
      specialOffers: json['special_offers'],
      salonId: json['salon_id'],
      salonService: json['salon_services'] != null 
          ? SalonService.fromJson(json['salon_services']) 
          : json['salon_service'] != null 
              ? SalonService.fromJson(json['salon_service']) 
              : null,
      salons: json['salons'] != null 
          ? (json['salons'] as List).map((item) => Salon.fromJson(item)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'is_popular': isPopular,
      'image_path': imagePath,
      'special_offers': specialOffers,
      'salon_id': salonId,
      'salon_service': salonService?.toJson(),
      'salons': salons?.map((salon) => salon.toJson()).toList(),
    };
  }
}

class SalonService {
  final String id;
  final String salonId;
  final String serviceId;
  final String createdAt;
  final String updatedAt;

  const SalonService({
    required this.id,
    required this.salonId,
    required this.serviceId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalonService.fromJson(Map<String, dynamic> json) {
    return SalonService(
      id: json['id'] ?? '',
      salonId: json['salon_id'] ?? '',
      serviceId: json['service_id'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salon_id': salonId,
      'service_id': serviceId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class Salon {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String status;
  final DateTime joinDate;
  final double revenue;
  final int bookings;
  final double rating;
  final Map<String, dynamic> hours;
  final String ownerId;
  final List<String> gallery;
  final List<String> services;
  final SalonService? salonServices;

  const Salon({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.joinDate,
    required this.revenue,
    required this.bookings,
    required this.rating,
    required this.hours,
    required this.ownerId,
    required this.gallery,
    required this.services,
    this.salonServices,
  });

  factory Salon.fromJson(Map<String, dynamic> json) {
    return Salon(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      status: json['status'] ?? '',
      joinDate: DateTime.parse(json['join_date'] ?? DateTime.now().toIso8601String()),
      revenue: (json['revenue'] ?? 0).toDouble(),
      bookings: json['bookings'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      hours: json['hours'] ?? {},
      ownerId: json['owner_id'] ?? '',
      gallery: (json['gallery'] as List<dynamic>?)?.cast<String>() ?? [],
      services: (json['services'] as List<dynamic>?)?.cast<String>() ?? [],
      salonServices: json['salon_services'] != null 
          ? SalonService.fromJson(json['salon_services']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'status': status,
      'join_date': joinDate.toIso8601String(),
      'revenue': revenue,
      'bookings': bookings,
      'rating': rating,
      'hours': hours,
      'owner_id': ownerId,
      'gallery': gallery,
      'services': services,
      'salon_services': salonServices?.toJson(),
    };
  }
}
 