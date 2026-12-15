import 'package:flutter/material.dart';
import '../../domain/entities/current_salon_subscription.dart';
import '../widgets/subscription_usage_widget.dart';

/// Demo screen showing how the subscription usage API response would be displayed
/// This demonstrates the implementation with the provided API response structure
class SubscriptionUsageDemoScreen extends StatelessWidget {
  const SubscriptionUsageDemoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // This simulates the API response you provided
    final demoSubscription = _createDemoSubscription();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription Usage Demo'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Plan Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
                        Icons.workspace_premium,
                        color: theme.primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Current Plan: ${demoSubscription.plan.name}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${demoSubscription.plan.price}/${demoSubscription.plan.billingPeriod}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    demoSubscription.plan.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Usage Overview
            SubscriptionUsageWidget(
              usage: demoSubscription.usage,
              limits: demoSubscription.plan.limits,
            ),
            
            const SizedBox(height: 24),
            
            // Compact Usage (for comparison)
            Text(
              'Compact View (for cards):',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            CompactSubscriptionUsageWidget(
              usage: demoSubscription.usage,
              limits: demoSubscription.plan.limits,
            ),
            
            const SizedBox(height: 24),
            
            // API Response Structure Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.dividerColor.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'API Response Structure',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This demo shows how your API response structure is mapped to the UI:',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• salons: ${demoSubscription.usage.salons} / ${demoSubscription.plan.limits.salonsLimit}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '• staff: ${demoSubscription.usage.staff} / ${demoSubscription.plan.limits.staffLimit}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '• bookings: ${demoSubscription.usage.bookings} / ${demoSubscription.plan.limits.bookingsLimit}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a demo subscription based on your API response
  CurrentSalonSubscription _createDemoSubscription() {
    return CurrentSalonSubscription(
      id: "791d8ba0-bfc4-4fbd-9496-bc43207b51e3",
      salonId: "demo-salon-id",
      ownerId: "01d0bbcd-3166-4fb2-a533-eebfa9d3253c",
      plan: SubscriptionPlanDetails(
        id: "00000000-0000-0000-0000-000000000002",
        name: "Standard",
        description: "Great for growing salons with more features",
        price: "49.99",
        yearlyPrice: "499.99",
        billingPeriod: "monthly",
        features: [
          "Up to 500 bookings/month",
          "Up to 10 salons",
          "Up to 10 staff members",
          "Advanced customer management",
          "Online booking & scheduling",
          "Email & chat support",
          "Advanced reporting",
          "SMS notifications",
          "Inventory management"
        ],
        limits: SubscriptionLimits(
          maxStaff: 10,
          maxSalons: 10,
          maxBookings: 500,
        ),
        status: "active",
        createdAt: "2025-07-28T13:32:52.735Z",
        updatedAt: "2025-09-13T08:34:59.080Z",
      ),
      status: "active",
      amount: "499.99",
      usage: SubscriptionUsage(
        salons: 3,
        bookings: 5,
        staff: 8,
        salonsLimit: 10,
        bookingsLimit: 500,
        staffLimit: 10,
      ),
    );
  }
}




















