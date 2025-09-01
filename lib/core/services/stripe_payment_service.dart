import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'secure_storage_service.dart';

class StripePaymentService {
  static final StripePaymentService _instance = StripePaymentService._internal();
  factory StripePaymentService() => _instance;
  StripePaymentService._internal();

  final SecureStorageService _secureStorage = SecureStorageService.instance;

  /// Create payment intent and initialize payment sheet
  Future<Map<String, dynamic>?> createPaymentIntent({
    required String salonId,
    required String planId,
    required String billingCycle,
  }) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      print('Creating payment intent with salonId: $salonId, planId: $planId, billingCycle: $billingCycle');
      print('API URL: ${ApiConfig.baseUrl}${ApiConfig.createPayment}');

      // Create payment intent with your backend
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.createPayment}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'salonId': salonId,
          'planId': planId,
          'billingCycle': billingCycle,
        }),
      );

      print('Payment intent response status: ${response.statusCode}');
      print('Payment intent response body: ${response.body}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to create payment intent');
        }
      } else {
        throw Exception('Failed to create payment intent. Status: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating payment intent: $e');
    }
  }

  /// Initialize and present Stripe payment sheet
  Future<bool> processPaymentWithSheet({
    required String salonId,
    required String planId,
    required String billingCycle,
  }) async {
    try {
      // Step 1: Create payment intent
      final paymentData = await createPaymentIntent(
        salonId: salonId,
        planId: planId,
        billingCycle: billingCycle,
      );

      if (paymentData == null) {
        throw Exception('Failed to create payment intent');
      }

      final clientSecret = paymentData['clientSecret'] as String;
      final amount = paymentData['amount'] as String;
      final currency = paymentData['currency'] as String;
      final planName = paymentData['plan']['name'] as String;

      // Step 2: Initialize payment sheet
      print('Initializing payment sheet with clientSecret: ${clientSecret.substring(0, 20)}...');
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          style: ThemeMode.system,
          merchantDisplayName: 'Salon Hairvana',
          customFlow: false,
          billingDetails: const BillingDetails(),
        ),
      );
      print('Payment sheet initialized successfully');

      // Step 3: Present payment sheet
      print('Presenting payment sheet...');
      await Stripe.instance.presentPaymentSheet();
      print('Payment sheet completed successfully');

      // Step 4: Confirm payment with backend (optional - Stripe will auto-confirm)
      await _confirmPaymentWithBackend(paymentData['paymentId']);

      return true;
    } on StripeException catch (e) {
      print('Stripe exception: ${e.error.code} - ${e.error.localizedMessage}');
      // Handle specific Stripe errors
      if (e.error.code == FailureCode.Canceled) {
        // User canceled the payment
        throw Exception('Payment was canceled');
      } else {
        throw Exception('Payment failed: ${e.error.localizedMessage}');
      }
    } catch (e) {
      print('General exception in payment processing: $e');
      throw Exception('Payment processing failed: $e');
    }
  }

  /// Confirm payment with backend after successful Stripe payment
  Future<void> _confirmPaymentWithBackend(String paymentId) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) return; // Skip if no token

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.confirmPayment}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'paymentId': paymentId,
        }),
      );

      if (response.statusCode != 200) {
        // Log error but don't throw - payment was successful on Stripe side
        print('Warning: Failed to confirm payment with backend: ${response.statusCode}');
      }
    } catch (e) {
      // Log error but don't throw - payment was successful on Stripe side
      print('Warning: Error confirming payment with backend: $e');
    }
  }

  /// Get readable error message from Stripe error
  String getErrorMessage(StripeException error) {
    switch (error.error.code) {
      case FailureCode.Canceled:
        return 'Payment was canceled';
      case FailureCode.Failed:
        return 'Payment failed. Please try again.';
      default:
        return error.error.localizedMessage ?? 'Payment failed. Please try again.';
    }
  }
}
