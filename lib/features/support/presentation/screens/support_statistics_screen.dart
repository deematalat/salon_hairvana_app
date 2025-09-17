import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/support_provider.dart';
import '../widgets/support_statistics_widget.dart';

class SupportStatisticsScreen extends ConsumerStatefulWidget {
  const SupportStatisticsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SupportStatisticsScreen> createState() => _SupportStatisticsScreenState();
}

class _SupportStatisticsScreenState extends ConsumerState<SupportStatisticsScreen> {
  @override
  void initState() {
    super.initState();
    // Load support statistics when the screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supportStatisticsNotifierProvider.notifier).loadSupportStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Statistics'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(supportStatisticsNotifierProvider.notifier).loadSupportStatistics();
        },
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: SupportStatisticsWidget(),
        ),
      ),
    );
  }
}
