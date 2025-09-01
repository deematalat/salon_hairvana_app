import '../../../../core/models/shared_models.dart';
import '../repositories/service_repository.dart';

class GetServices {
  final ServiceRepository repository;

  GetServices(this.repository);

  Future<List<Service>> call() async {
    return await repository.getServices();
  }
} 