import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../../../subscriptions/domain/entities/subscription_plan.dart';
import '../../../subscriptions/domain/entities/subscription_upgrade_response.dart';
import '../../../subscriptions/presentation/providers/subscription_plans_provider.dart';
import '../../domain/entities/upgrade_payment_intent.dart';
import '../../data/services/upgrade_payment_service.dart';
import 'payment_success_screen.dart';

class UpgradePaymentScreen extends ConsumerStatefulWidget {
  final SubscriptionUpgradeResponse upgradeResponse;
  final SubscriptionPlan targetPlan;
  final String upgradeType;

  const UpgradePaymentScreen({
    Key? key,
    required this.upgradeResponse,
    required this.targetPlan,
    required this.upgradeType,
  }) : super(key: key);

  @override
  ConsumerState<UpgradePaymentScreen> createState() => _UpgradePaymentScreenState();
}

class _UpgradePaymentScreenState extends ConsumerState<UpgradePaymentScreen> {
  bool _isProcessing = false;
  UpgradePaymentIntentResponse? _paymentIntentResponse;
  final UpgradePaymentService _paymentService = UpgradePaymentService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final upgradeData = widget.upgradeResponse.data!;
    final paymentData = upgradeData.paymentRequestData;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('${widget.upgradeType == 'upgrade' ? 'Upgrade' : 'Downgrade'} Payment'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payment summary card
            _buildPaymentSummaryCard(),
            
            const SizedBox(height: 32),
            
            // Payment method section
            _buildPaymentMethodSection(),
            
            const SizedBox(height: 40),
            
            // Payment terms
            _buildPaymentTerms(upgradeData),
            
            const SizedBox(height: 40),
            
            // Process payment button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        _getButtonText(upgradeData),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummaryCard() {
    final theme = Theme.of(context);
    final upgradeData = widget.upgradeResponse.data!;
    final paymentData = upgradeData.paymentRequestData;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.primaryColor.withOpacity(0.1),
            theme.primaryColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.upgradeType == 'upgrade' ? Icons.upgrade : Icons.keyboard_arrow_down,
                color: theme.primaryColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                '${widget.upgradeType == 'upgrade' ? 'Upgrade' : 'Downgrade'} Summary',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Plan change
          _buildSummaryRow(
            'From',
            upgradeData.currentPlan.name,
            '\$${upgradeData.currentPlan.price}/${paymentData.billingCycle}',
          ),
          
          const SizedBox(height: 8),
          
          _buildSummaryRow(
            'To',
            upgradeData.nextPlan.name,
            '\$${upgradeData.nextPlan.price}/${paymentData.billingCycle}',
          ),
          
          const Divider(height: 32),
          
          // Total cost
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                upgradeData.isUpgrade ? 'Amount Due' : 'Credit Applied',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                upgradeData.isUpgrade 
                    ? '\$${upgradeData.upgradeCost?.toStringAsFixed(2) ?? '0.00'}'
                    : '-\$${upgradeData.downgradeAdjustment?.toStringAsFixed(2) ?? '0.00'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: upgradeData.isUpgrade ? theme.primaryColor : Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String planName, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              planName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Text(
          price,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSection() {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Default payment method (placeholder)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.credit_card,
                    color: Colors.blue.shade700,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Default Payment Method',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Stripe will process your payment securely',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTerms(SubscriptionUpgradeData upgradeData) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Colors.blue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Payment Terms',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            upgradeData.isUpgrade
                ? '• Your new plan features will be available immediately after payment\n'
                  '• You will be charged the prorated amount for the remainder of your billing cycle\n'
                  '• Future billing will be at the new plan rate'
                : '• The downgrade will take effect immediately after confirmation\n'
                  '• You will receive a credit adjustment for the difference\n'
                  '• Future billing will be at the new lower rate',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue.shade700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // Step 1: Create payment intent (upgrade or downgrade)
      final notifier = ref.read(subscriptionPlansNotifierProvider.notifier);
      final upgradeData = widget.upgradeResponse.data!;
      
      UpgradePaymentIntentResponse paymentIntentResponse;
      if (upgradeData.isUpgrade) {
        paymentIntentResponse = await notifier.createUpgradePaymentIntent(
          upgradeData.paymentRequestData.toJson(),
        );
      } else {
        paymentIntentResponse = await notifier.createDowngradePaymentIntent(
          upgradeData.paymentRequestData.toJson(),
        );
      }

      if (!paymentIntentResponse.success || paymentIntentResponse.data == null) {
        throw Exception(paymentIntentResponse.message);
      }

      setState(() {
        _paymentIntentResponse = paymentIntentResponse;
      });

      // Step 2: Initialize Stripe payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntentResponse.data!.clientSecret,
          merchantDisplayName: 'Hairvana Salon Management',
          style: ThemeMode.system,
          appearance: const PaymentSheetAppearance(
            primaryButton: PaymentSheetPrimaryButtonAppearance(
              colors: PaymentSheetPrimaryButtonTheme(
                light: PaymentSheetPrimaryButtonThemeColors(
                  background: Color(0xFF6C63FF),
                ),
              ),
            ),
          ),
        ),
      );

      // Step 3: Present payment sheet
      await Stripe.instance.presentPaymentSheet();

      // Step 4: Payment successful - Stripe handles the confirmation
      // The backend should receive webhook notifications from Stripe
      print('🔍 DEBUG: Stripe payment completed successfully');
      print('🔍 DEBUG: Payment ID: ${paymentIntentResponse.data!.paymentId}');
      print('🔍 DEBUG: Payment Intent: ${paymentIntentResponse.data!.clientSecret.split('_secret_')[0]}');

      // Step 5: Navigate to success screen immediately
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => PaymentSuccessScreen(
              plan: widget.targetPlan,
              billingCycle: paymentIntentResponse.data!.billingCycle,
              isUpgrade: upgradeData.isUpgrade,
              amount: paymentIntentResponse.data!.amountAsDouble,
            ),
          ),
        );
      }
    } on StripeException catch (stripeError) {
      // Handle Stripe payment errors
      print('🔍 DEBUG: Stripe payment failed: ${stripeError.error.message}');

      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        String errorMessage = 'Payment failed';
        
        switch (stripeError.error.code) {
          case FailureCode.Canceled:
            errorMessage = 'Payment was cancelled';
            break;
          case FailureCode.Failed:
            errorMessage = 'Payment failed: ${stripeError.error.message}';
            break;
          case FailureCode.Timeout:
            errorMessage = 'Payment timed out. Please try again.';
            break;
          default:
            errorMessage = 'Payment failed: ${stripeError.error.message}';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (error) {
      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${error.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  String _getButtonText(SubscriptionUpgradeData upgradeData) {
    if (_paymentIntentResponse?.data != null) {
      return upgradeData.isUpgrade 
          ? 'Process Payment - \$${_paymentIntentResponse!.data!.amount}'
          : 'Confirm Downgrade - \$${_paymentIntentResponse!.data!.amount} Credit';
    }
    
    return upgradeData.isUpgrade
        ? 'Process Payment - \$${upgradeData.upgradeCost?.toStringAsFixed(2) ?? '0.00'}'
        : 'Confirm Downgrade - \$${upgradeData.downgradeAdjustment?.toStringAsFixed(2) ?? '0.00'} Credit';
  }
}
