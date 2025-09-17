/// Exception thrown when a user tries to exceed their subscription plan limits
class SubscriptionLimitException implements Exception {
  final String message;
  final String limitType;
  final int currentUsage;
  final int limit;
  final String planName;
  final String? upgradeUrl;

  const SubscriptionLimitException({
    required this.message,
    required this.limitType,
    required this.currentUsage,
    required this.limit,
    required this.planName,
    this.upgradeUrl,
  });

  @override
  String toString() => message;

  /// Factory constructor for staff limit exceeded
  factory SubscriptionLimitException.staffLimitExceeded({
    required int currentUsage,
    required int limit,
    required String planName,
    String? upgradeUrl,
  }) {
    return SubscriptionLimitException(
      message: 'You have reached the maximum number of staff members (${currentUsage}/${limit}) for your $planName plan. Please upgrade your subscription to add more staff members.',
      limitType: 'staff',
      currentUsage: currentUsage,
      limit: limit,
      planName: planName,
      upgradeUrl: upgradeUrl,
    );
  }

  /// Factory constructor for salon limit exceeded
  factory SubscriptionLimitException.salonLimitExceeded({
    required int currentUsage,
    required int limit,
    required String planName,
    String? upgradeUrl,
  }) {
    return SubscriptionLimitException(
      message: 'You have reached the maximum number of salons (${currentUsage}/${limit}) for your $planName plan. Please upgrade your subscription to add more salons.',
      limitType: 'salon',
      currentUsage: currentUsage,
      limit: limit,
      planName: planName,
      upgradeUrl: upgradeUrl,
    );
  }

  /// Factory constructor for booking limit exceeded
  factory SubscriptionLimitException.bookingLimitExceeded({
    required int currentUsage,
    required int limit,
    required String planName,
    String? upgradeUrl,
  }) {
    return SubscriptionLimitException(
      message: 'You have reached the maximum number of monthly bookings (${currentUsage}/${limit}) for your $planName plan. Please upgrade your subscription to add more bookings.',
      limitType: 'booking',
      currentUsage: currentUsage,
      limit: limit,
      planName: planName,
      upgradeUrl: upgradeUrl,
    );
  }

  /// Factory constructor for service limit exceeded
  factory SubscriptionLimitException.serviceLimitExceeded({
    required int currentUsage,
    required int limit,
    required String planName,
    String? upgradeUrl,
  }) {
    return SubscriptionLimitException(
      message: 'You have reached the maximum number of services (${currentUsage}/${limit}) for your $planName plan. Please upgrade your subscription to add more services.',
      limitType: 'service',
      currentUsage: currentUsage,
      limit: limit,
      planName: planName,
      upgradeUrl: upgradeUrl,
    );
  }

  /// Check if this is a staff limit error
  bool get isStaffLimit => limitType == 'staff';

  /// Check if this is a salon limit error
  bool get isSalonLimit => limitType == 'salon';

  /// Check if this is a booking limit error
  bool get isBookingLimit => limitType == 'booking';

  /// Check if this is a service limit error
  bool get isServiceLimit => limitType == 'service';

  /// Get remaining capacity
  int get remainingCapacity => limit - currentUsage;

  /// Get usage percentage
  double get usagePercentage => (currentUsage / limit) * 100;

  /// Check if limit is at 100%
  bool get isAtLimit => currentUsage >= limit;

  /// Check if limit is near capacity (80% or more)
  bool get isNearLimit => usagePercentage >= 80;
}



