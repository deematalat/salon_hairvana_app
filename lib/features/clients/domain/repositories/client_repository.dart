import '../entities/client.dart';
 
abstract class ClientRepository {
  Future<List<Client>> getClients();
  Future<List<Client>> getClientsBySalon(String salonId);
} 