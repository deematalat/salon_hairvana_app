import '../repositories/subscription_plans_repository.dart';
import '../entities/subscription_plan.dart';

class GetAllSubscriptionPlans {
  final SubscriptionPlansRepository _repository;

  GetAllSubscriptionPlans(this._repository);

  Future<List<SubscriptionPlan>> call() async {
    return await _repository.getAllSubscriptionPlans();
  }
}

