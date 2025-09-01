import '../../domain/repositories/service_repository.dart';
import '../../../../core/models/shared_models.dart';

class AddExistingServiceToSalon {
  final ServiceRepository _repository;

  AddExistingServiceToSalon(this._repository);

  Future<Service> call(String serviceId) async {
    return await _repository.addExistingServiceToSalon(serviceId);
  }
} 