import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/current_salon_subscription.dart';
import '../../domain/entities/subscription_upgrade_response.dart';
import '../providers/subscription_plans_provider.dart';
import '../../../payment/presentation/screens/upgrade_payment_screen.dart';

class UpgradeSubscriptionScreen extends ConsumerStatefulWidget {
  final SubscriptionPlan targetPlan;
  final CurrentSalonSubscription currentSubscription;
  final String upgradeType; // 'upgrade' or 'downgrade'
  final String billingCycle;

  const UpgradeSubscriptionScreen({
    Key? key,
    required this.targetPlan,
    required this.currentSubscription,
    required this.upgradeType,
    required this.billingCycle,
  }) : super(key: key);

  @override
  ConsumerState<UpgradeSubscriptionScreen> createState() => _UpgradeSubscriptionScreenState();
}

class _UpgradeSubscriptionScreenState extends ConsumerState<UpgradeSubscriptionScreen> {
  bool _isLoading = false;
  SubscriptionUpgradeResponse? _upgradeResponse;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeUpgrade();
    });
  }

  Future<void> _initializeUpgrade() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final notifier = ref.read(subscriptionPlansNotifierProvider.notifier);
      
      SubscriptionUpgradeResponse upgradeResponse;
      if (widget.upgradeType == 'upgrade') {
        upgradeResponse = await notifier.upgradeSubscription(
          widget.targetPlan.id,
          widget.billingCycle,
        );
      } else {
        upgradeResponse = await notifier.downgradeSubscription(
          widget.targetPlan.id,
          widget.billingCycle,
        );
      }

      setState(() {
        _upgradeResponse = upgradeResponse;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize ${widget.upgradeType}: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('${widget.upgradeType == 'upgrade' ? 'Upgrade' : 'Downgrade'} Subscription'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _upgradeResponse == null
              ? const Center(child: Text('Failed to load upgrade information'))
              : _buildUpgradeContent(),
    );
  }

  Widget _buildUpgradeContent() {
    final theme = Theme.of(context);
    final upgradeData = _upgradeResponse!.data!;
    final isUpgrade = widget.upgradeType == 'upgrade';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Success message
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Icon(
                  isUpgrade ? Icons.upgrade : Icons.keyboard_arrow_down,
                  color: Colors.green,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  _upgradeResponse!.message,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Plan comparison
          _buildPlanComparison(upgradeData),
          
          const SizedBox(height: 32),
          
          // Cost breakdown
          upgradeData.isUpgrade 
              ? _buildCostBreakdown(upgradeData)
              : _buildDowngradeBreakdown(upgradeData),
          
          const SizedBox(height: 32),
          
          // Billing cycle info
          _buildBillingInfo(upgradeData),
          
          const SizedBox(height: 40),
          
          // Continue button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _proceedToPayment(),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                upgradeData.isUpgrade ? 'Continue to Payment' : 'Confirm Downgrade',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Cancel button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanComparison(SubscriptionUpgradeData upgradeData) {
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
            'Plan Change Summary',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Current plan
          _buildPlanRow(
            'Current Plan',
            upgradeData.currentPlan.name,
            '\$${upgradeData.currentPlan.price}',
            Colors.grey,
          ),
          
          const SizedBox(height: 8),
          
          // Arrow
          Center(
            child: Icon(
              widget.upgradeType == 'upgrade' 
                  ? Icons.keyboard_arrow_up 
                  : Icons.keyboard_arrow_down,
              color: widget.upgradeType == 'upgrade' 
                  ? Colors.green 
                  : Colors.orange,
              size: 32,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // New plan
          _buildPlanRow(
            'New Plan',
            upgradeData.nextPlan.name,
            '\$${upgradeData.nextPlan.price}',
            widget.upgradeType == 'upgrade' ? Colors.green : Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildPlanRow(String label, String planName, String price, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 40,
          color: color,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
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
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCostBreakdown(SubscriptionUpgradeData upgradeData) {
    final theme = Theme.of(context);
    final isUpgrade = widget.upgradeType == 'upgrade';
    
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
            'Cost Breakdown',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          _buildCostRow(
            'Current Amount',
            '\$${upgradeData.paymentRequestData.currentAmount}',
            false,
          ),
          
          _buildCostRow(
            'New Amount',
            '\$${upgradeData.paymentRequestData.newAmount}',
            false,
          ),
          
          const Divider(height: 32),
          
          _buildCostRow(
            isUpgrade ? 'Upgrade Cost' : 'Credit Applied',
            '${isUpgrade ? '' : '-'}\$${upgradeData.upgradeCost?.toStringAsFixed(2) ?? '0.00'}',
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildDowngradeBreakdown(SubscriptionUpgradeData upgradeData) {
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
            'Downgrade Adjustment',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          _buildCostRow(
            'Current Plan Cost',
            '\$${upgradeData.paymentRequestData.currentAmount}',
            false,
          ),
          
          _buildCostRow(
            'New Plan Cost',
            '\$${upgradeData.paymentRequestData.newAmount}',
            false,
          ),
          
          const Divider(height: 32),
          
          _buildCostRow(
            'Credit Adjustment',
            '-\$${upgradeData.downgradeAdjustment?.toStringAsFixed(2) ?? '0.00'}',
            true,
          ),
          
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.orange.shade700,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'You will receive a credit for the difference. The downgrade will take effect immediately.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostRow(String label, String amount, bool isBold) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingInfo(SubscriptionUpgradeData upgradeData) {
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
            'Billing Information',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: theme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Billing Cycle',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      upgradeData.billingCycle.toUpperCase(),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Colors.blue,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                              child: Text(
              upgradeData.isUpgrade
                  ? 'Your new plan features will be available immediately after payment.'
                  : 'The downgrade will take effect immediately and you will receive a credit adjustment.',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
              ),
            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _proceedToPayment() {
    if (_upgradeResponse?.data?.paymentRequestData != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => UpgradePaymentScreen(
            upgradeResponse: _upgradeResponse!,
            targetPlan: widget.targetPlan,
            upgradeType: widget.upgradeType,
          ),
        ),
      );
    }
  }
}

