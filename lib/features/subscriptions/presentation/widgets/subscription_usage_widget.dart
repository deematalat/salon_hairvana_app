import 'package:flutter/material.dart';
import '../../domain/entities/current_salon_subscription.dart';

class SubscriptionUsageWidget extends StatelessWidget {
  final SubscriptionUsage usage;
  final SubscriptionLimits limits;

  const SubscriptionUsageWidget({
    Key? key,
    required this.usage,
    required this.limits,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.dividerColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Usage Overview',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Salons Usage
          _buildUsageItem(
            context: context,
            icon: Icons.business,
            label: 'Salons',
            current: usage.salons,
            limit: limits.salonsLimit,
            isLimitReached: usage.isSalonsLimitReached,
            usagePercentage: usage.salonsUsagePercentage,
          ),
          
          const SizedBox(height: 12),
          
          // Staff Usage
          _buildUsageItem(
            context: context,
            icon: Icons.people,
            label: 'Staff Members',
            current: usage.staff,
            limit: limits.staffLimit,
            isLimitReached: usage.isStaffLimitReached,
            usagePercentage: usage.staffUsagePercentage,
          ),
          
          const SizedBox(height: 12),
          
          // Bookings Usage
          _buildUsageItem(
            context: context,
            icon: Icons.calendar_today,
            label: 'Monthly Bookings',
            current: usage.bookings,
            limit: limits.bookingsLimit,
            isLimitReached: usage.isBookingsLimitReached,
            usagePercentage: usage.bookingsUsagePercentage,
          ),
        ],
      ),
    );
  }

  Widget _buildUsageItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int current,
    required int limit,
    required bool isLimitReached,
    required double usagePercentage,
  }) {
    final theme = Theme.of(context);
    final isUnlimited = limit == -1;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isLimitReached ? theme.colorScheme.error : theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              isUnlimited 
                ? '$current / Unlimited'
                : '$current / $limit',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isLimitReached ? theme.colorScheme.error : null,
              ),
            ),
          ],
        ),
        
        if (!isUnlimited) ...[
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: usagePercentage,
            backgroundColor: theme.dividerColor.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              isLimitReached 
                ? theme.colorScheme.error
                : usagePercentage > 0.8 
                  ? theme.colorScheme.secondary 
                  : theme.colorScheme.primary,
            ),
            minHeight: 6,
          ),
          
          const SizedBox(height: 4),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(usagePercentage * 100).toInt()}% used',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ),
              if (isLimitReached)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Limit Reached',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else if (usagePercentage > 0.8)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Near Limit',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class CompactSubscriptionUsageWidget extends StatelessWidget {
  final SubscriptionUsage usage;
  final SubscriptionLimits limits;

  const CompactSubscriptionUsageWidget({
    Key? key,
    required this.usage,
    required this.limits,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.dividerColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: theme.colorScheme.primary,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Current Usage',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          Row(
            children: [
              Expanded(
                child: _buildCompactUsageItem(
                  context: context,
                  icon: Icons.business,
                  label: 'Salons',
                  current: usage.salons,
                  limit: limits.salonsLimit,
                  isLimitReached: usage.isSalonsLimitReached,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactUsageItem(
                  context: context,
                  icon: Icons.people,
                  label: 'Staff',
                  current: usage.staff,
                  limit: limits.staffLimit,
                  isLimitReached: usage.isStaffLimitReached,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactUsageItem(
                  context: context,
                  icon: Icons.calendar_today,
                  label: 'Bookings',
                  current: usage.bookings,
                  limit: limits.bookingsLimit,
                  isLimitReached: usage.isBookingsLimitReached,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactUsageItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int current,
    required int limit,
    required bool isLimitReached,
  }) {
    final theme = Theme.of(context);
    final isUnlimited = limit == -1;
    
    return Column(
      children: [
        Icon(
          icon,
          size: 14,
          color: isLimitReached ? theme.colorScheme.error : theme.colorScheme.primary,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          isUnlimited ? '$current' : '$current/$limit',
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isLimitReached ? theme.colorScheme.error : null,
          ),
        ),
        if (isLimitReached)
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.error,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }
}




