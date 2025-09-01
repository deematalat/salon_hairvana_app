import '../repositories/subscription_plans_repository.dart';
import '../entities/subscription_usage_data.dart';

class GetSubscriptionUsage {
  final SubscriptionPlansRepository _repository;

  GetSubscriptionUsage(this._repository);

  Future<SubscriptionUsageData?> call([String? salonId]) async {
    return await _repository.getSubscriptionUsage(salonId);
  }
}
