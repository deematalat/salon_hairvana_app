class SalonService {
  final DateTime createdAt;
  final DateTime updatedAt;
  final String salonId;
  final String serviceId;

  SalonService({
    required this.createdAt,
    required this.updatedAt,
    required this.salonId,
    required this.serviceId,
  });

  factory SalonService.fromJson(Map<String, dynamic> json) {
    return SalonService(
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      salonId: json['salon_id'] ?? '',
      serviceId: json['service_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'salon_id': salonId,
      'service_id': serviceId,
    };
  }
}

class Salon {
  final String id;
  final String name;
  final String email;
  final String phone;
  final dynamic address; // Can be String or Map<String, dynamic>
  final String? addressId;
  final String? location; // Added this field
  final String status;
  final DateTime joinDate;
  final double revenue;
  final int bookings;
  final double rating;
  final dynamic hours; // Can be Map<String, dynamic> or List<String>
  final String ownerId;
  final String? website;
  final String? description;
  final String? businessLicense;
  final String? taxId;
  final String? avatar;
  final List<String> gallery;
  final List<Service> services;
  final SalonService? salonServices;

  Salon({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.addressId,
    this.location,
    required this.status,
    required this.joinDate,
    required this.revenue,
    required this.bookings,
    required this.rating,
    required this.hours,
    required this.ownerId,
    this.website,
    this.description,
    this.businessLicense,
    this.taxId,
    this.avatar,
    required this.gallery,
    required this.services,
    this.salonServices,
  });

  factory Salon.fromJson(Map<String, dynamic> json) {
    try {
      return Salon(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
        address: json['address'],
        addressId: json['address_id'],
        location: json['location'],
        status: json['status'] ?? '',
        joinDate: DateTime.parse(json['join_date'] ?? DateTime.now().toIso8601String()),
        revenue: (json['revenue'] ?? 0).toDouble(),
        bookings: json['bookings'] ?? 0,
        rating: (json['rating'] ?? 0).toDouble(),
        hours: json['hours'] ?? (json['hours'] is List ? [] : {}),
        ownerId: json['owner_id'] ?? '',
        website: json['website'],
        description: json['description'],
        businessLicense: json['business_license'],
        taxId: json['tax_id'],
        avatar: json['avatar'],
        gallery: List<String>.from(json['gallery'] ?? []),
        services: (json['services'] as List<dynamic>?)
            ?.map((serviceJson) => Service.fromJson(serviceJson))
            .toList() ?? [],
        salonServices: json['salon_services'] != null 
            ? SalonService.fromJson(json['salon_services']) 
            : null,
      );
    } catch (e) {
      print('Error parsing Salon from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'address_id': addressId,
      'location': location,
      'status': status,
      'join_date': joinDate.toIso8601String(),
      'revenue': revenue,
      'bookings': bookings,
      'rating': rating,
      'hours': hours is List ? hours : hours,
      'owner_id': ownerId,
      'website': website,
      'description': description,
      'business_license': businessLicense,
      'tax_id': taxId,
      'avatar': avatar,
      'gallery': gallery,
      'services': services.map((service) => service.toJson()).toList(),
      'salon_services': salonServices?.toJson(),
    };
  }

  Salon copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    dynamic? address,
    String? addressId,
    String? location,
    String? status,
    DateTime? joinDate,
    double? revenue,
    int? bookings,
    double? rating,
    dynamic? hours,
    String? ownerId,
    String? website,
    String? description,
    String? businessLicense,
    String? taxId,
    String? avatar,
    List<String>? gallery,
    List<Service>? services,
    SalonService? salonServices,
  }) {
    return Salon(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      addressId: addressId ?? this.addressId,
      location: location ?? this.location,
      status: status ?? this.status,
      joinDate: joinDate ?? this.joinDate,
      revenue: revenue ?? this.revenue,
      bookings: bookings ?? this.bookings,
      rating: rating ?? this.rating,
      hours: hours ?? this.hours,
      ownerId: ownerId ?? this.ownerId,
      website: website ?? this.website,
      description: description ?? this.description,
      businessLicense: businessLicense ?? this.businessLicense,
      taxId: taxId ?? this.taxId,
              avatar: avatar ?? this.avatar,
        gallery: gallery ?? this.gallery,
        services: services ?? this.services,
        salonServices: salonServices ?? this.salonServices,
    );
  }
}

class Service {
  final String id;
  final String name;
  final String description;
  final String price;
  final int duration;
  final String status;
  final String? imageUrl;
  final bool isPopular;
  final Map<String, dynamic>? specialOffers;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SalonService? salonService;
  final List<Salon>? salons;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.status,
    this.imageUrl,
    required this.isPopular,
    this.specialOffers,
    required this.createdAt,
    required this.updatedAt,
    this.salonService,
    this.salons,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '0.00',
      duration: json['duration'] ?? 0,
      status: json['status'] ?? 'inactive',
      imageUrl: json['image_url'],
      isPopular: json['is_popular'] ?? false,
      specialOffers: json['special_offers'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      salonService: json['salon_services'] != null 
          ? SalonService.fromJson(json['salon_services']) 
          : null,
      salons: json['salons'] != null
          ? (json['salons'] as List<dynamic>)
              .map((salon) => Salon.fromJson(salon as Map<String, dynamic>))
              .toList()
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
      'status': status,
      'image_url': imageUrl,
      'is_popular': isPopular,
      'special_offers': specialOffers,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'salon_services': salonService?.toJson(),
      'salons': salons?.map((salon) => salon.toJson()).toList(),
    };
  }

  Service copyWith({
    String? id,
    String? name,
    String? description,
    String? price,
    int? duration,
    String? status,
    String? imageUrl,
    bool? isPopular,
    Map<String, dynamic>? specialOffers,
    DateTime? createdAt,
    DateTime? updatedAt,
    SalonService? salonService,
    List<Salon>? salons,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      isPopular: isPopular ?? this.isPopular,
      specialOffers: specialOffers ?? this.specialOffers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      salonService: salonService ?? this.salonService,
      salons: salons ?? this.salons,
    );
  }
} 