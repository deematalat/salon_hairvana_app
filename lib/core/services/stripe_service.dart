import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../config/api_config.dart';

class StripeService {
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;

    try {
      Stripe.publishableKey = ApiConfig.stripePublishableKey;
      await Stripe.instance.applySettings();
      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize Stripe: $e');
    }
  }

  static bool get isInitialized => _isInitialized;

  static Future<PaymentMethod> createPaymentMethod({
    required String holderName,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized');
    }

    try {
      return await Stripe.instance.createPaymentMethod(
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: holderName,
            ),
          ),
        ),
      );
    } catch (e) {
      throw Exception('Failed to create payment method: $e');
    }
  }

  static Future<void> confirmPayment({
    required String clientSecret,
    PaymentMethodParams? paymentMethodData,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized');
    }

    try {
      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: paymentMethodData,
      );
    } catch (e) {
      throw Exception('Failed to confirm payment: $e');
    }
  }

  static Future<void> initPaymentSheet({
    required String clientSecret,
    String? merchantDisplayName,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized');
    }

    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantDisplayName ?? 'Salon Hairvana',
          style: ThemeMode.system,
          billingDetails: const BillingDetails(),
        ),
      );
    } catch (e) {
      throw Exception('Failed to initialize payment sheet: $e');
    }
  }

  static Future<void> presentPaymentSheet() async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized');
    }

    try {
      await Stripe.instance.presentPaymentSheet();
    } catch (e) {
      throw Exception('Failed to present payment sheet: $e');
    }
  }
}

