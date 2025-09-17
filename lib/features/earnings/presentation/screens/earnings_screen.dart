import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/monthly_revenue.dart';
import '../../domain/entities/transaction_history.dart';
import '../providers/earnings_provider.dart';
import '../widgets/date_range_picker_widget.dart';
import '../widgets/month_selector_widget.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  int _lastLoadMoreMillis = 0;

  @override
  void initState() {
    super.initState();
    // Load earnings when screen is initialized (lazy loading)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final earningsState = ref.read(earningsNotifierProvider);
      if (earningsState.monthlyRevenue == null && 
          earningsState.transactionHistory?.transactions.isEmpty == true && 
          !earningsState.isLoading) {
        ref.read(earningsNotifierProvider.notifier).loadEarnings();
      }
    });
    
    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels <
        _scrollController.position.maxScrollExtent - 200) {
      return;
    }

    // Throttle load-more to once every 600ms
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastLoadMoreMillis < 600 || _isLoadingMore) return;

    final earningsState = ref.read(earningsNotifierProvider);
    if (earningsState.isLoading || !earningsState.hasMorePages) return;

    _isLoadingMore = true;
    _lastLoadMoreMillis = now;
    ref
        .read(earningsNotifierProvider.notifier)
        .loadMoreTransactions()
        .whenComplete(() {
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final earningsState = ref.watch(earningsNotifierProvider);
    final selectedSalon = ref.watch(selectedSalonProvider);
    final monthlyRevenue = earningsState.monthlyRevenue;
    final transactionHistory = earningsState.transactionHistory;
    final paidTransactionsInRange = earningsState.paidTransactionsInRange;
    final isLoading = earningsState.isLoading;
    final error = earningsState.error;
    final hasMorePages = earningsState.hasMorePages;
    final selectedStartDate = earningsState.selectedStartDate;
    final selectedEndDate = earningsState.selectedEndDate;

    final isTablet = MediaQuery.of(context).size.width > 600;

    // Earnings are loaded in initState to prevent infinite loops

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh earnings data
            await ref.read(earningsNotifierProvider.notifier).loadEarnings();
          },
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 24 : 16, 
              vertical: 0
            ).copyWith(bottom: 20),
            children: [
              // Header
              Container(
                margin: const EdgeInsets.only(top: 16, bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF667eea),
                      Color(0xFF764ba2),
                      Color(0xFFf093fb),
                      Color(0xFFf5576c),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF667eea).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.attach_money, color: Colors.white, size: 36),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Earnings', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                          const SizedBox(height: 2),
                          Text('Track your revenue', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70, fontSize: 15)),
                          if (selectedSalon != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Salon: ${selectedSalon.name}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Month Selector
              if (!isLoading && error == null)
                MonthSelectorWidget(
                  selectedYear: earningsState.selectedYear,
                  selectedMonth: earningsState.selectedMonth,
                  onMonthChanged: (year, month) {
                    ref.read(earningsNotifierProvider.notifier).loadMonthlyRevenueForPeriod(
                      year: year,
                      month: month,
                    );
                  },
                ),

              // Loading State
              if (isLoading)
                Container(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            const Color(0xFF667eea),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading earnings data...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Error State
              if (error != null)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.red.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red[400],
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Error loading earnings',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.red[400],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              error,
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Monthly Revenue Card
              if (!isLoading && error == null && monthlyRevenue != null)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: EdgeInsets.all(isTablet ? 24 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today, 
                              color: const Color(0xFF667eea),
                              size: isTablet ? 24 : 20,
                            ),
                            SizedBox(width: isTablet ? 12 : 8),
                            Expanded(
                              child: Text(
                                'Monthly Revenue (${_getMonthName(earningsState.selectedMonth)} ${earningsState.selectedYear})',
                                style: TextStyle(
                                  fontSize: isTablet ? 20 : 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isTablet ? 20 : 16),
                        // Responsive layout for stats
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 400) {
                              // Stack vertically on very small screens
                              return Column(
                                children: [
                                  _buildRevenueStat(
                                    'Total Revenue',
                                    '\$${monthlyRevenue.totalRevenue.toStringAsFixed(2)}',
                                    Colors.green,
                                    isTablet,
                                  ),
                                  SizedBox(height: isTablet ? 16 : 12),
                                  _buildRevenueStat(
                                    'Transactions',
                                    '${monthlyRevenue.totalTransactions}',
                                    Colors.blue,
                                    isTablet,
                                  ),
                                  SizedBox(height: isTablet ? 16 : 12),
                                  _buildRevenueStat(
                                    'Avg. Transaction',
                                    '\$${monthlyRevenue.averageTransactionValue.toStringAsFixed(2)}',
                                    Colors.orange,
                                    isTablet,
                                  ),
                                ],
                              );
                            } else {
                              // Row layout for larger screens
                              return Row(
                                children: [
                                  Expanded(
                                    child: _buildRevenueStat(
                                      'Total Revenue',
                                      '\$${monthlyRevenue.totalRevenue.toStringAsFixed(2)}',
                                      Colors.green,
                                      isTablet,
                                    ),
                                  ),
                                  SizedBox(width: isTablet ? 16 : 12),
                                  Expanded(
                                    child: _buildRevenueStat(
                                      'Transactions',
                                      '${monthlyRevenue.totalTransactions}',
                                      Colors.blue,
                                      isTablet,
                                    ),
                                  ),
                                  SizedBox(width: isTablet ? 16 : 12),
                                  Expanded(
                                    child: _buildRevenueStat(
                                      'Avg. Transaction',
                                      '\$${monthlyRevenue.averageTransactionValue.toStringAsFixed(2)}',
                                      Colors.orange,
                                      isTablet,
                                    ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

              // Revenue Breakdown
              if (!isLoading && error == null && monthlyRevenue != null && monthlyRevenue.revenueBreakdown.isNotEmpty) ...[
                Text(
                  'Revenue Breakdown',
                  style: TextStyle(
                    fontSize: isTablet ? 22 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isTablet ? 20 : 16),
                ...monthlyRevenue.revenueBreakdown.map((breakdown) => _buildRevenueBreakdownCard(breakdown, isTablet)).toList(),
              ],

              // Date Range Picker for Paid Transactions
              if (!isLoading && error == null)
                DateRangePickerWidget(
                  startDate: selectedStartDate,
                  endDate: selectedEndDate,
                  onDateRangeSelected: (startDate, endDate) {
                    ref.read(earningsNotifierProvider.notifier).loadPaidTransactionsInRange(
                      startDate: startDate,
                      endDate: endDate,
                    );
                  },
                  onClear: () {
                    ref.read(earningsNotifierProvider.notifier).clearPaidTransactions();
                  },
                ),

              // Paid Transactions in Range
              if (!isLoading && error == null && paidTransactionsInRange != null) ...[
                Text(
                  'Paid Transactions in Range',
                  style: TextStyle(
                    fontSize: isTablet ? 22 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isTablet ? 20 : 16),
                
                // Paid Transactions Summary Card
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: EdgeInsets.all(isTablet ? 20 : 16),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 400) {
                          // Stack vertically on very small screens
                          return Column(
                            children: [
                              _buildRevenueStat(
                                'Total Amount',
                                '\$${paidTransactionsInRange.summary.totalAmount.toStringAsFixed(2)}',
                                Colors.green,
                                isTablet,
                              ),
                              SizedBox(height: isTablet ? 16 : 12),
                              _buildRevenueStat(
                                'Total Transactions',
                                '${paidTransactionsInRange.summary.totalTransactions}',
                                Colors.blue,
                                isTablet,
                              ),
                              SizedBox(height: isTablet ? 16 : 12),
                              _buildRevenueStat(
                                'Average Amount',
                                '\$${paidTransactionsInRange.summary.averageAmount.toStringAsFixed(2)}',
                                Colors.orange,
                                isTablet,
                              ),
                            ],
                          );
                        } else {
                          // Row layout for larger screens
                          return Row(
                            children: [
                              Expanded(
                                child: _buildRevenueStat(
                                  'Total Amount',
                                  '\$${paidTransactionsInRange.summary.totalAmount.toStringAsFixed(2)}',
                                  Colors.green,
                                  isTablet,
                                ),
                              ),
                              SizedBox(width: isTablet ? 16 : 12),
                              Expanded(
                                child: _buildRevenueStat(
                                  'Total Transactions',
                                  '${paidTransactionsInRange.summary.totalTransactions}',
                                  Colors.blue,
                                  isTablet,
                                ),
                              ),
                              SizedBox(width: isTablet ? 16 : 12),
                              Expanded(
                                child: _buildRevenueStat(
                                  'Average Amount',
                                  '\$${paidTransactionsInRange.summary.averageAmount.toStringAsFixed(2)}',
                                  Colors.orange,
                                  isTablet,
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],

                // Paid Transactions List
                if (paidTransactionsInRange?.transactions.isNotEmpty == true) ...[
                  ...paidTransactionsInRange!.transactions.map((transaction) => _buildTransactionCard(transaction, isTablet)).toList(),
                ] else if (paidTransactionsInRange != null) ...[
                  // Empty paid transactions state
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.payment,
                            size: isTablet ? 80 : 64,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                          ),
                          SizedBox(height: isTablet ? 20 : 16),
                          Text(
                            'No paid transactions found',
                            style: TextStyle(
                              fontSize: isTablet ? 20 : 18,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No paid transactions found in the selected date range',
                            style: TextStyle(
                              fontSize: isTablet ? 16 : 14,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

              // Transaction History Summary
              if (!isLoading && error == null && transactionHistory != null && paidTransactionsInRange == null) ...[
                Text(
                  'Transaction History',
                  style: TextStyle(
                    fontSize: isTablet ? 22 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isTablet ? 20 : 16),
                
                // Transaction Summary Card
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: EdgeInsets.all(isTablet ? 20 : 16),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 400) {
                          // Stack vertically on very small screens
                          return Column(
                            children: [
                              _buildRevenueStat(
                                'Total Amount',
                                '\$${transactionHistory.summary.totalAmount.toStringAsFixed(2)}',
                                Colors.green,
                                isTablet,
                              ),
                              SizedBox(height: isTablet ? 16 : 12),
                              _buildRevenueStat(
                                'Total Transactions',
                                '${transactionHistory.summary.totalTransactions}',
                                Colors.blue,
                                isTablet,
                              ),
                              SizedBox(height: isTablet ? 16 : 12),
                              _buildRevenueStat(
                                'Average Amount',
                                '\$${transactionHistory.summary.averageAmount.toStringAsFixed(2)}',
                                Colors.orange,
                                isTablet,
                              ),
                            ],
                          );
                        } else {
                          // Row layout for larger screens
                          return Row(
                            children: [
                              Expanded(
                                child: _buildRevenueStat(
                                  'Total Amount',
                                  '\$${transactionHistory.summary.totalAmount.toStringAsFixed(2)}',
                                  Colors.green,
                                  isTablet,
                                ),
                              ),
                              SizedBox(width: isTablet ? 16 : 12),
                              Expanded(
                                child: _buildRevenueStat(
                                  'Total Transactions',
                                  '${transactionHistory.summary.totalTransactions}',
                                  Colors.blue,
                                  isTablet,
                                ),
                              ),
                              SizedBox(width: isTablet ? 16 : 12),
                              Expanded(
                                child: _buildRevenueStat(
                                  'Average Amount',
                                  '\$${transactionHistory.summary.averageAmount.toStringAsFixed(2)}',
                                  Colors.orange,
                                  isTablet,
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                  ),
                ),

              // Transactions List
                if (transactionHistory.transactions.isNotEmpty) ...[
                  ...transactionHistory.transactions.map((transaction) => _buildTransactionCard(transaction, isTablet)).toList(),
                  
                  // Load More Button
                  if (hasMorePages)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(earningsNotifierProvider.notifier).loadMoreTransactions();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF667eea),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 32 : 24, 
                              vertical: isTablet ? 16 : 12
                            ),
                          ),
                          child: Text(
                            'Load More Transactions',
                            style: TextStyle(fontSize: isTablet ? 16 : 14),
                          ),
                        ),
                      ),
                    ),
                ] else ...[
                  // Empty transactions state
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: isTablet ? 80 : 64,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                          ),
                          SizedBox(height: isTablet ? 20 : 16),
                          Text(
                            'No transactions found',
                            style: TextStyle(
                              fontSize: isTablet ? 20 : 18,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Transactions will appear here when they are made',
                            style: TextStyle(
                              fontSize: isTablet ? 16 : 14,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],

              // Empty State
              if (!isLoading && error == null && monthlyRevenue == null)
                Container(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.attach_money,
                          size: isTablet ? 80 : 64,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                        ),
                        SizedBox(height: isTablet ? 20 : 16),
                        Text(
                          'No earnings data available',
                          style: TextStyle(
                            fontSize: isTablet ? 20 : 18,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Select a salon to view earnings',
                          style: TextStyle(
                            fontSize: isTablet ? 16 : 14,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevenueBreakdownCard(RevenueBreakdown breakdown, bool isTablet) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF667eea),
          child: Icon(
            Icons.spa,
            color: Colors.white,
          ),
        ),
        title: Text(
          breakdown.serviceName,
          style: TextStyle(fontSize: isTablet ? 16 : 14),
        ),
        subtitle: Text(
          '${breakdown.count} transactions',
          style: TextStyle(fontSize: isTablet ? 14 : 12),
        ),
        trailing: Text(
          '\$${breakdown.amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 16 : 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction, bool isTablet) {
    // Format the payment date
    final paymentDate = DateTime.tryParse(transaction.paymentDate);
    final formattedDate = paymentDate != null 
        ? '${paymentDate.day}/${paymentDate.month}/${paymentDate.year} ${paymentDate.hour}:${paymentDate.minute.toString().padLeft(2, '0')}'
        : 'Unknown date';

    // Get service names
    final serviceNames = transaction.appointment.services.map((service) => service.name).join(', ');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with amount and status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '\$${transaction.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: transaction.amount > 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: isTablet ? 24 : 20,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Payment: ${transaction.method.toUpperCase()}',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 16 : 12, 
                    vertical: isTablet ? 8 : 6
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(transaction.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getStatusColor(transaction.status).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    transaction.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(transaction.status),
                      fontSize: isTablet ? 14 : 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: isTablet ? 20 : 16),
            
            // Appointment details
            Container(
              padding: EdgeInsets.all(isTablet ? 16 : 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: isTablet ? 18 : 16,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Appointment Details',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isTablet ? 12 : 8),
                  
                  // Client and Staff info
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Client: ${transaction.appointment.user.name}',
                              style: TextStyle(
                                fontSize: isTablet ? 15 : 13,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'Phone: ${transaction.appointment.user.phone}',
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Stylist: ${transaction.appointment.staff.name}',
                              style: TextStyle(
                                fontSize: isTablet ? 15 : 13,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'Duration: ${transaction.appointment.duration} min',
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: isTablet ? 12 : 8),
                  
                  // Services
                  if (transaction.appointment.services.isNotEmpty) ...[
                    Text(
                      'Services: $serviceNames',
                      style: TextStyle(
                        fontSize: isTablet ? 15 : 13,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  
                  // Appointment time
                  Text(
                    'Time: ${_formatDateTime(transaction.appointment.startAt)} - ${_formatDateTime(transaction.appointment.endAt)}',
                    style: TextStyle(
                      fontSize: isTablet ? 14 : 12,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: isTablet ? 16 : 12),
            
            // Transaction details
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Date: $formattedDate',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      if (transaction.refundAmount > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Refund: \$${transaction.refundAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: isTablet ? 14 : 12,
                            color: Colors.red[400],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (transaction.refundReason != null) ...[
                          Text(
                            'Reason: ${transaction.refundReason}',
                            style: TextStyle(
                              fontSize: isTablet ? 13 : 11,
                              color: Colors.red[400],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Status: ${transaction.appointment.status}',
                      style: TextStyle(
                        fontSize: isTablet ? 13 : 11,
                        color: _getAppointmentStatusColor(transaction.appointment.status),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown';
    }
  }

  Color _getAppointmentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'booked':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildRevenueStat(String label, String value, Color color, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 14 : 12,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        SizedBox(height: isTablet ? 4 : 2),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 22 : 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
} 