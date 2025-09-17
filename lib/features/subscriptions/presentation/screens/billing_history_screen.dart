import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/subscription_plans_provider.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../domain/entities/billing_history.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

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
    // Also watch current subscription to mirror usage screen behavior
    final currentSubscriptionAsync = ref.watch(ownerCurrentSubscriptionProvider);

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
          ref.invalidate(ownerCurrentSubscriptionProvider);
        },
        child: currentSubscriptionAsync.when(
          data: (currentSubscription) {
            // No active subscription → show same empty state as usage screen
            if (currentSubscription == null || currentSubscription.isActive != true) {
              return _buildNoSubscriptionView(theme);
            }

            // Has subscription → show billing history or empty history state
            return billingHistoryAsync.when(
              data: (billingHistory) {
                if (billingHistory.isEmpty) {
                  return _buildEmptyState(theme);
                }
                return _buildBillingHistoryList(theme, billingHistory);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(theme, error.toString()),
            );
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

  // Mirrors usage screen when there is no active subscription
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
              'Subscribe to a plan to view billing history',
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
    final lower = error.toLowerCase();
    if (lower.contains('404') ||
        lower.contains('not found') ||
        lower.contains('no active subscription') ||
        lower.contains('no subscription')) {
      return _buildNoSubscriptionView(theme);
    }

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
                } else {
                  ref.invalidate(ownerBillingHistoryProvider);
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
      key: const PageStorageKey<String>('billing_history_list'),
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
              const SizedBox(width: 12),
              InkWell(
                onTap: () => _exportInvoicePdf(billing),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.download,
                        size: 16,
                        color: theme.primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Export Invoice',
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

  Future<void> _exportInvoicePdf(BillingHistory billing) async {
    final theme = Theme.of(context);
    final ownerState = ref.read(salonOwnerProvider);
    final owner = ownerState.salonOwner;
    final selectedSalon = ownerState.selectedSalon;

    final doc = pw.Document();

    final purple = PdfColor.fromInt(0xFF7C4DFF);
    final grey = PdfColors.grey700;
    final lightGrey = PdfColors.grey300;

    String formatDate(String raw) {
      try {
        final dt = DateTime.parse(raw);
        return DateFormat('MMMM dd, yyyy').format(dt);
      } catch (_) {
        return raw;
      }
    }

    pw.Widget infoRow(String label, String value) {
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(width: 90, child: pw.Text(label, style: pw.TextStyle(fontSize: 10, color: grey))),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Text(value, style: pw.TextStyle(fontSize: 11))),
        ],
      );
    }

    doc.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Professional Salon Management Platform', style: pw.TextStyle(fontSize: 12, color: grey)),
                  pw.Text('admin@hairvana.com  |  (555) 123-4567', style: pw.TextStyle(fontSize: 10, color: grey)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('INVOICE', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: purple)),
                  pw.SizedBox(height: 4),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.green50,
                      borderRadius: pw.BorderRadius.circular(4),
                      border: pw.Border.all(color: PdfColors.green300, width: 1),
                    ),
                    child: pw.Text(billing.isPaid ? 'PAID' : billing.statusDisplayText.toUpperCase(),
                        style: pw.TextStyle(color: PdfColors.green800, fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Divider(color: lightGrey),
          pw.SizedBox(height: 12),

          // Bill to & Invoice details
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('BILL TO', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: grey)),
                    pw.SizedBox(height: 6),
                    pw.Text(owner?.name ?? selectedSalon?.name ?? 'Client', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    if ((owner?.email ?? selectedSalon?.email ?? '').isNotEmpty)
                      pw.Text(owner?.email ?? selectedSalon!.email, style: pw.TextStyle(fontSize: 11, color: grey)),
                  ],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('INVOICE DETAILS', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: grey)),
                    pw.SizedBox(height: 6),
                    infoRow('Invoice #:', billing.invoiceNumber.isNotEmpty ? billing.invoiceNumber : 'N/A'),
                    infoRow('Date:', formatDate(billing.date)),
                    infoRow('Due Date:', formatDate(billing.date)),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 18),

          // Items table (single line)
          pw.Container(
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: lightGrey),
            ),
            padding: const pw.EdgeInsets.all(12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    pw.Expanded(child: pw.Text('DESCRIPTION', style: pw.TextStyle(fontSize: 10, color: grey))),
                    pw.Container(width: 100, child: pw.Text('PLAN', style: pw.TextStyle(fontSize: 10, color: grey))),
                    pw.Container(width: 110, child: pw.Text('BILLING CYCLE', style: pw.TextStyle(fontSize: 10, color: grey))),
                    pw.Container(width: 80, child: pw.Text('AMOUNT', style: pw.TextStyle(fontSize: 10, color: grey))),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(billing.description.isNotEmpty ? billing.description : 'Subscription payment'),
                          pw.SizedBox(height: 4),
                          pw.Text('Subscription service for salon management platform', style: pw.TextStyle(fontSize: 10, color: grey)),
                        ],
                      ),
                    ),
                    pw.Container(width: 100, child: pw.Text('Plan', style: pw.TextStyle(fontSize: 11))),
                    pw.Container(width: 110, child: pw.Text('Monthly', style: pw.TextStyle(fontSize: 11))),
                    pw.Container(width: 80, child: pw.Text(billing.formattedAmount, style: pw.TextStyle(fontSize: 11))),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 18),

          // Payment information
          pw.Text('PAYMENT INFORMATION', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: purple)),
          pw.SizedBox(height: 6),
          infoRow('Payment Method:', 'N/A'),
          infoRow('Payment Date:', formatDate(billing.date)),

          pw.SizedBox(height: 24),

          // Totals
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 220,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Subtotal:'),
                        pw.Text(billing.formattedSubtotal),
                      ],
                    ),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Tax:'),
                        pw.Text(billing.formattedTaxAmount),
                      ],
                    ),
                    pw.Divider(color: lightGrey),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Total Amount:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: purple)),
                        pw.Text(billing.formattedTotal, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: purple)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 40),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text('Thank you for your business!', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 6),
                pw.Text('This invoice was generated automatically by the Hairvana platform.', style: pw.TextStyle(fontSize: 10, color: grey)),
              ],
            ),
          ),
        ],
      ),
    );

    final filename = 'invoice-${billing.invoiceNumber.isNotEmpty ? billing.invoiceNumber : DateTime.now().millisecondsSinceEpoch}.pdf';
    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: filename);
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
