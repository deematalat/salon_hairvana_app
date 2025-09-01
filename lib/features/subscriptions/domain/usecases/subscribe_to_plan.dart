import '../repositories/subscription_plans_repository.dart';

class SubscribeToPlan {
  final SubscriptionPlansRepository _repository;

  SubscribeToPlan(this._repository);

  Future<Map<String, dynamic>> call(String planId) async {
    return await _repository.subscribe(planId);
  }
}

