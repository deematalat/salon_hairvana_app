class MonthlyRevenue {
  final String salonId;
  final int year;
  final int month;
  final double totalRevenue;
  final int totalTransactions;
  final double averageTransactionValue;
  final List<RevenueBreakdown> revenueBreakdown;

  const MonthlyRevenue({
    required this.salonId,
    required this.year,
    required this.month,
    required this.totalRevenue,
    required this.totalTransactions,
    required this.averageTransactionValue,
    required this.revenueBreakdown,
  });

  factory MonthlyRevenue.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenue(
      salonId: json['salonId'] ?? '',
      year: json['year'] ?? 0,
      month: json['month'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      totalTransactions: json['totalTransactions'] ?? 0,
      averageTransactionValue: (json['averageTransactionValue'] ?? 0).toDouble(),
      revenueBreakdown: (json['revenueBreakdown'] as List<dynamic>?)
          ?.map((item) => RevenueBreakdown.fromJson(item))
          .toList() ?? [],
    );
  }
}

class RevenueBreakdown {
  final String serviceName;
  final double amount;
  final int count;

  const RevenueBreakdown({
    required this.serviceName,
    required this.amount,
    required this.count,
  });

  factory RevenueBreakdown.fromJson(Map<String, dynamic> json) {
    return RevenueBreakdown(
      serviceName: json['serviceName'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      count: json['count'] ?? 0,
    );
  }
} 