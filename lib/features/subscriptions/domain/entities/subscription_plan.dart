class SubscriptionPlan {
  final String id;
  final String name;
  final String description;
  final String price;
  final String yearlyPrice;
  final String billingPeriod;
  final List<String> features;
  final Map<String, dynamic> limits;
  final String status;
  final String createdAt;
  final String updatedAt;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.yearlyPrice,
    required this.billingPeriod,
    required this.features,
    required this.limits,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '0.00',
      yearlyPrice: json['yearly_price'] ?? '0.00',
      billingPeriod: json['billing_period'] ?? 'monthly',
      features: List<String>.from(json['features'] ?? []),
      limits: Map<String, dynamic>.from(json['limits'] ?? {}),
      status: json['status'] ?? 'inactive',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'yearly_price': yearlyPrice,
      'billing_period': billingPeriod,
      'features': features,
      'limits': limits,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Helper methods
  bool get isActive => status == 'active';
  double get priceAsDouble => double.tryParse(price) ?? 0.0;
  double get yearlyPriceAsDouble => double.tryParse(yearlyPrice) ?? 0.0;
  
  // Get limit values
  dynamic get staffLimit => limits['max_staff'];
  dynamic get bookingsLimit => limits['max_bookings'];
  dynamic get locationsLimit => limits['max_salons'];
  
  // Check if limits are unlimited
  bool get isStaffUnlimited => staffLimit == 'unlimited' || staffLimit == -1;
  bool get isBookingsUnlimited => bookingsLimit == 'unlimited' || bookingsLimit == -1;
  bool get isLocationsUnlimited => locationsLimit == 'unlimited' || locationsLimit == -1;
  
  // Get display text for limits
  String get staffLimitText {
    if (isStaffUnlimited) return 'Unlimited';
    return staffLimit.toString();
  }
  
  String get bookingsLimitText {
    if (isBookingsUnlimited) return 'Unlimited';
    return bookingsLimit.toString();
  }
  
  String get locationsLimitText {
    if (isLocationsUnlimited) return 'Unlimited';
    return locationsLimit.toString();
  }
}

