import '../repositories/earnings_repository.dart';
import '../entities/monthly_revenue.dart';

class GetMonthlyRevenue {
  final EarningsRepository repository;

  GetMonthlyRevenue(this.repository);

  Future<MonthlyRevenue> call({int? year, int? month}) {
    return repository.getMonthlyRevenue(year: year, month: month);
  }
} 