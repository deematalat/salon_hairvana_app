import '../entities/support_statistics.dart';
import '../repositories/support_repository.dart';

class GetSupportStatistics {
  final SupportRepository repository;

  GetSupportStatistics(this.repository);

  Future<SupportStatistics> call() async {
    return await repository.getSupportStatistics();
  }
}










