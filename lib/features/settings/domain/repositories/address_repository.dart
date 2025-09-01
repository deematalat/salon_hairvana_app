import '../entities/salon_address.dart';

abstract class AddressRepository {
  Future<SalonAddress> getSalonAddress(String salonId);
  Future<SalonAddress> createSalonAddress({
    required String salonId,
    required String streetAddress,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  });
  Future<SalonAddress> updateSalonAddress({
    required String salonId,
    required String streetAddress,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  });
  Future<void> deleteSalonAddress(String salonId);
} 