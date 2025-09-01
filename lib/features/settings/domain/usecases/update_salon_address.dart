import '../repositories/address_repository.dart';
import '../entities/salon_address.dart';

class UpdateSalonAddress {
  final AddressRepository _repository;

  UpdateSalonAddress(this._repository);

  Future<SalonAddress> call({
    required String salonId,
    required String streetAddress,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) async {
    return await _repository.updateSalonAddress(
      salonId: salonId,
      streetAddress: streetAddress,
      city: city,
      state: state,
      zipCode: zipCode,
      country: country,
    );
  }
} 