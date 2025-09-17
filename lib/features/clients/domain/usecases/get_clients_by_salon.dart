import '../entities/client.dart';
import '../repositories/client_repository.dart';

class GetClientsBySalon {
  final ClientRepository repository;

  GetClientsBySalon(this.repository);

  Future<List<Client>> call(String salonId) {
    return repository.getClientsBySalon(salonId);
  }
}
