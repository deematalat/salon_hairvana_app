class CurrentSalonSubscription {
  final String id;
  final String salonId;
  final String ownerId;
  final SubscriptionPlanDetails plan;
  final String status;
  final String amount;
  final SubscriptionUsage usage;

  const CurrentSalonSubscription({
    required this.id,
    required this.salonId,
    required this.ownerId,
    required this.plan,
    required this.status,
    required this.amount,
    required this.usage,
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
  final dynamic staff;  // Can be int or string
  final dynamic bookings;  // Can be int or string
  final dynamic locations;  // Can be int or string

  const SubscriptionLimits({
    required this.staff,
    required this.bookings,
    required this.locations,
  });

  factory SubscriptionLimits.fromJson(Map<String, dynamic> json) {
    return SubscriptionLimits(
      staff: json['staff'] ?? 0,
      bookings: json['bookings'] ?? 0,
      locations: json['locations'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staff': staff,
      'bookings': bookings,
      'locations': locations,
    };
  }

  bool _isUnlimited(dynamic value) {
    if (value == null) return true;
    if (value is String && value.toLowerCase() == 'unlimited') return true;
    if (value is int && value == -1) return true;
    return false;
  }

  int? _parseLimit(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      if (value.toLowerCase() == 'unlimited') return null;
      return int.tryParse(value);
    }
    return null;
  }

  bool get hasUnlimitedStaff => _isUnlimited(staff);
  bool get hasUnlimitedBookings => _isUnlimited(bookings);
  bool get hasUnlimitedLocations => _isUnlimited(locations);

  int get staffLimit => hasUnlimitedStaff ? -1 : (_parseLimit(staff) ?? 0);
  int get bookingsLimit => hasUnlimitedBookings ? -1 : (_parseLimit(bookings) ?? 0);
  int get locationsLimit => hasUnlimitedLocations ? -1 : (_parseLimit(locations) ?? 0);
}

class SubscriptionUsage {
  final int staff;
  final int bookings;
  final int locations;
  final dynamic staffLimit;  // Can be int or string
  final dynamic bookingsLimit;  // Can be int or string
  final dynamic locationsLimit;  // Can be int or string

  const SubscriptionUsage({
    required this.staff,
    required this.bookings,
    required this.locations,
    required this.staffLimit,
    required this.bookingsLimit,
    required this.locationsLimit,
  });

  factory SubscriptionUsage.fromJson(Map<String, dynamic> json) {
    return SubscriptionUsage(
      staff: json['staff'] ?? 0,
      bookings: json['bookings'] ?? 0,
      locations: json['locations'] ?? 0,
      staffLimit: json['staffLimit'] ?? 0,
      bookingsLimit: json['bookingsLimit'] ?? 0,
      locationsLimit: json['locationsLimit'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staff': staff,
      'bookings': bookings,
      'locations': locations,
      'staffLimit': staffLimit,
      'bookingsLimit': bookingsLimit,
      'locationsLimit': locationsLimit,
    };
  }

  // Helper methods to parse limits
  bool _isUnlimited(dynamic value) {
    if (value == null) return true;
    if (value is String && value.toLowerCase() == 'unlimited') return true;
    if (value is int && value == -1) return true;
    return false;
  }

  int? _parseLimit(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      if (value.toLowerCase() == 'unlimited') return null;
      return int.tryParse(value);
    }
    return null;
  }

  // Helper methods to check if limits are reached
  bool get isStaffLimitReached {
    if (_isUnlimited(staffLimit)) return false;
    final limit = _parseLimit(staffLimit) ?? 0;
    return staff >= limit;
  }

  bool get isBookingsLimitReached {
    if (_isUnlimited(bookingsLimit)) return false;
    final limit = _parseLimit(bookingsLimit) ?? 0;
    return bookings >= limit;
  }

  bool get isLocationsLimitReached {
    if (_isUnlimited(locationsLimit)) return false;
    final limit = _parseLimit(locationsLimit) ?? 0;
    return locations >= limit;
  }

  // Usage percentage calculations
  double get staffUsagePercentage {
    if (_isUnlimited(staffLimit)) return 0.0;
    final limit = _parseLimit(staffLimit) ?? 1;
    return (staff / limit).clamp(0.0, double.infinity);
  }

  double get bookingsUsagePercentage {
    if (_isUnlimited(bookingsLimit)) return 0.0;
    final limit = _parseLimit(bookingsLimit) ?? 1;
    return (bookings / limit).clamp(0.0, double.infinity);
  }

  double get locationsUsagePercentage {
    if (_isUnlimited(locationsLimit)) return 0.0;
    final limit = _parseLimit(locationsLimit) ?? 1;
    return (locations / limit).clamp(0.0, double.infinity);
  }
}
