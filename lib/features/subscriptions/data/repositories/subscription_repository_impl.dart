import '../../domain/entities/salon_subscription.dart';
import '../../domain/repositories/subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  @override
  Future<List<SalonSubscription>> getAvailableSubscriptions() async {
    // This is deprecated - use SubscriptionPlansRepositoryImpl for real API calls
    // Return empty list to avoid static data interference
    return [];
  }

  @override
  Future<void> subscribeToSalon(String salonId) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 300));
    // Subscription logic would be implemented here
  }

  @override
  Future<List<SalonSubscription>> getSubscribedSalons() async {
    // For now, return empty list - this would be implemented based on user's subscriptions
    return [];
  }
} 