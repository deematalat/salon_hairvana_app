import '../repositories/earnings_repository.dart';
import '../entities/monthly_revenue.dart';

class GetMonthlyRevenue {
  final EarningsRepository repository;

  GetMonthlyRevenue(this.repository);

  Future<MonthlyRevenue> call({String? salonId, int? year, int? month}) {
    return repository.getMonthlyRevenue(salonId: salonId, year: year, month: month);
  }
} 