import '../../../../core/models/shared_models.dart';
import '../repositories/service_repository.dart';

class UpdateService {
  final ServiceRepository repository;

  UpdateService(this.repository);

  Future<Service> call({
    required String serviceId,
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  }) async {
    return await repository.updateService(
      serviceId: serviceId,
      name: name,
      description: description,
      price: price,
      duration: duration,
      imagePath: imagePath,
      isPopular: isPopular,
      specialOffers: specialOffers,
    );
  }
} 