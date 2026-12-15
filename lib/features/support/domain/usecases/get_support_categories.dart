import '../entities/support_category.dart';
import '../repositories/support_repository.dart';

class GetSupportCategories {
  final SupportRepository repository;

  GetSupportCategories(this.repository);

  Future<List<SupportCategory>> call() async {
    return await repository.getSupportCategories();
  }
}








