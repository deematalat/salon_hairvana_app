class EarningsSummary {
  final String totalEarnings;
  final int totalAppointments;
  final int completedAppointments;
  final int pendingPayments;

  const EarningsSummary({
    required this.totalEarnings,
    required this.totalAppointments,
    required this.completedAppointments,
    required this.pendingPayments,
  });

  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    return EarningsSummary(
      totalEarnings: json['totalEarnings']?.toString() ?? '0.00',
      totalAppointments: json['totalAppointments'] ?? 0,
      completedAppointments: json['completedAppointments'] ?? 0,
      pendingPayments: json['pendingPayments'] ?? 0,
    );
  }
}

class EarningsBySalon {
  final String salonId;
  final String salonName;
  final double totalEarnings;
  final int totalAppointments;
  final int completedAppointments;

  const EarningsBySalon({
    required this.salonId,
    required this.salonName,
    required this.totalEarnings,
    required this.totalAppointments,
    required this.completedAppointments,
  });

  factory EarningsBySalon.fromJson(Map<String, dynamic> json) {
    return EarningsBySalon(
      salonId: json['salonId']?.toString() ?? '',
      salonName: json['salonName']?.toString() ?? '',
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      totalAppointments: json['totalAppointments'] ?? 0,
      completedAppointments: json['completedAppointments'] ?? 0,
    );
  }
}

class RecentAppointment {
  final String id;
  final String salonName;
  final String startAt;
  final String status;
  final String totalPrice;
  final String paymentStatus;

  const RecentAppointment({
    required this.id,
    required this.salonName,
    required this.startAt,
    required this.status,
    required this.totalPrice,
    required this.paymentStatus,
  });

  factory RecentAppointment.fromJson(Map<String, dynamic> json) {
    return RecentAppointment(
      id: json['id']?.toString() ?? '',
      salonName: json['salonName']?.toString() ?? '',
      startAt: json['startAt']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      totalPrice: json['totalPrice']?.toString() ?? '0.00',
      paymentStatus: json['paymentStatus']?.toString() ?? '',
    );
  }
}

class EarningsSummaryResponse {
  final EarningsSummary summary;
  final List<EarningsBySalon> earningsBySalon;
  final List<RecentAppointment> recentAppointments;

  const EarningsSummaryResponse({
    required this.summary,
    required this.earningsBySalon,
    required this.recentAppointments,
  });

  factory EarningsSummaryResponse.fromJson(Map<String, dynamic> json) {
    return EarningsSummaryResponse(
      summary: EarningsSummary.fromJson(json['summary'] ?? {}),
      earningsBySalon: (json['earningsBySalon'] as List<dynamic>?)
          ?.map((item) => EarningsBySalon.fromJson(item))
          .toList() ?? [],
      recentAppointments: (json['recentAppointments'] as List<dynamic>?)
          ?.map((item) => RecentAppointment.fromJson(item))
          .toList() ?? [],
    );
  }
}












