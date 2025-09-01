import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/subscription_plans_provider.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../domain/entities/billing_history.dart';

class BillingHistoryScreen extends ConsumerStatefulWidget {
  const BillingHistoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BillingHistoryScreen> createState() => _BillingHistoryScreenState();
}

class _BillingHistoryScreenState extends ConsumerState<BillingHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedSalon = ref.watch(selectedSalonProvider);
    
    // Watch billing history using owner-based provider
    final billingHistoryAsync = ref.watch(ownerBillingHistoryProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Billing History'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ownerBillingHistoryProvider);
        },
        child: billingHistoryAsync.when(
          data: (billingHistory) {
            if (billingHistory.isEmpty) {
              return _buildEmptyState(theme);
            }
            return _buildBillingHistoryList(theme, billingHistory);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorState(theme, error.toString()),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Billing History',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your payment history will appear here once you make your first payment.',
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

  Widget _buildErrorState(ThemeData theme, String error) {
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
              'Failed to Load Billing History',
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
                  ref.invalidate(billingHistoryProvider(selectedSalon.id));
                }
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingHistoryList(ThemeData theme, List<BillingHistory> billingHistory) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: billingHistory.length,
      itemBuilder: (context, index) {
        final billing = billingHistory[index];
        return _buildBillingHistoryCard(theme, billing);
      },
    );
  }

  Widget _buildBillingHistoryCard(ThemeData theme, BillingHistory billing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Header row with status and amount
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      billing.invoiceNumber,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      billing.formattedDateWithMonth,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    billing.formattedTotal,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: billing.isPaid ? Colors.green : theme.textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(billing.billingStatus).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      billing.statusDisplayText,
                      style: TextStyle(
                        color: _getStatusColor(billing.billingStatus),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          if (billing.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              billing.description,
              style: theme.textTheme.bodyMedium,
            ),
          ],
          
          // Billing breakdown
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.dividerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: billing.lineItems.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: item.isTotal ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    Text(
                      item.amount,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: item.isTotal ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
          
          // Footer with time ago
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
              ),
              const SizedBox(width: 4),
              Text(
                billing.timeAgo,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ),
              const Spacer(),
              if (billing.isPaid)
                InkWell(
                  onTap: () => _showInvoiceDetails(billing),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 16,
                          color: theme.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'View Details',
                          style: TextStyle(
                            color: theme.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BillingStatus status) {
    switch (status) {
      case BillingStatus.paid:
        return Colors.green;
      case BillingStatus.pending:
        return Colors.orange;
      case BillingStatus.failed:
        return Colors.red;
      case BillingStatus.refunded:
        return Colors.blue;
      case BillingStatus.unknown:
        return Colors.grey;
    }
  }

  void _showInvoiceDetails(BillingHistory billing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Invoice ${billing.invoiceNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Date', billing.formattedDateWithMonth),
            _buildDetailRow('Amount', billing.formattedAmount),
            if (billing.hasTax) _buildDetailRow('Tax', billing.formattedTaxAmount),
            _buildDetailRow('Total', billing.formattedTotal),
            _buildDetailRow('Status', billing.statusDisplayText),
            _buildDetailRow('Subscription ID', billing.subscriptionId),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
