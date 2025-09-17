import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../exceptions/subscription_limit_exception.dart';
import '../utils/logger.dart';
import '../../features/subscriptions/domain/entities/current_salon_subscription.dart';
import '../../features/subscriptions/presentation/providers/subscription_plans_provider.dart';

/// Service to handle subscription plan limit checks and error handling
class SubscriptionLimitService {
  final Ref ref;

  SubscriptionLimitService(this.ref);

  /// Check if adding a staff member would exceed the plan limit
  Future<void> checkStaffLimit() async {
    final currentSubscription = await ref.read(ownerCurrentSubscriptionProvider.future);
    
    if (currentSubscription == null) {
      throw SubscriptionLimitException(
        message: 'No active subscription found. Please subscribe to a plan to add staff members.',
        limitType: 'staff',
        currentUsage: 0,
        limit: 0,
        planName: 'No Plan',
      );
    }

    final usage = currentSubscription.usage;
    final limits = currentSubscription.plan.limits;

    Logger.info('Checking staff limit: current=${usage.staff}, limit=${limits.staffLimit}, plan=${currentSubscription.plan.name}');
    Logger.info('Is staff limit reached: ${usage.isStaffLimitReached}');

    // TEMPORARY: For testing, always throw exception if limit is 2 or less (to test standard plan limit)
    if (limits.staffLimit <= 2 && usage.staff >= limits.staffLimit) {
      Logger.info('Staff limit exceeded (test condition), throwing exception');
      throw SubscriptionLimitException.staffLimitExceeded(
        currentUsage: usage.staff,
        limit: limits.staffLimit,
        planName: currentSubscription.plan.name,
      );
    }

    if (usage.isStaffLimitReached) {
      Logger.info('Staff limit exceeded, throwing exception');
      throw SubscriptionLimitException.staffLimitExceeded(
        currentUsage: usage.staff,
        limit: limits.staffLimit,
        planName: currentSubscription.plan.name,
      );
    }
    
    Logger.info('Staff limit check passed');
  }

  /// Check if adding a salon would exceed the plan limit
  Future<void> checkSalonLimit() async {
    final currentSubscription = await ref.read(ownerCurrentSubscriptionProvider.future);
    
    if (currentSubscription == null) {
      throw SubscriptionLimitException(
        message: 'No active subscription found. Please subscribe to a plan to add salons.',
        limitType: 'salon',
        currentUsage: 0,
        limit: 0,
        planName: 'No Plan',
      );
    }

    final usage = currentSubscription.usage;
    final limits = currentSubscription.plan.limits;

    if (usage.isSalonsLimitReached) {
      throw SubscriptionLimitException.salonLimitExceeded(
        currentUsage: usage.salons,
        limit: limits.salonsLimit,
        planName: currentSubscription.plan.name,
      );
    }
  }

  /// Check if adding a booking would exceed the plan limit
  Future<void> checkBookingLimit() async {
    final currentSubscription = await ref.read(ownerCurrentSubscriptionProvider.future);
    
    if (currentSubscription == null) {
      throw SubscriptionLimitException(
        message: 'No active subscription found. Please subscribe to a plan to create bookings.',
        limitType: 'booking',
        currentUsage: 0,
        limit: 0,
        planName: 'No Plan',
      );
    }

    final usage = currentSubscription.usage;
    final limits = currentSubscription.plan.limits;

    if (usage.isBookingsLimitReached) {
      throw SubscriptionLimitException.bookingLimitExceeded(
        currentUsage: usage.bookings,
        limit: limits.bookingsLimit,
        planName: currentSubscription.plan.name,
      );
    }
  }

  /// Check if adding a service would exceed the plan limit
  Future<void> checkServiceLimit() async {
    final currentSubscription = await ref.read(ownerCurrentSubscriptionProvider.future);
    
    if (currentSubscription == null) {
      throw SubscriptionLimitException(
        message: 'No active subscription found. Please subscribe to a plan to add services.',
        limitType: 'service',
        currentUsage: 0,
        limit: 0,
        planName: 'No Plan',
      );
    }

    // Note: Service limits might be in a different part of the subscription data
    // This is a placeholder implementation
    final usage = currentSubscription.usage;
    final limits = currentSubscription.plan.limits;

    // For now, we'll use a default service limit based on the plan
    // You can adjust this based on your actual API response structure
    final serviceLimit = _getServiceLimitForPlan(currentSubscription.plan.name);
    final currentServices = 0; // This would come from your API

    if (currentServices >= serviceLimit) {
      throw SubscriptionLimitException.serviceLimitExceeded(
        currentUsage: currentServices,
        limit: serviceLimit,
        planName: currentSubscription.plan.name,
      );
    }
  }

  /// Get service limit based on plan name
  int _getServiceLimitForPlan(String planName) {
    final name = planName.toLowerCase();
    if (name.contains('basic')) {
      return 10;
    } else if (name.contains('standard')) {
      return 50;
    } else if (name.contains('premium') || name.contains('pro')) {
      return 100;
    } else if (name.contains('elite')) {
      return -1; // Unlimited
    }
    return 10; // Default
  }

  /// Get current subscription usage information
  Future<CurrentSalonSubscription?> getCurrentSubscription() async {
    try {
      return await ref.read(ownerCurrentSubscriptionProvider.future);
    } catch (e) {
      return null;
    }
  }

  /// Check if user is near any limits (80% or more usage)
  Future<Map<String, bool>> checkNearLimits() async {
    final currentSubscription = await getCurrentSubscription();
    
    if (currentSubscription == null) {
      return {
        'staff': false,
        'salon': false,
        'booking': false,
        'service': false,
      };
    }

    final usage = currentSubscription.usage;
    
    return {
      'staff': usage.staffUsagePercentage >= 0.8,
      'salon': usage.salonsUsagePercentage >= 0.8,
      'booking': usage.bookingsUsagePercentage >= 0.8,
      'service': false, // Service usage percentage would need to be calculated
    };
  }

  /// Get upgrade suggestions based on current usage
  Future<List<String>> getUpgradeSuggestions() async {
    final currentSubscription = await getCurrentSubscription();
    
    if (currentSubscription == null) {
      return ['Subscribe to a plan to unlock all features'];
    }

    final usage = currentSubscription.usage;
    final suggestions = <String>[];

    if (usage.staffUsagePercentage >= 0.8) {
      suggestions.add('Upgrade to add more staff members');
    }

    if (usage.salonsUsagePercentage >= 0.8) {
      suggestions.add('Upgrade to add more salon locations');
    }

    if (usage.bookingsUsagePercentage >= 0.8) {
      suggestions.add('Upgrade to increase monthly booking capacity');
    }

    return suggestions;
  }
}

/// Provider for the subscription limit service
final subscriptionLimitServiceProvider = Provider<SubscriptionLimitService>((ref) {
  return SubscriptionLimitService(ref);
});









