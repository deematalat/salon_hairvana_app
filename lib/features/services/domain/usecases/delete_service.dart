import '../repositories/service_repository.dart';

class DeleteService {
  final ServiceRepository repository;

  DeleteService(this.repository);

  Future<void> call(String serviceId) async {
    return await repository.deleteService(serviceId);
  }
} 