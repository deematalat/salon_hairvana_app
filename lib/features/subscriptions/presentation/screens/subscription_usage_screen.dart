import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/subscription_plans_provider.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../domain/entities/subscription_usage_data.dart';

class SubscriptionUsageScreen extends ConsumerStatefulWidget {
  const SubscriptionUsageScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SubscriptionUsageScreen> createState() => _SubscriptionUsageScreenState();
}

class _SubscriptionUsageScreenState extends ConsumerState<SubscriptionUsageScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedSalon = ref.watch(selectedSalonProvider);
    
    // Watch subscription usage using owner-based provider
    final usageAsync = ref.watch(ownerSubscriptionUsageProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Usage Statistics'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ownerSubscriptionUsageProvider);
        },
        child: usageAsync.when(
          data: (usageData) {
            if (usageData == null) {
              return _buildNoSubscriptionView(theme);
            }
            return _buildUsageView(theme, usageData);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorView(theme, error.toString()),
        ),
      ),
    );
  }

  Widget _buildNoSubscriptionView(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 64,
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Subscription Found',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Subscribe to a plan to view usage statistics',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(ThemeData theme, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to Load Usage Data',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final selectedSalon = ref.read(selectedSalonProvider);
                if (selectedSalon != null) {
                  ref.invalidate(subscriptionUsageProvider(selectedSalon.id));
                }
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageView(ThemeData theme, SubscriptionUsageData usageData) {
    return ListView(
      key: const PageStorageKey<String>('subscription_usage_list'),
      padding: const EdgeInsets.all(16),
      children: [
        // Subscription Overview Card
        _buildSubscriptionOverviewCard(theme, usageData),
        const SizedBox(height: 20),
        
        // Usage Status Card
        _buildUsageStatusCard(theme, usageData),
        const SizedBox(height: 20),
        
        // Usage Details Cards
        _buildUsageDetailCard(
          theme,
          'Staff Members',
          Icons.people,
          usageData.usage.staffUsageDisplay,
          usageData.usage.staffUsagePercentage,
          usageData.usage.isStaffLimitReached,
        ),
        const SizedBox(height: 16),
        
        _buildUsageDetailCard(
          theme,
          'Bookings',
          Icons.calendar_today,
          usageData.usage.bookingsUsageDisplay,
          usageData.usage.bookingsUsagePercentage,
          usageData.usage.isBookingsLimitReached,
        ),
        const SizedBox(height: 16),
        
        _buildUsageDetailCard(
          theme,
          'Salons',
          Icons.business,
          usageData.usage.salonsUsageDisplay,
          usageData.usage.salonsUsagePercentage,
          usageData.usage.isSalonsLimitReached,
        ),
        const SizedBox(height: 20),
        
        // Plan Features Card
        _buildPlanFeaturesCard(theme, usageData),
      ],
    );
  }

  Widget _buildSubscriptionOverviewCard(ThemeData theme, SubscriptionUsageData usageData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primaryContainer.withOpacity(0.3),
            theme.colorScheme.primaryContainer.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium,
                color: theme.colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  usageData.planName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'ACTIVE',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            usageData.subscription.plan.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '\$${usageData.planPrice}/${usageData.billingPeriod}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageStatusCard(ThemeData theme, SubscriptionUsageData usageData) {
    final status = usageData.usageStatus;
    final statusColor = _getStatusColor(status, theme);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: statusColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Usage Overview',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status.displayName,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            status.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageDetailCard(
    ThemeData theme,
    String title,
    IconData icon,
    String usageText,
    double percentage,
    bool isLimitReached,
  ) {
    final progressColor = isLimitReached 
        ? theme.colorScheme.error 
        : percentage > 0.75 
            ? theme.colorScheme.secondary 
            : theme.colorScheme.primary;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: progressColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                usageText,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: progressColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage > 0 ? percentage : 0.01, // Show minimal progress for unlimited
              backgroundColor: theme.dividerColor.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8,
            ),
          ),
          if (isLimitReached) ...[
            const SizedBox(height: 8),
            Text(
              percentage > 1.0 
                  ? 'Over limit! Please upgrade your plan or reduce usage.'
                  : 'Limit reached! Consider upgrading your plan.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlanFeaturesCard(ThemeData theme, SubscriptionUsageData usageData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star,
                color: theme.colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Plan Features',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...usageData.planFeatures.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(
                  Icons.check,
                  color: theme.colorScheme.primary,
                  size: 16,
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
          )).toList(),
        ],
      ),
    );
  }

  Color _getStatusColor(UsageStatus status, ThemeData theme) {
    switch (status) {
      case UsageStatus.low:
        return theme.colorScheme.primary;
      case UsageStatus.moderate:
        return theme.colorScheme.tertiary;
      case UsageStatus.warning:
        return theme.colorScheme.secondary;
      case UsageStatus.critical:
        return theme.colorScheme.error;
    }
  }
}