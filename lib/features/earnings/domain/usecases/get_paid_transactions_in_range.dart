import '../entities/transaction_history.dart';
import '../repositories/earnings_repository.dart';

class GetPaidTransactionsInRange {
  final EarningsRepository repository;

  GetPaidTransactionsInRange(this.repository);

  Future<TransactionHistory> call({
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int limit = 20,
  }) {
    return repository.getPaidTransactionsInRange(
      startDate: startDate,
      endDate: endDate,
      page: page,
      limit: limit,
    );
  }
} 