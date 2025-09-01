class SubscriptionUpgradeResponse {
  final bool success;
  final String message;
  final SubscriptionUpgradeData? data;

  const SubscriptionUpgradeResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SubscriptionUpgradeResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionUpgradeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null 
          ? SubscriptionUpgradeData.fromJson(json['data']) 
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

class SubscriptionUpgradeData {
  final String upgradeType;
  final SubscriptionPlanInfo currentPlan;
  final SubscriptionPlanInfo nextPlan;
  final double? upgradeCost;
  final double? downgradeAdjustment;
  final String billingCycle;
  final String nextStep;
  final PaymentRequestData paymentRequestData;

  const SubscriptionUpgradeData({
    required this.upgradeType,
    required this.currentPlan,
    required this.nextPlan,
    this.upgradeCost,
    this.downgradeAdjustment,
    required this.billingCycle,
    required this.nextStep,
    required this.paymentRequestData,
  });

  factory SubscriptionUpgradeData.fromJson(Map<String, dynamic> json) {
    return SubscriptionUpgradeData(
      upgradeType: json['upgradeType'] ?? '',
      currentPlan: SubscriptionPlanInfo.fromJson(json['currentPlan'] ?? {}),
      nextPlan: SubscriptionPlanInfo.fromJson(json['nextPlan'] ?? {}),
      upgradeCost: json['upgradeCost'] != null ? (json['upgradeCost']).toDouble() : null,
      downgradeAdjustment: json['downgradeAdjustment'] != null ? (json['downgradeAdjustment']).toDouble() : null,
      billingCycle: json['billingCycle'] ?? 'monthly',
      nextStep: json['nextStep'] ?? '',
      paymentRequestData: PaymentRequestData.fromJson(json['paymentRequestData'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'upgradeType': upgradeType,
      'currentPlan': currentPlan.toJson(),
      'nextPlan': nextPlan.toJson(),
      if (upgradeCost != null) 'upgradeCost': upgradeCost,
      if (downgradeAdjustment != null) 'downgradeAdjustment': downgradeAdjustment,
      'billingCycle': billingCycle,
      'nextStep': nextStep,
      'paymentRequestData': paymentRequestData.toJson(),
    };
  }

  // Helper methods
  bool get isUpgrade => upgradeType.toLowerCase() == 'upgrade';
  bool get isDowngrade => upgradeType.toLowerCase() == 'downgrade';
  
  double get costOrAdjustment {
    if (isUpgrade && upgradeCost != null) return upgradeCost!;
    if (isDowngrade && downgradeAdjustment != null) return downgradeAdjustment!;
    return 0.0;
  }
}

class SubscriptionPlanInfo {
  final String id;
  final String name;
  final String price;

  const SubscriptionPlanInfo({
    required this.id,
    required this.name,
    required this.price,
  });

  factory SubscriptionPlanInfo.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: json['price'] ?? '0.00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
    };
  }

  double get priceAsDouble => double.tryParse(price) ?? 0.0;
}

class PaymentRequestData {
  final String planId;
  final String billingCycle;
  final String upgradeType;
  final String currentSubscriptionId;
  final double? upgradeCost;
  final double? downgradeAdjustment;
  final String currentAmount;
  final String newAmount;

  const PaymentRequestData({
    required this.planId,
    required this.billingCycle,
    required this.upgradeType,
    required this.currentSubscriptionId,
    this.upgradeCost,
    this.downgradeAdjustment,
    required this.currentAmount,
    required this.newAmount,
  });

  factory PaymentRequestData.fromJson(Map<String, dynamic> json) {
    return PaymentRequestData(
      planId: json['planId'] ?? '',
      billingCycle: json['billingCycle'] ?? 'monthly',
      upgradeType: json['upgradeType'] ?? '',
      currentSubscriptionId: json['currentSubscriptionId'] ?? '',
      upgradeCost: json['upgradeCost'] != null ? (json['upgradeCost']).toDouble() : null,
      downgradeAdjustment: json['downgradeAdjustment'] != null ? (json['downgradeAdjustment']).toDouble() : null,
      currentAmount: json['currentAmount'] ?? '0.00',
      newAmount: json['newAmount'] ?? '0.00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'planId': planId,
      'billingCycle': billingCycle,
      'upgradeType': upgradeType,
      'currentSubscriptionId': currentSubscriptionId,
      if (upgradeCost != null) 'upgradeCost': upgradeCost,
      if (downgradeAdjustment != null) 'downgradeAdjustment': downgradeAdjustment,
      'currentAmount': currentAmount,
      'newAmount': newAmount,
    };
  }

  double get currentAmountAsDouble => double.tryParse(currentAmount) ?? 0.0;
  double get newAmountAsDouble => double.tryParse(newAmount) ?? 0.0;
  
  bool get isUpgrade => upgradeType.toLowerCase() == 'upgrade';
  bool get isDowngrade => upgradeType.toLowerCase() == 'downgrade';
  
  double get costOrAdjustment {
    if (isUpgrade && upgradeCost != null) return upgradeCost!;
    if (isDowngrade && downgradeAdjustment != null) return downgradeAdjustment!;
    return 0.0;
  }
}

