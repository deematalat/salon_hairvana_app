import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../providers/staff_provider.dart';

class StylistAnalyticsScreen extends ConsumerStatefulWidget {
  const StylistAnalyticsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<StylistAnalyticsScreen> createState() => _StylistAnalyticsScreenState();
}

class _StylistAnalyticsScreenState extends ConsumerState<StylistAnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure statistics are loaded when opening this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selectedSalon = ref.read(selectedSalonProvider);
      ref.read(staffNotifierProvider.notifier).loadStaffData(
        salonId: selectedSalon?.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statistics = ref.watch(staffStatisticsProvider);
    final isLoading = ref.watch(staffLoadingProvider);
    final error = ref.watch(staffErrorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stylist Analytics'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          final selectedSalon = ref.read(selectedSalonProvider);
          await ref.read(staffNotifierProvider.notifier).loadStaffData(
            salonId: selectedSalon?.id,
          );
        },
        child: Builder(
          builder: (context) {
            if (isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error, size: 40),
                      const SizedBox(height: 12),
                      Text('Failed to load analytics', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(error, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            }
            if (statistics == null || statistics.total <= 0) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.insights_outlined, color: theme.hintColor, size: 40),
                      const SizedBox(height: 12),
                      Text('No analytics available', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text('Add stylists to see analytics here.', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            }

            final total = statistics.total.toDouble();

            Widget sectionTitle(String text) => Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Text(text, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            );

            Widget chip(String label, int count, {Color? color}) {
              final pct = total > 0 ? ((count / total) * 100).toStringAsFixed(0) : '0';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                margin: const EdgeInsets.only(right: 8, bottom: 8),
                decoration: BoxDecoration(
                  color: (color ?? theme.primaryColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: (color ?? theme.primaryColor).withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: color ?? theme.primaryColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text('$label: $count ($pct%)', style: theme.textTheme.bodyMedium),
                  ],
                ),
              );
            }

            Widget progressRow(String label, int count, {Color? color}) {
              final pct = total > 0 ? (count / total) : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(label, style: theme.textTheme.bodyMedium),
                        Text('${(pct * 100).toStringAsFixed(0)}%', style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pct > 0 ? pct : 0.01,
                        minHeight: 8,
                        backgroundColor: theme.dividerColor.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>((color ?? theme.primaryColor)),
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header totals area - full width
                  Text('Total Stylists', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${statistics.total}', style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: Colors.green),
                            const SizedBox(width: 6),
                            Text('Active Stylists ${statistics.activePercentage}%', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),

                  sectionTitle('Status Breakdown'),
                  // Progress bars for status
                  ...statistics.byStatus.entries.map((e) => progressRow(_statusLabel(e.key), e.value, color: _statusColor(e.key))),

                  const SizedBox(height: 8),
                  Wrap(children: statistics.byStatus.entries.map((e) => chip(_statusLabel(e.key), e.value, color: _statusColor(e.key))).toList()),

                  sectionTitle('Role Breakdown'),
                  Wrap(children: statistics.byRole.entries.map((e) => chip(_roleLabel(e.key), e.value)).toList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Color _statusColor(String statusKey) {
    switch (statusKey.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'on_leave':
        return Colors.orange;
      case 'terminated':
        return Colors.red;
      default:
        return Theme.of(context).primaryColor;
    }
  }

  String _statusLabel(String key) => key.replaceAll('_', ' ').toUpperCase();
  String _roleLabel(String key) => key.toUpperCase();
}

