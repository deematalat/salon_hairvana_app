import '../entities/earning.dart';
import '../entities/monthly_revenue.dart';
import '../entities/transaction_history.dart';
import '../entities/earnings_summary.dart';
 
abstract class EarningsRepository {
  Future<EarningsSummaryResponse> getEarningsSummary();
  Future<MonthlyRevenue> getMonthlyRevenue({String? salonId, int? year, int? month});
  Future<TransactionHistory> getTransactionHistory({String? salonId, int page = 1, int limit = 20});
  Future<TransactionHistory> getPaidTransactionsInRange({
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int limit = 20,
  });
} 