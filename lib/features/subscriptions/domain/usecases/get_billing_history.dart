import '../repositories/subscription_plans_repository.dart';
import '../entities/billing_history.dart';

class GetBillingHistory {
  final SubscriptionPlansRepository _repository;

  GetBillingHistory(this._repository);

  Future<List<BillingHistory>> call([String? salonId]) async {
    return await _repository.getBillingHistory(salonId);
  }
}
