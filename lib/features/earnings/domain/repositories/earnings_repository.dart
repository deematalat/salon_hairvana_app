import '../entities/earning.dart';
import '../entities/monthly_revenue.dart';
import '../entities/transaction_history.dart';
 
abstract class EarningsRepository {
  Future<MonthlyRevenue> getMonthlyRevenue({int? year, int? month});
  Future<TransactionHistory> getTransactionHistory({int page = 1, int limit = 20});
  Future<TransactionHistory> getPaidTransactionsInRange({
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int limit = 20,
  });
} 