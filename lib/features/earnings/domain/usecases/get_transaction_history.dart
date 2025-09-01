import '../entities/transaction_history.dart';
import '../repositories/earnings_repository.dart';

class GetTransactionHistory {
  final EarningsRepository repository;

  GetTransactionHistory(this.repository);

  Future<TransactionHistory> call({int page = 1, int limit = 20}) {
    return repository.getTransactionHistory(page: page, limit: limit);
  }
} 