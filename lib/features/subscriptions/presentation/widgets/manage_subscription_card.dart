import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/current_salon_subscription.dart';
import '../../domain/entities/subscription_upgrade_response.dart';
import '../providers/subscription_plans_provider.dart';
import '../screens/upgrade_subscription_screen.dart';
import '../screens/billing_history_screen.dart';
import '../screens/subscription_usage_screen.dart';

class ManageSubscriptionCard extends ConsumerStatefulWidget {
  final SubscriptionPlan plan;
  final CurrentSalonSubscription? currentSubscription;
  final VoidCallback? onTap;

  const ManageSubscriptionCard({
    Key? key,
    required this.plan,
    this.currentSubscription,
    this.onTap,
  }) : super(key: key);

  @override
  ConsumerState<ManageSubscriptionCard> createState() => _ManageSubscriptionCardState();
}

class _ManageSubscriptionCardState extends ConsumerState<ManageSubscriptionCard> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCurrentPlan =
        (widget.currentSubscription?.isActive == true) &&
        (widget.currentSubscription?.plan.id == widget.plan.id);
    final canUpgrade = _canUpgrade();
    final canDowngrade = _canDowngrade();
    
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: isCurrentPlan 
            ? Border.all(color: theme.primaryColor, width: 2)
            : null,
        ),
        child: Column(
          children: [
            // Header with gradient
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getGradientColors(widget.plan.name),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Current plan badge
                  if (isCurrentPlan)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'CURRENT PLAN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (isCurrentPlan) const SizedBox(height: 12),
                  
                  // Plan name
                  Text(
                    widget.plan.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Description
                  Text(
                    widget.plan.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  
                  // Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${widget.plan.price}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '/month',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  
                  // Yearly price
                  if (widget.plan.yearlyPriceAsDouble > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'or \$${widget.plan.yearlyPrice}/year (save ${_calculateSavings()}%)',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Limits section
                  _buildLimitsSection(context),
                  const SizedBox(height: 24),
                  
                  // Features section
                  _buildFeaturesSection(context),
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  _buildActionButtons(context, isCurrentPlan, canUpgrade, canDowngrade),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isCurrentPlan, bool canUpgrade, bool canDowngrade) {
    if (isCurrentPlan) {
      return Column(
        children: [
          // Current plan indicator with note
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Current Plan',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                if (widget.currentSubscription?.note != null && 
                    widget.currentSubscription!.note!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.currentSubscription!.note!,
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Manage subscription button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showManageOptions(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Manage Subscription',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (canUpgrade) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isLoading ? null : () => _handleUpgrade(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.upgrade, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Upgrade to ${widget.plan.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
        ),
      );
    } else if (canDowngrade) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: _isLoading ? null : () => _handleDowngrade(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.orange,
            side: const BorderSide(color: Colors.orange),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.keyboard_arrow_down, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Downgrade to ${widget.plan.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
        ),
      );
    } else {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isLoading ? null : () => _handleSubscribe(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: _getButtonColor(widget.plan.name),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'Subscribe Now',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
        ),
      );
    }
  }

  Widget _buildLimitsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Plan Limits',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildLimitRow('Stylists', widget.plan.staffLimitText),
        _buildLimitRow('Bookings/Month', widget.plan.bookingsLimitText),
        _buildLimitRow('Locations', widget.plan.locationsLimitText),
      ],
    );
  }

  Widget _buildLimitRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$label: $value',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Features',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...widget.plan.features.map((feature) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check,
                color: Colors.green,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  feature,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        )).toList(),
      ],
    );
  }

  bool _canUpgrade() {
    if (widget.currentSubscription == null) return false;
    final currentPrice = widget.currentSubscription!.plan.priceAsDouble;
    final targetPrice = widget.plan.priceAsDouble;
    return targetPrice > currentPrice;
  }

  bool _canDowngrade() {
    if (widget.currentSubscription == null) return false;
    final currentPrice = widget.currentSubscription!.plan.priceAsDouble;
    final targetPrice = widget.plan.priceAsDouble;
    return targetPrice < currentPrice;
  }

  Future<void> _handleUpgrade(BuildContext context) async {
    final billingCycle = await _showBillingCycleDialog(context);
    if (billingCycle == null) return;

    _navigateToUpgradeScreen(context, 'upgrade', billingCycle);
  }

  Future<void> _handleDowngrade(BuildContext context) async {
    final billingCycle = await _showBillingCycleDialog(context);
    if (billingCycle == null) return;

    _navigateToUpgradeScreen(context, 'downgrade', billingCycle);
  }

  Future<void> _handleSubscribe(BuildContext context) async {
    // Handle new subscription logic here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('New subscription flow not implemented yet'),
      ),
    );
  }

  void _navigateToUpgradeScreen(BuildContext context, String action, String billingCycle) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UpgradeSubscriptionScreen(
          targetPlan: widget.plan,
          currentSubscription: widget.currentSubscription!,
          upgradeType: action,
          billingCycle: billingCycle,
        ),
      ),
    );
  }

  Future<String?> _showBillingCycleDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Text(
            'Choose Billing Cycle',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.calendar_month, color: theme.primaryColor),
                title: const Text('Monthly'),
                subtitle: Text('Billed every month - \$${widget.plan.price}'),
                onTap: () => Navigator.of(context).pop('monthly'),
              ),
              if (widget.plan.yearlyPriceAsDouble > 0)
                ListTile(
                  leading: Icon(Icons.calendar_today, color: theme.primaryColor),
                  title: const Text('Yearly'),
                  subtitle: Text('Billed annually - \$${widget.plan.yearlyPrice} (Save ${_calculateSavings()}%)'),
                  onTap: () => Navigator.of(context).pop('yearly'),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showManageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Manage Your Subscription',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text('View Billing History'),
                subtitle: const Text('View your payment history and invoices'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _navigateToBillingHistory(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.analytics),
                title: const Text('Usage Statistics'),
                subtitle: const Text('View your current plan usage'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _navigateToUsageScreen(context);
                },
              ),
              if (widget.currentSubscription?.isActive == true)
                ListTile(
                  leading: const Icon(Icons.cancel),
                  title: const Text('Cancel Subscription'),
                  subtitle: const Text('Cancel your current subscription'),
                  textColor: Colors.red,
                  iconColor: Colors.red,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showCancelConfirmation(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToBillingHistory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const BillingHistoryScreen(),
      ),
    );
  }

  void _navigateToUsageScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SubscriptionUsageScreen(),
      ),
    );
  }

  void _showCancelConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Subscription'),
        content: const Text(
          'Are you sure you want to cancel your subscription? '
          'You will lose access to premium features at the end of your current billing period.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Keep Subscription'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : () {
              Navigator.pop(dialogContext);
              _handleCancelSubscription(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: _isLoading 
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Cancel Subscription'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCancelSubscription(BuildContext context) async {
    // Guard against cancelling when there is no active subscription
    if (widget.currentSubscription?.isActive != true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No active subscription to cancel.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(subscriptionPlansRepositoryProvider);
      final result = await repository.cancelSubscription();
      
      if (result['success'] == true) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Subscription cancelled successfully'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Refresh subscription data
          ref.invalidate(ownerCurrentSubscriptionProvider);
        }
      } else {
        throw Exception(result['message'] ?? 'Failed to cancel subscription');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel subscription: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<Color> _getGradientColors(String planName) {
    final name = planName.toLowerCase();
    if (name.contains('basic')) {
      return [const Color(0xFF667eea), const Color(0xFF764ba2)];
    } else if (name.contains('standard') || name.contains('pro')) {
      return [const Color(0xFFf093fb), const Color(0xFFf5576c)];
    } else if (name.contains('premium') || name.contains('elite')) {
      return [const Color(0xFF4facfe), const Color(0xFF00f2fe)];
    } else {
      return [const Color(0xFF667eea), const Color(0xFF764ba2)];
    }
  }

  Color _getButtonColor(String planName) {
    final name = planName.toLowerCase();
    if (name.contains('basic')) {
      return const Color(0xFF667eea);
    } else if (name.contains('standard') || name.contains('pro')) {
      return const Color(0xFFf093fb);
    } else if (name.contains('premium') || name.contains('elite')) {
      return const Color(0xFF4facfe);
    } else {
      return const Color(0xFF667eea);
    }
  }

  int _calculateSavings() {
    final monthlyPrice = widget.plan.priceAsDouble;
    final yearlyPrice = widget.plan.yearlyPriceAsDouble;
    if (monthlyPrice > 0 && yearlyPrice > 0) {
      final yearlyTotal = monthlyPrice * 12;
      final savings = ((yearlyTotal - yearlyPrice) / yearlyTotal * 100).round();
      return savings;
    }
    return 0;
  }
}

