import '../repositories/address_repository.dart';

class DeleteSalonAddress {
  final AddressRepository _repository;

  DeleteSalonAddress(this._repository);

  Future<void> call(String salonId) async {
    return await _repository.deleteSalonAddress(salonId);
  }
} 