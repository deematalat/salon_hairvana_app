class SalonInfo {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? address;
  final String? location;
  final String? website;
  final String? description;
  final String? businessLicense;
  final String? taxId;
  final String ownerId;
  final String status;
  final String joinDate;
  final List<String> hours;
  final String? avatar;
  final List<String>? gallery;
  final List<String> images;
  final String createdAt;
  final String updatedAt;

  const SalonInfo({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.location,
    this.website,
    this.description,
    this.businessLicense,
    this.taxId,
    required this.ownerId,
    required this.status,
    required this.joinDate,
    required this.hours,
    this.avatar,
    this.gallery,
    required this.images,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalonInfo.fromJson(Map<String, dynamic> json) {
    return SalonInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'],
      location: json['location'],
      website: json['website'],
      description: json['description'],
      businessLicense: json['business_license'],
      taxId: json['tax_id'],
      ownerId: json['owner_id'] ?? '',
      status: json['status'] ?? '',
      joinDate: json['join_date'] ?? '',
      hours: json['hours'] != null 
          ? List<String>.from(json['hours'])
          : [],
      avatar: json['avatar'],
      gallery: json['gallery'] != null 
          ? List<String>.from(json['gallery']) 
          : null,
      images: json['images'] != null 
          ? List<String>.from(json['images'])
          : [],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'location': location,
      'website': website,
      'description': description,
      'business_license': businessLicense,
      'tax_id': taxId,
      'owner_id': ownerId,
      'status': status,
      'join_date': joinDate,
      'hours': hours,
      'avatar': avatar,
      'gallery': gallery,
      'images': images,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  SalonInfo copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? location,
    String? website,
    String? description,
    String? businessLicense,
    String? taxId,
    String? ownerId,
    String? status,
    String? joinDate,
    List<String>? hours,
    String? avatar,
    List<String>? gallery,
    List<String>? images,
    String? createdAt,
    String? updatedAt,
  }) {
    return SalonInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      location: location ?? this.location,
      website: website ?? this.website,
      description: description ?? this.description,
      businessLicense: businessLicense ?? this.businessLicense,
      taxId: taxId ?? this.taxId,
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      joinDate: joinDate ?? this.joinDate,
      hours: hours ?? this.hours,
      avatar: avatar ?? this.avatar,
      gallery: gallery ?? this.gallery,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
} 