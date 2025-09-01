class UpgradePaymentIntentResponse {
  final bool success;
  final String message;
  final UpgradePaymentIntentData? data;

  const UpgradePaymentIntentResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory UpgradePaymentIntentResponse.fromJson(Map<String, dynamic> json) {
    return UpgradePaymentIntentResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null 
          ? UpgradePaymentIntentData.fromJson(json['data']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class UpgradePaymentIntentData {
  final String paymentId;
  final String clientSecret;
  final String amount;
  final String currency;
  final PaymentPlanInfo plan;
  final PaymentOwnerInfo owner;
  final String billingCycle;
  final String upgradeType;
  final String currentSubscriptionId;
  final String expiresAt;

  const UpgradePaymentIntentData({
    required this.paymentId,
    required this.clientSecret,
    required this.amount,
    required this.currency,
    required this.plan,
    required this.owner,
    required this.billingCycle,
    required this.upgradeType,
    required this.currentSubscriptionId,
    required this.expiresAt,
  });

  factory UpgradePaymentIntentData.fromJson(Map<String, dynamic> json) {
    return UpgradePaymentIntentData(
      paymentId: json['paymentId'] ?? '',
      clientSecret: json['clientSecret'] ?? '',
      amount: json['amount'] ?? '0.00',
      currency: json['currency'] ?? 'usd',
      plan: PaymentPlanInfo.fromJson(json['plan'] ?? {}),
      owner: PaymentOwnerInfo.fromJson(json['owner'] ?? {}),
      billingCycle: json['billingCycle'] ?? 'monthly',
      upgradeType: json['upgradeType'] ?? 'upgrade',
      currentSubscriptionId: json['currentSubscriptionId'] ?? '',
      expiresAt: json['expiresAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentId': paymentId,
      'clientSecret': clientSecret,
      'amount': amount,
      'currency': currency,
      'plan': plan.toJson(),
      'owner': owner.toJson(),
      'billingCycle': billingCycle,
      'upgradeType': upgradeType,
      'currentSubscriptionId': currentSubscriptionId,
      'expiresAt': expiresAt,
    };
  }

  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
  DateTime? get expiresAtDateTime {
    try {
      return DateTime.parse(expiresAt);
    } catch (e) {
      return null;
    }
  }
}

class PaymentPlanInfo {
  final String id;
  final String name;
  final String description;

  const PaymentPlanInfo({
    required this.id,
    required this.name,
    required this.description,
  });

  factory PaymentPlanInfo.fromJson(Map<String, dynamic> json) {
    return PaymentPlanInfo(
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

class PaymentOwnerInfo {
  final String id;
  final String name;

  const PaymentOwnerInfo({
    required this.id,
    required this.name,
  });

  factory PaymentOwnerInfo.fromJson(Map<String, dynamic> json) {
    return PaymentOwnerInfo(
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

