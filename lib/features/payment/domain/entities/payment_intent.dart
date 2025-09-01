class PaymentIntent {
  final String paymentId;
  final String clientSecret;
  final String amount;
  final String currency;
  final String status; // 'pending', 'succeeded', 'failed', 'canceled'
  final SubscriptionPlan plan;
  final OwnerInfo owner;
  final String billingCycle;
  final String expiresAt;
  final String? paymentMethodId;

  const PaymentIntent({
    required this.paymentId,
    required this.clientSecret,
    required this.amount,
    required this.currency,
    required this.status,
    required this.plan,
    required this.owner,
    required this.billingCycle,
    required this.expiresAt,
    this.paymentMethodId,
  });

  factory PaymentIntent.fromJson(Map<String, dynamic> json) {
    return PaymentIntent(
      paymentId: json['paymentId'] ?? '',
      clientSecret: json['clientSecret'] ?? '',
      amount: json['amount'] ?? '0.00',
      currency: json['currency'] ?? 'usd',
      status: 'pending', // Default status for new payment intents
      plan: SubscriptionPlan.fromJson(json['plan'] ?? {}),
      owner: OwnerInfo.fromJson(json['owner'] ?? {}),
      billingCycle: json['billingCycle'] ?? 'monthly',
      expiresAt: json['expiresAt'] ?? '',
      paymentMethodId: json['paymentMethodId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentId': paymentId,
      'clientSecret': clientSecret,
      'amount': amount,
      'currency': currency,
      'status': status,
      'plan': plan.toJson(),
      'owner': owner.toJson(),
      'billingCycle': billingCycle,
      'expiresAt': expiresAt,
      'paymentMethodId': paymentMethodId,
    };
  }

  // Helper methods
  String get id => paymentId; // Alias for backward compatibility
  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
  bool get isExpired {
    try {
      final expiryDate = DateTime.parse(expiresAt);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return false;
    }
  }
}

class SubscriptionPlan {
  final String id;
  final String name;
  final String description;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}

class OwnerInfo {
  final String id;
  final String name;

  const OwnerInfo({
    required this.id,
    required this.name,
  });

  factory OwnerInfo.fromJson(Map<String, dynamic> json) {
    return OwnerInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
} 