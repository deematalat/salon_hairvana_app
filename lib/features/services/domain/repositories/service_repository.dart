import '../../../../core/models/shared_models.dart';

abstract class ServiceRepository {
  Future<List<Service>> getServices();
  Future<List<Service>> getAllAvailableServices();
  Future<Service> getSpecificService(String serviceId);
  Future<Service> createService({
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  });
  Future<Service> updateService({
    required String serviceId,
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  });
  Future<void> deleteService(String serviceId);
  Future<Service> addExistingServiceToSalon(String serviceId);
} 