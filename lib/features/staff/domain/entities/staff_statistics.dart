class StaffStatistics {
  final int total;
  final Map<String, int> byStatus;
  final Map<String, int> byRole;
  final String activePercentage;

  const StaffStatistics({
    required this.total,
    required this.byStatus,
    required this.byRole,
    required this.activePercentage,
  });

  factory StaffStatistics.fromJson(Map<String, dynamic> json) {
    return StaffStatistics(
      total: json['total'] ?? 0,
      byStatus: Map<String, int>.from(json['byStatus'] ?? {}),
      byRole: Map<String, int>.from(json['byRole'] ?? {}),
      activePercentage: json['activePercentage']?.toString() ?? '0.00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'byStatus': byStatus,
      'byRole': byRole,
      'activePercentage': activePercentage,
    };
  }

  StaffStatistics copyWith({
    int? total,
    Map<String, int>? byStatus,
    Map<String, int>? byRole,
    String? activePercentage,
  }) {
    return StaffStatistics(
      total: total ?? this.total,
      byStatus: byStatus ?? this.byStatus,
      byRole: byRole ?? this.byRole,
      activePercentage: activePercentage ?? this.activePercentage,
    );
  }
} 