import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/earning.dart';
import '../../domain/entities/monthly_revenue.dart';
import '../../domain/entities/transaction_history.dart';
import '../../domain/usecases/get_monthly_revenue.dart';
import '../../domain/usecases/get_transaction_history.dart';
import '../../domain/usecases/get_paid_transactions_in_range.dart';
import '../../data/repositories/earnings_repository_impl.dart';
import '../../../../core/services/api_service.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

// 1. Repository Provider
final earningsRepositoryProvider = Provider<EarningsRepositoryImpl>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return EarningsRepositoryImpl(apiService);
});

// 2. Use Case Providers
final getMonthlyRevenueProvider = Provider<GetMonthlyRevenue>((ref) {
  final repository = ref.watch(earningsRepositoryProvider);
  return GetMonthlyRevenue(repository);
});

final getTransactionHistoryProvider = Provider<GetTransactionHistory>((ref) {
  final repository = ref.watch(earningsRepositoryProvider);
  return GetTransactionHistory(repository);
});

final getPaidTransactionsInRangeProvider = Provider<GetPaidTransactionsInRange>((ref) {
  final repository = ref.watch(earningsRepositoryProvider);
  return GetPaidTransactionsInRange(repository);
});

// 3. State Notifier Provider for the screen
class EarningsState {
  final MonthlyRevenue? monthlyRevenue;
  final TransactionHistory? transactionHistory;
  final TransactionHistory? paidTransactionsInRange;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final bool hasMorePages;
  final DateTime? selectedStartDate;
  final DateTime? selectedEndDate;
  final int selectedYear;
  final int selectedMonth;

  EarningsState({
    this.monthlyRevenue,
    this.transactionHistory,
    this.paidTransactionsInRange,
    this.isLoading = false,
    this.error,
    this.currentPage = 1,
    this.hasMorePages = false,
    this.selectedStartDate,
    this.selectedEndDate,
    this.selectedYear = 0,
    this.selectedMonth = 0,
  });

  EarningsState copyWith({
    MonthlyRevenue? monthlyRevenue,
    TransactionHistory? transactionHistory,
    TransactionHistory? paidTransactionsInRange,
    bool? isLoading,
    String? error,
    int? currentPage,
    bool? hasMorePages,
    DateTime? selectedStartDate,
    DateTime? selectedEndDate,
    int? selectedYear,
    int? selectedMonth,
  }) {
    return EarningsState(
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      transactionHistory: transactionHistory ?? this.transactionHistory,
      paidTransactionsInRange: paidTransactionsInRange ?? this.paidTransactionsInRange,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMorePages: hasMorePages ?? this.hasMorePages,
      selectedStartDate: selectedStartDate ?? this.selectedStartDate,
      selectedEndDate: selectedEndDate ?? this.selectedEndDate,
      selectedYear: selectedYear ?? this.selectedYear,
      selectedMonth: selectedMonth ?? this.selectedMonth,
    );
  }
}

final earningsNotifierProvider = StateNotifierProvider<EarningsNotifier, EarningsState>((ref) {
  final getMonthlyRevenue = ref.watch(getMonthlyRevenueProvider);
  final getTransactionHistory = ref.watch(getTransactionHistoryProvider);
  final getPaidTransactionsInRange = ref.watch(getPaidTransactionsInRangeProvider);
  
  final notifier = EarningsNotifier(getMonthlyRevenue, getTransactionHistory, getPaidTransactionsInRange);
  
  // Listen to salon changes and automatically refresh data
  ref.listen<SalonOwnerState>(salonOwnerProvider, (previous, next) {
    final selectedSalon = next.selectedSalon;
    if (selectedSalon != null) {
      // Salon has changed, refresh earnings data
      print('Earnings provider: Salon changed to ${selectedSalon.name}');
      // Use Future.microtask to avoid modifying state during build
      Future.microtask(() {
        notifier.loadEarnings();
      });
    }
  });
  
  return notifier;
});

class EarningsNotifier extends StateNotifier<EarningsState> {
  final GetMonthlyRevenue _getMonthlyRevenue;
  final GetTransactionHistory _getTransactionHistory;
  final GetPaidTransactionsInRange _getPaidTransactionsInRange;

  EarningsNotifier(this._getMonthlyRevenue, this._getTransactionHistory, this._getPaidTransactionsInRange) : super(EarningsState()) {
    // Initialize with current year and month
    final now = DateTime.now();
    state = state.copyWith(selectedYear: now.year, selectedMonth: now.month);
    loadEarnings();
  }

  Future<void> loadEarnings() async {
    try {
      state = state.copyWith(isLoading: true, error: null, currentPage: 1);
      
      final monthlyRevenue = await _getMonthlyRevenue(
        year: state.selectedYear,
        month: state.selectedMonth,
      );
      final transactionHistory = await _getTransactionHistory(page: 1, limit: 20);
      
      state = state.copyWith(
        monthlyRevenue: monthlyRevenue,
        transactionHistory: transactionHistory,
        isLoading: false,
        error: null,
        hasMorePages: transactionHistory.pagination.totalPages > 1,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMonthlyRevenueForPeriod({required int year, required int month}) async {
    try {
      state = state.copyWith(isLoading: true, error: null, selectedYear: year, selectedMonth: month);
      
      final monthlyRevenue = await _getMonthlyRevenue(year: year, month: month);
      
      state = state.copyWith(
        monthlyRevenue: monthlyRevenue,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMoreTransactions() async {
    if (state.transactionHistory == null || !state.hasMorePages || state.isLoading) {
      return;
    }

    try {
      final nextPage = state.currentPage + 1;
      final newTransactionHistory = await _getTransactionHistory(page: nextPage, limit: 20);
      
      // Combine existing transactions with new ones
      final combinedTransactions = [
        ...state.transactionHistory!.transactions,
        ...newTransactionHistory.transactions,
      ];
      
      final combinedTransactionHistory = TransactionHistory(
        salonId: newTransactionHistory.salonId,
        transactions: combinedTransactions,
        pagination: newTransactionHistory.pagination,
        summary: newTransactionHistory.summary,
      );
      
      state = state.copyWith(
        transactionHistory: combinedTransactionHistory,
        currentPage: nextPage,
        hasMorePages: nextPage < newTransactionHistory.pagination.totalPages,
      );
    } catch (e) {
      // Don't update state on error for pagination to avoid breaking the UI
      print('Error loading more transactions: $e');
    }
  }

  Future<void> loadPaidTransactionsInRange({
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final paidTransactions = await _getPaidTransactionsInRange(
        startDate: startDate,
        endDate: endDate,
        page: page,
        limit: 20,
      );
      
      state = state.copyWith(
        paidTransactionsInRange: paidTransactions,
        selectedStartDate: startDate,
        selectedEndDate: endDate,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearPaidTransactions() {
    state = state.copyWith(
      paidTransactionsInRange: null,
      selectedStartDate: null,
      selectedEndDate: null,
    );
  }
} 