class CurrentSalonSubscription {
  final String id;
  final String salonId;
  final String ownerId;
  final SubscriptionPlanDetails plan;
  final String status;
  final String amount;
  final SubscriptionUsage usage;
  final String? note;

  const CurrentSalonSubscription({
    required this.id,
    required this.salonId,
    required this.ownerId,
    required this.plan,
    required this.status,
    required this.amount,
    required this.usage,
    this.note,
  });

  factory CurrentSalonSubscription.fromJson(Map<String, dynamic> json) {
    return CurrentSalonSubscription(
      id: json['id'] ?? '',
      salonId: json['salonId'] ?? '',
      ownerId: json['ownerId'] ?? '',
      plan: SubscriptionPlanDetails.fromJson(json['plan'] ?? {}),
      status: json['status'] ?? '',
      amount: json['amount'] ?? '0.00',
      usage: SubscriptionUsage.fromJson(json['usage'] ?? {}),
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salonId': salonId,
      'ownerId': ownerId,
      'plan': plan.toJson(),
      'status': status,
      'amount': amount,
      'usage': usage.toJson(),
      'note': note,
    };
  }

  bool get isActive => status.toLowerCase() == 'active';
  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
}

class SubscriptionPlanDetails {
  final String id;
  final String name;
  final String description;
  final String price;
  final String yearlyPrice;
  final String billingPeriod;
  final List<String> features;
  final SubscriptionLimits limits;
  final String status;
  final String createdAt;
  final String updatedAt;

  const SubscriptionPlanDetails({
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

  factory SubscriptionPlanDetails.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanDetails(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '0.00',
      yearlyPrice: json['yearly_price'] ?? '0.00',
      billingPeriod: json['billing_period'] ?? 'monthly',
      features: List<String>.from(json['features'] ?? []),
      limits: SubscriptionLimits.fromJson(json['limits'] ?? {}),
      status: json['status'] ?? '',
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
      'limits': limits.toJson(),
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  double get priceAsDouble => double.tryParse(price) ?? 0.0;
  double get yearlyPriceAsDouble => double.tryParse(yearlyPrice) ?? 0.0;
  bool get isActive => status.toLowerCase() == 'active';
}

class SubscriptionLimits {
  final int maxStaff;
  final int maxSalons;
  final int maxBookings;

  const SubscriptionLimits({
    required this.maxStaff,
    required this.maxSalons,
    required this.maxBookings,
  });

  factory SubscriptionLimits.fromJson(Map<String, dynamic> json) {
    return SubscriptionLimits(
      maxStaff: _parseInt(json['max_staff']),
      maxSalons: _parseInt(json['max_salons']),
      maxBookings: _parseInt(json['max_bookings']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      if (value.toLowerCase() == 'unlimited') return -1;
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'max_staff': maxStaff,
      'max_salons': maxSalons,
      'max_bookings': maxBookings,
    };
  }

  bool get hasUnlimitedStaff => maxStaff == -1;
  bool get hasUnlimitedSalons => maxSalons == -1;
  bool get hasUnlimitedBookings => maxBookings == -1;

  int get staffLimit => hasUnlimitedStaff ? -1 : maxStaff;
  int get salonsLimit => hasUnlimitedSalons ? -1 : maxSalons;
  int get bookingsLimit => hasUnlimitedBookings ? -1 : maxBookings;
}

class SubscriptionUsage {
  final int salons;
  final int bookings;
  final int staff;
  final int salonsLimit;
  final int bookingsLimit;
  final int staffLimit;

  const SubscriptionUsage({
    required this.salons,
    required this.bookings,
    required this.staff,
    required this.salonsLimit,
    required this.bookingsLimit,
    required this.staffLimit,
  });

  factory SubscriptionUsage.fromJson(Map<String, dynamic> json) {
    return SubscriptionUsage(
      salons: _parseInt(json['salons']),
      bookings: _parseInt(json['bookings']),
      staff: _parseInt(json['staff']),
      salonsLimit: _parseInt(json['salonsLimit']),
      bookingsLimit: _parseInt(json['bookingsLimit']),
      staffLimit: _parseInt(json['staffLimit']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      if (value.toLowerCase() == 'unlimited') return -1;
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'salons': salons,
      'bookings': bookings,
      'staff': staff,
      'salonsLimit': salonsLimit,
      'bookingsLimit': bookingsLimit,
      'staffLimit': staffLimit,
    };
  }

  // Helper methods to check if limits are reached
  bool get isSalonsLimitReached {
    if (salonsLimit == -1) return false; // Unlimited
    return salons >= salonsLimit;
  }

  bool get isBookingsLimitReached {
    if (bookingsLimit == -1) return false; // Unlimited
    return bookings >= bookingsLimit;
  }

  bool get isStaffLimitReached {
    if (staffLimit == -1) return false; // Unlimited
    return staff >= staffLimit;
  }

  // Usage percentage calculations
  double get salonsUsagePercentage {
    if (salonsLimit == -1) return 0.0; // Unlimited
    if (salonsLimit == 0) return 0.0;
    return (salons / salonsLimit).clamp(0.0, 1.0);
  }

  double get bookingsUsagePercentage {
    if (bookingsLimit == -1) return 0.0; // Unlimited
    if (bookingsLimit == 0) return 0.0;
    return (bookings / bookingsLimit).clamp(0.0, 1.0);
  }

  double get staffUsagePercentage {
    if (staffLimit == -1) return 0.0; // Unlimited
    if (staffLimit == 0) return 0.0;
    return (staff / staffLimit).clamp(0.0, 1.0);
  }

  // Helper methods to get remaining capacity
  int get remainingSalons {
    if (salonsLimit == -1) return -1; // Unlimited
    return (salonsLimit - salons).clamp(0, salonsLimit);
  }

  int get remainingBookings {
    if (bookingsLimit == -1) return -1; // Unlimited
    return (bookingsLimit - bookings).clamp(0, bookingsLimit);
  }

  int get remainingStaff {
    if (staffLimit == -1) return -1; // Unlimited
    return (staffLimit - staff).clamp(0, staffLimit);
  }
}
