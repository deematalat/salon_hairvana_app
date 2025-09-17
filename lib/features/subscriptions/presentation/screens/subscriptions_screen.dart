import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/subscription_plans_provider.dart';
import '../widgets/subscription_plan_card.dart';
import 'subscription_plan_detail_screen.dart';
import '../../../payment/presentation/screens/subscription_payment_screen.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  String? _loadingPlanId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(subscriptionPlansNotifierProvider.notifier).loadSubscriptionPlans();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subscriptionPlansState = ref.watch(subscriptionPlansNotifierProvider);
    final selectedSalon = ref.watch(selectedSalonProvider);
    
    // Watch current subscription using owner-based provider
    final currentSubscriptionAsync = ref.watch(ownerCurrentSubscriptionProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh subscriptions data and current subscription
          await ref.read(subscriptionPlansNotifierProvider.notifier).loadSubscriptionPlans();
          ref.invalidate(ownerCurrentSubscriptionProvider);
        },
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: theme.appBarTheme.backgroundColor,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Subscription Plans',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.headlineSmall?.color,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.primaryColor.withOpacity(0.1),
                        theme.primaryColor.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),

            // Content
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: subscriptionPlansState.when(
                data: (plans) => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final plan = plans[index];
                      
                      return currentSubscriptionAsync.when(
                        data: (currentSubscription) {
                          final isCurrentPlan =
                              (currentSubscription?.isActive == true) &&
                              (currentSubscription?.plan.id == plan.id);
                          final isLoading = _loadingPlanId == plan.id;
                          
                          return SubscriptionPlanCard(
                            plan: plan,
                            isCurrentPlan: isCurrentPlan,
                            isLoading: isLoading,
                            currentSubscription: currentSubscription,
                            onSubscribe: () => _handleSubscribe(plan.id),
                            onTap: () => _navigateToPlanDetail(plan.id),
                          );
                        },
                        loading: () => SubscriptionPlanCard(
                          plan: plan,
                          isLoading: _loadingPlanId == plan.id,
                          onSubscribe: () => _handleSubscribe(plan.id),
                          onTap: () => _navigateToPlanDetail(plan.id),
                        ),
                        error: (error, stack) => SubscriptionPlanCard(
                          plan: plan,
                          isLoading: _loadingPlanId == plan.id,
                          onSubscribe: () => _handleSubscribe(plan.id),
                          onTap: () => _navigateToPlanDetail(plan.id),
                        ),
                      );
                    },
                    childCount: plans.length,
                  ),
                ),
                loading: () => const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
                error: (error, stack) => SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load subscription plans',
                            style: theme.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            error.toString(),
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              ref.read(subscriptionPlansNotifierProvider.notifier).loadSubscriptionPlans();
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubscribe(String planId) async {
    setState(() {
      _loadingPlanId = planId;
    });

    try {
      // Get the plan details
      final plansState = ref.read(subscriptionPlansNotifierProvider);
      final plan = plansState.when(
        data: (plans) => plans.firstWhere((p) => p.id == planId),
        loading: () => null,
        error: (_, __) => null,
      );

      if (plan == null) {
        throw Exception('Plan not found');
      }

      // Show billing cycle selection dialog
      final billingCycle = await _showBillingCycleDialog();
      if (billingCycle == null) {
        return; // User cancelled
      }

      // Navigate to payment screen
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => SubscriptionPaymentScreen(
            plan: plan,
            billingCycle: billingCycle,
          ),
        ),
      );

      if (result == true) {
        // Payment successful, refresh subscription data and current subscription
        await ref.read(subscriptionPlansNotifierProvider.notifier).loadSubscriptionPlans();
        ref.invalidate(ownerCurrentSubscriptionProvider);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Successfully subscribed to plan!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to subscribe: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingPlanId = null;
        });
      }
    }
  }

  Future<String?> _showBillingCycleDialog() async {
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
                subtitle: const Text('Billed every month'),
                onTap: () => Navigator.of(context).pop('monthly'),
              ),
              ListTile(
                leading: Icon(Icons.calendar_today, color: theme.primaryColor),
                title: const Text('Yearly'),
                subtitle: const Text('Billed annually (Save money!)'),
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

  void _navigateToPlanDetail(String planId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubscriptionPlanDetailScreen(planId: planId),
      ),
    );
  }
} 