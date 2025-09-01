import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/subscription_plans_repository_impl.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/current_salon_subscription.dart';
import '../../domain/entities/subscription_usage_data.dart';
import '../../domain/entities/billing_history.dart';
import '../../domain/entities/subscription_upgrade_response.dart';
import '../../../payment/domain/entities/upgrade_payment_intent.dart';
import '../../domain/repositories/subscription_plans_repository.dart';
import '../../domain/usecases/get_all_subscription_plans.dart';
import '../../domain/usecases/subscribe_to_plan.dart';
import '../../domain/usecases/get_current_subscription.dart';
import '../../domain/usecases/get_subscription_usage.dart';
import '../../domain/usecases/get_billing_history.dart';

// Repository provider
final subscriptionPlansRepositoryProvider = Provider<SubscriptionPlansRepository>((ref) {
  return SubscriptionPlansRepositoryImpl();
});

// Use case providers
final getAllSubscriptionPlansProvider = Provider<GetAllSubscriptionPlans>((ref) {
  final repository = ref.watch(subscriptionPlansRepositoryProvider);
  return GetAllSubscriptionPlans(repository);
});

final subscribeToPlanProvider = Provider<SubscribeToPlan>((ref) {
  final repository = ref.watch(subscriptionPlansRepositoryProvider);
  return SubscribeToPlan(repository);
});

final getCurrentSubscriptionProvider = Provider<GetCurrentSubscription>((ref) {
  final repository = ref.watch(subscriptionPlansRepositoryProvider);
  return GetCurrentSubscription(repository);
});

final getSubscriptionUsageProvider = Provider<GetSubscriptionUsage>((ref) {
  final repository = ref.watch(subscriptionPlansRepositoryProvider);
  return GetSubscriptionUsage(repository);
});

final getBillingHistoryProvider = Provider<GetBillingHistory>((ref) {
  final repository = ref.watch(subscriptionPlansRepositoryProvider);
  return GetBillingHistory(repository);
});

// State notifier for subscription plans
class SubscriptionPlansNotifier extends StateNotifier<AsyncValue<List<SubscriptionPlan>>> {
  final GetAllSubscriptionPlans _getAllSubscriptionPlans;
  final SubscribeToPlan _subscribeToPlan;
  final SubscriptionPlansRepository _repository;

  SubscriptionPlansNotifier(
    this._getAllSubscriptionPlans, 
    this._subscribeToPlan, 
    this._repository
  ) : super(const AsyncValue.loading());

  Future<void> loadSubscriptionPlans() async {
    state = const AsyncValue.loading();
    try {
      final plans = await _getAllSubscriptionPlans();
      state = AsyncValue.data(plans);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> subscribeToPlan(String planId) async {
    try {
      await _subscribeToPlan(planId);
      // Optionally reload plans after subscription
      await loadSubscriptionPlans();
    } catch (error) {
      // Handle error silently in production or show user feedback
      rethrow;
    }
  }

  Future<SubscriptionUpgradeResponse> upgradeSubscription(String planId, String billingCycle) async {
    try {
      final upgradeResponse = await _repository.upgradeSubscription(planId, billingCycle);
      return upgradeResponse;
    } catch (error) {
      rethrow;
    }
  }

  Future<SubscriptionUpgradeResponse> downgradeSubscription(String planId, String billingCycle) async {
    try {
      final downgradeResponse = await _repository.downgradeSubscription(planId, billingCycle);
      return downgradeResponse;
    } catch (error) {
      rethrow;
    }
  }

  Future<UpgradePaymentIntentResponse> createUpgradePaymentIntent(Map<String, dynamic> paymentRequestData) async {
    try {
      final paymentIntent = await _repository.createUpgradePaymentIntent(paymentRequestData);
      return paymentIntent;
    } catch (error) {
      rethrow;
    }
  }

  Future<UpgradePaymentIntentResponse> createDowngradePaymentIntent(Map<String, dynamic> paymentRequestData) async {
    try {
      final paymentIntent = await _repository.createDowngradePaymentIntent(paymentRequestData);
      return paymentIntent;
    } catch (error) {
      rethrow;
    }
  }
}

// State notifier provider
final subscriptionPlansNotifierProvider = StateNotifierProvider<SubscriptionPlansNotifier, AsyncValue<List<SubscriptionPlan>>>((ref) {
  final getAllSubscriptionPlans = ref.watch(getAllSubscriptionPlansProvider);
  final subscribeToPlan = ref.watch(subscribeToPlanProvider);
  final repository = ref.watch(subscriptionPlansRepositoryProvider);
  return SubscriptionPlansNotifier(getAllSubscriptionPlans, subscribeToPlan, repository);
});

// Current subscription provider - no longer requires salon ID parameter (owner-based)
final currentSubscriptionProvider = FutureProvider.family<CurrentSalonSubscription?, String?>((ref, salonId) async {
  final getCurrentSubscription = ref.watch(getCurrentSubscriptionProvider);
  return await getCurrentSubscription(salonId);
});

// Owner-based current subscription provider (new)
final ownerCurrentSubscriptionProvider = FutureProvider<CurrentSalonSubscription?>((ref) async {
  final getCurrentSubscription = ref.watch(getCurrentSubscriptionProvider);
  return await getCurrentSubscription();
});

// Subscription usage provider - no longer requires salon ID parameter (owner-based)
final subscriptionUsageProvider = FutureProvider.family<SubscriptionUsageData?, String?>((ref, salonId) async {
  final getSubscriptionUsage = ref.watch(getSubscriptionUsageProvider);
  return await getSubscriptionUsage(salonId);
});

// Owner-based subscription usage provider (new)
final ownerSubscriptionUsageProvider = FutureProvider<SubscriptionUsageData?>((ref) async {
  final getSubscriptionUsage = ref.watch(getSubscriptionUsageProvider);
  return await getSubscriptionUsage();
});

// Billing history provider - no longer requires salon ID parameter (owner-based)
final billingHistoryProvider = FutureProvider.family<List<BillingHistory>, String?>((ref, salonId) async {
  final getBillingHistory = ref.watch(getBillingHistoryProvider);
  return await getBillingHistory(salonId);
});

// Owner-based billing history provider (new)
final ownerBillingHistoryProvider = FutureProvider<List<BillingHistory>>((ref) async {
  final getBillingHistory = ref.watch(getBillingHistoryProvider);
  return await getBillingHistory();
});

