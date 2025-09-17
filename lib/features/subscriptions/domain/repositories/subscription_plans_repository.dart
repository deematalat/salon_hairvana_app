import '../entities/subscription_plan.dart';
import '../entities/current_salon_subscription.dart';
import '../entities/subscription_usage_data.dart';
import '../entities/billing_history.dart';
import '../entities/subscription_upgrade_response.dart';
import '../../../payment/domain/entities/upgrade_payment_intent.dart';

abstract class SubscriptionPlansRepository {
  Future<List<SubscriptionPlan>> getAllSubscriptionPlans();
  Future<SubscriptionPlan?> getSubscriptionPlanById(String planId);
  Future<CurrentSalonSubscription?> getCurrentSalonSubscription(String? salonId);
  Future<SubscriptionUsageData?> getSubscriptionUsage(String? salonId);
  Future<List<BillingHistory>> getBillingHistory(String? salonId);
  Future<SubscriptionUpgradeResponse> upgradeSubscription(String planId, String billingCycle);
  Future<SubscriptionUpgradeResponse> downgradeSubscription(String planId, String billingCycle);
  Future<UpgradePaymentIntentResponse> createUpgradePaymentIntent(Map<String, dynamic> paymentRequestData);
  Future<UpgradePaymentIntentResponse> createDowngradePaymentIntent(Map<String, dynamic> paymentRequestData);
  Future<Map<String, dynamic>> subscribe(String planId);
  Future<Map<String, dynamic>> createPayment(String planId);
  Future<Map<String, dynamic>> cancelSubscription();
}

