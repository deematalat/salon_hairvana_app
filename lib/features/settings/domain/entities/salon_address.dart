class SalonAddress {
  final String id;
  final String streetAddress;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final String createdAt;
  final String updatedAt;

  const SalonAddress({
    required this.id,
    required this.streetAddress,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalonAddress.fromJson(Map<String, dynamic> json) {
    return SalonAddress(
      id: json['id'] ?? '',
      streetAddress: json['street_address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zip_code'] ?? '',
      country: json['country'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'street_address': streetAddress,
      'city': city,
      'state': state,
      'zip_code': zipCode,
      'country': country,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  SalonAddress copyWith({
    String? id,
    String? streetAddress,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    String? createdAt,
    String? updatedAt,
  }) {
    return SalonAddress(
      id: id ?? this.id,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get fullAddress {
    final parts = [
      streetAddress,
      city,
      state,
      zipCode,
      country,
    ].where((part) => part.isNotEmpty).toList();
    return parts.join(', ');
  }

  bool get isEmpty {
    return streetAddress.isEmpty && 
           city.isEmpty && 
           state.isEmpty && 
           zipCode.isEmpty && 
           country.isEmpty;
  }

  static SalonAddress empty() {
    return const SalonAddress(
      id: '',
      streetAddress: '',
      city: '',
      state: '',
      zipCode: '',
      country: '',
      createdAt: '',
      updatedAt: '',
    );
  }
} 