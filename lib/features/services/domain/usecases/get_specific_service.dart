import '../../domain/repositories/service_repository.dart';
import '../../../../core/models/shared_models.dart';

class GetSpecificService {
  final ServiceRepository _repository;

  GetSpecificService(this._repository);

  Future<Service> call(String serviceId) async {
    return await _repository.getSpecificService(serviceId);
  }
} 