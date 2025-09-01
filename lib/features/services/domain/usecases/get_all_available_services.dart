import '../../domain/repositories/service_repository.dart';
import '../../../../core/models/shared_models.dart';

class GetAllAvailableServices {
  final ServiceRepository _repository;

  GetAllAvailableServices(this._repository);

  Future<List<Service>> call() async {
    return await _repository.getAllAvailableServices();
  }
} 