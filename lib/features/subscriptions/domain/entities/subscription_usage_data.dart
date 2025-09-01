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
  double get locationsUsagePercentage => usage.locationsUsagePercentage;

  // Limit checking
  bool get isStaffLimitReached => usage.isStaffLimitReached;
  bool get isBookingsLimitReached => usage.isBookingsLimitReached;
  bool get isLocationsLimitReached => usage.isLocationsLimitReached;

  // Get overall usage warning level (0-1 scale)
  double get overallUsageLevel {
    final percentages = [
      staffUsagePercentage,
      bookingsUsagePercentage,
      locationsUsagePercentage,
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
  final int locations;
  final dynamic staffLimit;  // Can be int or string
  final dynamic bookingsLimit;  // Can be int or string
  final dynamic locationsLimit;  // Can be int or string

  const UsageStats({
    required this.staff,
    required this.bookings,
    required this.locations,
    required this.staffLimit,
    required this.bookingsLimit,
    required this.locationsLimit,
  });

  factory UsageStats.fromJson(Map<String, dynamic> json) {
    return UsageStats(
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

  int get remainingLocations {
    if (_isUnlimited(locationsLimit)) return -1;
    final limit = _parseLimit(locationsLimit) ?? 0;
    return (limit - locations).clamp(0, limit);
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

  String get locationsUsageDisplay {
    if (_isUnlimited(locationsLimit)) {
      return '$locations / Unlimited';
    }
    final limit = _parseLimit(locationsLimit) ?? 0;
    return '$locations / $limit';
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
