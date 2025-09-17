import 'current_salon_subscription.dart';

class SubscriptionUsageData {
  final CurrentSalonSubscription subscription;
  final UsageStats usage;
  final SubscriptionLimits limits;

  const SubscriptionUsageData({
    required this.subscription,
    required this.usage,
    required this.limits,
  });

  factory SubscriptionUsageData.fromJson(Map<String, dynamic> json) {
    return SubscriptionUsageData(
      subscription: CurrentSalonSubscription.fromJson(json['subscription'] ?? {}),
      usage: UsageStats.fromJson(json['usage'] ?? {}),
      limits: SubscriptionLimits.fromJson(json['limits'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subscription': subscription.toJson(),
      'usage': usage.toJson(),
      'limits': limits.toJson(),
    };
  }

  // Helper methods for quick access
  bool get hasActiveSubscription => subscription.isActive;
  String get planName => subscription.plan.name;
  String get planPrice => subscription.plan.price;
  String get billingPeriod => subscription.plan.billingPeriod;
  List<String> get planFeatures => subscription.plan.features;

  // Usage percentage calculations
  double get staffUsagePercentage => usage.staffUsagePercentage;
  double get bookingsUsagePercentage => usage.bookingsUsagePercentage;
  double get salonsUsagePercentage => usage.salonsUsagePercentage;

  // Limit checking
  bool get isStaffLimitReached => usage.isStaffLimitReached;
  bool get isBookingsLimitReached => usage.isBookingsLimitReached;
  bool get isSalonsLimitReached => usage.isSalonsLimitReached;

  // Get overall usage warning level (0-1 scale)
  double get overallUsageLevel {
    final percentages = [
      staffUsagePercentage,
      bookingsUsagePercentage,
      salonsUsagePercentage,
    ];
    
    // Return the highest usage percentage
    return percentages.reduce((a, b) => a > b ? a : b);
  }

  // Usage status for UI
  UsageStatus get usageStatus {
    final level = overallUsageLevel;
    if (level >= 0.9) return UsageStatus.critical;
    if (level >= 0.75) return UsageStatus.warning;
    if (level >= 0.5) return UsageStatus.moderate;
    return UsageStatus.low;
  }
}

class UsageStats {
  final int staff;
  final int bookings;
  final int salons;  // Changed from locations to salons to match API
  final dynamic staffLimit;  // Can be int or string
  final dynamic bookingsLimit;  // Can be int or string
  final dynamic salonsLimit;  // Changed from locationsLimit to salonsLimit to match API

  const UsageStats({
    required this.staff,
    required this.bookings,
    required this.salons,
    required this.staffLimit,
    required this.bookingsLimit,
    required this.salonsLimit,
  });

  factory UsageStats.fromJson(Map<String, dynamic> json) {
    return UsageStats(
      staff: _parseInt(json['staff']),
      bookings: _parseInt(json['bookings']),
      salons: _parseInt(json['salons']),  // Changed from locations to salons
      staffLimit: _parseInt(json['staffLimit']),
      bookingsLimit: _parseInt(json['bookingsLimit']),
      salonsLimit: _parseInt(json['salonsLimit']),  // Changed from locationsLimit to salonsLimit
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
      'staff': staff,
      'bookings': bookings,
      'salons': salons,
      'staffLimit': staffLimit,
      'bookingsLimit': bookingsLimit,
      'salonsLimit': salonsLimit,
    };
  }

  // Helper methods to parse limits
  int? _parseLimit(dynamic limit) {
    if (limit == null) return null;
    if (limit is int) return limit;
    if (limit is String) {
      if (limit.toLowerCase() == 'unlimited') return null;
      return int.tryParse(limit);
    }
    return null;
  }

  bool _isUnlimited(dynamic limit) {
    if (limit == null) return true;
    if (limit is String && limit.toLowerCase() == 'unlimited') return true;
    if (limit is int && limit == -1) return true;
    return false;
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

  bool get isSalonsLimitReached {
    if (_isUnlimited(salonsLimit)) return false;
    final limit = _parseLimit(salonsLimit) ?? 0;
    return salons >= limit;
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

  double get salonsUsagePercentage {
    if (_isUnlimited(salonsLimit)) return 0.0;
    final limit = _parseLimit(salonsLimit) ?? 1;
    return (salons / limit).clamp(0.0, double.infinity);
  }

  // Get remaining allowances
  int get remainingStaff {
    if (_isUnlimited(staffLimit)) return -1;
    final limit = _parseLimit(staffLimit) ?? 0;
    return (limit - staff).clamp(0, limit);
  }

  int get remainingBookings {
    if (_isUnlimited(bookingsLimit)) return -1;
    final limit = _parseLimit(bookingsLimit) ?? 0;
    return (limit - bookings).clamp(0, limit);
  }

  int get remainingSalons {
    if (_isUnlimited(salonsLimit)) return -1;
    final limit = _parseLimit(salonsLimit) ?? 0;
    return (limit - salons).clamp(0, limit);
  }

  // Format usage display strings
  String get staffUsageDisplay {
    if (_isUnlimited(staffLimit)) {
      return '$staff / Unlimited';
    }
    final limit = _parseLimit(staffLimit) ?? 0;
    return '$staff / $limit';
  }

  String get bookingsUsageDisplay {
    if (_isUnlimited(bookingsLimit)) {
      return '$bookings / Unlimited';
    }
    final limit = _parseLimit(bookingsLimit) ?? 0;
    return '$bookings / $limit';
  }

  String get salonsUsageDisplay {
    if (_isUnlimited(salonsLimit)) {
      return '$salons / Unlimited';
    }
    final limit = _parseLimit(salonsLimit) ?? 0;
    return '$salons / $limit';
  }
}

enum UsageStatus {
  low,      // 0-50% usage
  moderate, // 50-75% usage
  warning,  // 75-90% usage
  critical, // 90%+ usage
}

extension UsageStatusExtension on UsageStatus {
  String get displayName {
    switch (this) {
      case UsageStatus.low:
        return 'Low Usage';
      case UsageStatus.moderate:
        return 'Moderate Usage';
      case UsageStatus.warning:
        return 'High Usage';
      case UsageStatus.critical:
        return 'Near Limit';
    }
  }

  String get description {
    switch (this) {
      case UsageStatus.low:
        return 'Your usage is well within limits';
      case UsageStatus.moderate:
        return 'You\'re using about half of your allowance';
      case UsageStatus.warning:
        return 'Consider upgrading your plan soon';
      case UsageStatus.critical:
        return 'You\'re approaching your limits';
    }
  }
}
