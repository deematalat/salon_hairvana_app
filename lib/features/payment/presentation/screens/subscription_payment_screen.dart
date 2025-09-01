import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/services/stripe_payment_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../subscriptions/domain/entities/subscription_plan.dart' as sub;
import '../../../subscriptions/presentation/screens/subscriptions_screen.dart';
import 'payment_success_screen.dart';

class SubscriptionPaymentScreen extends ConsumerStatefulWidget {
  final sub.SubscriptionPlan plan;
  final String billingCycle;

  const SubscriptionPaymentScreen({
    Key? key,
    required this.plan,
    required this.billingCycle,
  }) : super(key: key);

  @override
  ConsumerState<SubscriptionPaymentScreen> createState() => _SubscriptionPaymentScreenState();
}

class _SubscriptionPaymentScreenState extends ConsumerState<SubscriptionPaymentScreen> {
  bool _isProcessingPayment = false;
  final StripePaymentService _stripePaymentService = StripePaymentService();
  final SecureStorageService _secureStorage = SecureStorageService.instance;

  Future<String?> _getSalonId() async {
    try {
      return await _secureStorage.getSelectedSalonId();
    } catch (e) {
      return null;
    }
  }

  void _showActiveSubscriptionDialog() {
    final theme = Theme.of(context);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: theme.primaryColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Active Subscription Found',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You already have an active subscription. You cannot purchase a new plan directly.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Text(
                'Instead, you can:',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.arrow_upward, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Upgrade to a higher plan',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.arrow_downward, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Downgrade to a lower plan',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.cancel, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cancel your current subscription first',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to subscription plans
              },
              child: Text(
                'View Plans',
                style: TextStyle(color: theme.primaryColor),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToSubscriptionManagement();
              },
              child: Text(
                'Manage Subscription',
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _navigateToSubscriptionManagement() {
    // Navigate to subscription management screen
    Navigator.of(context).pop(); // Close payment screen
    // Navigate back to subscriptions screen (which is the management screen)
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const SubscriptionsScreen(),
      ),
    );
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessingPayment = true;
    });

    try {
      final salonId = await _getSalonId();
      print('Got salonId: $salonId');
      if (salonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }

      // Process payment with Stripe payment sheet
      final success = await _stripePaymentService.processPaymentWithSheet(
        salonId: salonId,
        planId: widget.plan.id,
        billingCycle: widget.billingCycle,
      );

      if (success && mounted) {
        // Calculate the amount for success screen
        final amount = widget.billingCycle == 'yearly' 
            ? widget.plan.yearlyPriceAsDouble 
            : widget.plan.priceAsDouble;
        
        // Navigate to congratulations screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              plan: widget.plan,
              billingCycle: widget.billingCycle,
              amount: amount,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        // Check if this is an active subscription error
        final errorMessage = e.toString().toLowerCase();
        if (errorMessage.contains('already have an active subscription') || 
            errorMessage.contains('active subscription')) {
          _showActiveSubscriptionDialog();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingPayment = false;
        });
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = widget.billingCycle == 'yearly' 
        ? widget.plan.yearlyPriceAsDouble 
        : widget.plan.priceAsDouble;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Complete Payment'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subscription Summary Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Subscription Summary',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Plan:', style: theme.textTheme.bodyLarge),
                              Text(
                                widget.plan.name,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Billing:', style: theme.textTheme.bodyLarge),
                              Text(
                                '${widget.billingCycle.toUpperCase()}',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Amount:', style: theme.textTheme.bodyLarge),
                              Text(
                                '\$${amount.toStringAsFixed(2)}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Text(
                            widget.plan.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Features List
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Plan Features',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...widget.plan.features.map((feature) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: theme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    feature,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Payment Information
                  Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.security,
                                  color: theme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Secure Payment',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Your payment is processed securely through Stripe. We do not store your card information.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Payment Button
                  SizedBox(
                    width: double.infinity,
                    child: GradientButton(
                      onPressed: !_isProcessingPayment ? _processPayment : null,
                      text: _isProcessingPayment
                          ? 'Processing...'
                          : 'Pay \$${amount.toStringAsFixed(2)}',
                      isLoading: _isProcessingPayment,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Terms and Conditions
                  Text(
                    'By completing this purchase, you agree to our Terms of Service and Privacy Policy. Your subscription will automatically renew unless cancelled.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }
}
