import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/config/api_config.dart';
import '../../domain/repositories/subscription_plans_repository.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/current_salon_subscription.dart';
import '../../domain/entities/subscription_usage_data.dart';
import '../../domain/entities/billing_history.dart';
import '../../domain/entities/subscription_upgrade_response.dart';
import '../../../payment/domain/entities/upgrade_payment_intent.dart';

class SubscriptionPlansRepositoryImpl implements SubscriptionPlansRepository {
  final ApiService _apiService = ApiService.instance;
  final SecureStorageService _secureStorage = SecureStorageService.instance;

  @override
  Future<List<SubscriptionPlan>> getAllSubscriptionPlans() async {
    try {
      final url = '${ApiConfig.baseUrl}${ApiConfig.subscriptionPlans}';
      print('🔍 DEBUG: Calling subscription plans API: $url');
      
      final response = await _apiService.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> plansData = responseData['data'];
          print('🔍 DEBUG: Received ${plansData.length} plans from API');
          
          final plans = plansData
              .map((planJson) => SubscriptionPlan.fromJson(planJson))
              .where((plan) => plan.isActive) // Only return active plans
              .toList();
          
          print('🔍 DEBUG: Returning ${plans.length} active plans');
          for (var plan in plans) {
            print('🔍 DEBUG: Plan: ${plan.name} - Monthly: \$${plan.price}, Yearly: \$${plan.yearlyPrice}');
          }
          
          return plans;
        } else {
          print('🔍 DEBUG: API Error - Success: ${responseData['success']}, Message: ${responseData['message']}');
          throw Exception('Failed to load subscription plans: ${responseData['message'] ?? 'Unknown error'}');
        }
      } else {
        print('🔍 DEBUG: HTTP Error - Status Code: ${response.statusCode}, Body: ${response.body}');
        throw Exception('Failed to load subscription plans: HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('🔍 DEBUG: Exception caught: $e');
      throw Exception('Failed to load subscription plans: $e');
    }
  }

  @override
  Future<SubscriptionPlan?> getSubscriptionPlanById(String planId) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.subscriptionPlans}/$planId',
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          return SubscriptionPlan.fromJson(responseData['data']);
        } else {
          throw Exception('Failed to load subscription plan: ${responseData['message'] ?? 'Unknown error'}');
        }
      } else if (response.statusCode == 404) {
        return null; // Plan not found
      } else {
        throw Exception('Failed to load subscription plan: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load subscription plan: $e');
    }
  }

  @override
  Future<CurrentSalonSubscription?> getCurrentSalonSubscription(String? salonId) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      // Updated to use owner-based endpoint
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.currentSubscription}/'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          return CurrentSalonSubscription.fromJson(responseData['data']);
        } else {
          throw Exception('Failed to get current subscription: ${responseData['message'] ?? 'Unknown error'}');
        }
      } else if (response.statusCode == 404) {
        return null; // No subscription found
      } else {
        throw Exception('Failed to get current subscription: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to get current subscription: $e');
    }
  }

  @override
  Future<SubscriptionUsageData?> getSubscriptionUsage(String? salonId) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      // Updated to use owner-based endpoint
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.subscriptionUsage}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          // The API response has the correct structure already
          return SubscriptionUsageData.fromJson(responseData['data']);
        } else {
          throw Exception('Failed to get subscription usage: ${responseData['message'] ?? 'Unknown error'}');
        }
      } else if (response.statusCode == 404) {
        return null; // No subscription found
      } else {
        throw Exception('Failed to get subscription usage: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to get subscription usage: $e');
    }
  }

  @override
  Future<SubscriptionUpgradeResponse> upgradeSubscription(String planId, String billingCycle) async {
    try {
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.subscriptions}/upgrade',
        body: {
          'planId': planId,
          'billingCycle': billingCycle,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return SubscriptionUpgradeResponse.fromJson(responseData);
      } else {
        throw Exception('Failed to upgrade subscription: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to upgrade subscription: $e');
    }
  }

  @override
  Future<SubscriptionUpgradeResponse> downgradeSubscription(String planId, String billingCycle) async {
    try {
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.subscriptions}/downgrade',
        body: {
          'planId': planId,
          'billingCycle': billingCycle,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return SubscriptionUpgradeResponse.fromJson(responseData);
      } else {
        throw Exception('Failed to downgrade subscription: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to downgrade subscription: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> subscribe(String planId) async {
    try {
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.subscriptions}/subscribe',
        body: {'plan_id': planId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to subscribe: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to subscribe: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> createPayment(String planId) async {
    try {
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.subscriptions}/payment',
        body: {'plan_id': planId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to create payment: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  @override
  Future<UpgradePaymentIntentResponse> createUpgradePaymentIntent(Map<String, dynamic> paymentRequestData) async {
    try {
      print('🔍 DEBUG: Creating upgrade payment intent');
      print('🔍 DEBUG: URL: ${ApiConfig.baseUrl}${ApiConfig.createUpgradeIntent}');
      print('🔍 DEBUG: Request Data: $paymentRequestData');
      
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.createUpgradeIntent}',
        body: paymentRequestData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return UpgradePaymentIntentResponse.fromJson(responseData);
      } else {
        throw Exception('Failed to create upgrade payment intent: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create upgrade payment intent: $e');
    }
  }

  @override
  Future<UpgradePaymentIntentResponse> createDowngradePaymentIntent(Map<String, dynamic> paymentRequestData) async {
    try {
      print('🔍 DEBUG: Creating downgrade payment intent');
      print('🔍 DEBUG: URL: ${ApiConfig.baseUrl}${ApiConfig.createDowngradeIntent}');
      print('🔍 DEBUG: Request Data: $paymentRequestData');
      
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.createDowngradeIntent}',
        body: paymentRequestData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return UpgradePaymentIntentResponse.fromJson(responseData);
      } else {
        throw Exception('Failed to create downgrade payment intent: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create downgrade payment intent: $e');
    }
  }

  @override
  Future<List<BillingHistory>> getBillingHistory(String? salonId) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      // Updated to use owner-based endpoint
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.billingHistory}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final bool success = responseData['success'] == true;
        final String message = (responseData['message'] ?? '').toString().toLowerCase();

        if (success && responseData['data'] is List) {
          final List<dynamic> historyData = responseData['data'];
          return historyData.map((json) => BillingHistory.fromJson(json)).toList();
        }

        // Treat no-subscription / no-history responses as empty list
        if (message.contains('no active subscription') ||
            message.contains('no billing history') ||
            message.contains('no transaction') ||
            responseData['data'] == null) {
          return <BillingHistory>[];
        }

        throw Exception('Failed to load billing history: ${responseData['message'] ?? 'Unknown error'}');
      } else if (response.statusCode == 404) {
        // Not found → no billing history yet
        return <BillingHistory>[];
      } else {
        throw Exception('Failed to load billing history: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load billing history: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> cancelSubscription() async {
    try {
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.subscriptions}/cancel',
        body: {},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to cancel subscription: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to cancel subscription: $e');
    }
  }


}

