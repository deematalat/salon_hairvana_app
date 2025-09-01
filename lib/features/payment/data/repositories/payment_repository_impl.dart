import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;
import '../../../../core/config/api_config.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/payment_intent.dart';
import '../../domain/repositories/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final SecureStorageService _secureStorage = SecureStorageService.instance;

  @override
  Future<List<PaymentMethod>> getPaymentMethods() async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/payment-methods'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> methods = data['data'] ?? [];
        return methods.map((method) => PaymentMethod.fromJson(method)).toList();
      } else {
        throw Exception('Failed to load payment methods');
      }
    } catch (e) {
      throw Exception('Error fetching payment methods: $e');
    }
  }

  @override
  Future<PaymentMethod> addPaymentMethod({
    required String cardNumber,
    required String expiryMonth,
    required String expiryYear,
    required String cvc,
    required String holderName,
  }) async {
    try {
      // Create payment method with Stripe
      final paymentMethod = await stripe.Stripe.instance.createPaymentMethod(
        params: stripe.PaymentMethodParams.card(
          paymentMethodData: stripe.PaymentMethodData(
            billingDetails: stripe.BillingDetails(
              name: holderName,
            ),
          ),
        ),
      );

      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      // Save payment method to backend
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/payment-methods'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'stripePaymentMethodId': paymentMethod.id,
          'holderName': holderName,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return PaymentMethod.fromJson(data['data']);
      } else {
        throw Exception('Failed to save payment method');
      }
    } catch (e) {
      throw Exception('Error adding payment method: $e');
    }
  }

  @override
  Future<PaymentIntent> createPaymentIntent({
    required double amount,
    required String currency,
    required String planId,
    required String planName,
    required String billingPeriod,
    String? paymentMethodId,
  }) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.createPayment}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'planId': planId,
          'billingCycle': billingPeriod,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return PaymentIntent.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Failed to create payment intent');
        }
      } else {
        throw Exception('Failed to create payment intent');
      }
    } catch (e) {
      throw Exception('Error creating payment intent: $e');
    }
  }

  @override
  Future<PaymentIntent> confirmPayment({
    required String paymentIntentId,
    required String paymentMethodId,
  }) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.confirmPayment}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'paymentId': paymentIntentId,
          'paymentMethodId': paymentMethodId,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return PaymentIntent.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Payment confirmation failed');
        }
      } else {
        throw Exception('Failed to confirm payment');
      }
    } catch (e) {
      throw Exception('Error confirming payment: $e');
    }
  }

  @override
  Future<void> deletePaymentMethod(String paymentMethodId) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/payment-methods/$paymentMethodId'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete payment method');
      }
    } catch (e) {
      throw Exception('Error deleting payment method: $e');
    }
  }

  // New method for processing subscription payments with Stripe
  Future<bool> processStripePayment({
    required String clientSecret,
    required String paymentMethodId,
  }) async {
    try {
      // Confirm payment with Stripe
      await stripe.Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: stripe.PaymentMethodParams.card(
          paymentMethodData: stripe.PaymentMethodData(),
        ),
      );

      return true;
    } on stripe.StripeException catch (e) {
      throw Exception('Stripe payment failed: ${e.error.localizedMessage}');
    } catch (e) {
      throw Exception('Payment processing failed: $e');
    }
  }
} 