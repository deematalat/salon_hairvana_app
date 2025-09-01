import '../repositories/address_repository.dart';
import '../entities/salon_address.dart';

class GetSalonAddress {
  final AddressRepository _repository;

  GetSalonAddress(this._repository);

  Future<SalonAddress> call(String salonId) async {
    return await _repository.getSalonAddress(salonId);
  }
} 