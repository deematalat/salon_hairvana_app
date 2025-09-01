import '../repositories/subscription_plans_repository.dart';
import '../entities/current_salon_subscription.dart';

class GetCurrentSubscription {
  final SubscriptionPlansRepository _repository;

  GetCurrentSubscription(this._repository);

  Future<CurrentSalonSubscription?> call([String? salonId]) async {
    return await _repository.getCurrentSalonSubscription(salonId);
  }
}

