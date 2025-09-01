import '../entities/payment_intent.dart';
import '../repositories/payment_repository.dart';
import '../../data/repositories/payment_repository_impl.dart';

class ProcessSubscriptionPayment {
  final PaymentRepository repository;

  ProcessSubscriptionPayment(this.repository);

  Future<PaymentIntent> call({
    required String planId,
    required String billingCycle, // 'monthly' or 'yearly'
  }) async {
    // Create payment intent for subscription
    final paymentIntent = await repository.createPaymentIntent(
      amount: 0.0, // Amount will be determined by the backend based on plan
      currency: 'usd',
      planId: planId,
      planName: '', // Will be populated by backend
      billingPeriod: billingCycle,
    );

    return paymentIntent;
  }

  Future<bool> confirmSubscriptionPayment({
    required String clientSecret,
    required String paymentMethodId,
  }) async {
    try {
      // Process payment with Stripe
      if (repository is PaymentRepositoryImpl) {
        final repo = repository as PaymentRepositoryImpl;
        return await repo.processStripePayment(
          clientSecret: clientSecret,
          paymentMethodId: paymentMethodId,
        );
      }
      return false;
    } catch (e) {
      throw Exception('Failed to process subscription payment: $e');
    }
  }
}
