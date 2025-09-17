import 'package:flutter/material.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/current_salon_subscription.dart';
import 'subscription_usage_widget.dart';

class SubscriptionPlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final VoidCallback onSubscribe;
  final bool isCurrentPlan;
  final bool isLoading;
  final VoidCallback? onTap;
  final CurrentSalonSubscription? currentSubscription;

  const SubscriptionPlanCard({
    Key? key,
    required this.plan,
    required this.onSubscribe,
    this.isCurrentPlan = false,
    this.isLoading = false,
    this.onTap,
    this.currentSubscription,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPopular = plan.name.toLowerCase().contains('standard') || 
                     plan.name.toLowerCase().contains('pro');

    return GestureDetector(
      onTap: onTap,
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
                colors: _getGradientColors(plan.name),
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
                // Popular badge
                if (isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'MOST POPULAR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (isPopular) const SizedBox(height: 12),
                
                // Plan name
                Text(
                  plan.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Description
                Text(
                  plan.description,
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
                      '\$${plan.price}',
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
                if (plan.yearlyPriceAsDouble > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'or \$${plan.yearlyPrice}/year (save ${_calculateSavings()}%)',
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
                // Current usage section (only for current plan)
                if (isCurrentPlan && currentSubscription != null) ...[
                  CompactSubscriptionUsageWidget(
                    usage: currentSubscription!.usage,
                    limits: currentSubscription!.plan.limits,
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Limits section
                _buildLimitsSection(context),
                const SizedBox(height: 24),
                
                // Features section
                _buildFeaturesSection(context),
                const SizedBox(height: 24),
                
                // Subscribe button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : onSubscribe,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getButtonColor(plan.name),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            isCurrentPlan ? 'Current Plan' : 'Subscribe Now',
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
        ],
      ),),
    );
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
        _buildLimitRow('Staff Members', plan.staffLimitText),
        _buildLimitRow('Bookings/Month', plan.bookingsLimitText),
        _buildLimitRow('Locations', plan.locationsLimitText),
      ],
    );
  }

  Widget _buildLimitRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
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
        ...plan.features.map((feature) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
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
    final monthlyPrice = plan.priceAsDouble;
    final yearlyPrice = plan.yearlyPriceAsDouble;
    if (monthlyPrice > 0 && yearlyPrice > 0) {
      final yearlyTotal = monthlyPrice * 12;
      final savings = ((yearlyTotal - yearlyPrice) / yearlyTotal * 100).round();
      return savings;
    }
    return 0;
  }
}
