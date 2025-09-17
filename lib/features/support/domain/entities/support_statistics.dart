class SupportStatistics {
  final int total;
  final SupportStatusBreakdown byStatus;
  final List<SupportCategoryBreakdown> byCategory;
  final List<SupportPriorityBreakdown> byPriority;

  const SupportStatistics({
    required this.total,
    required this.byStatus,
    required this.byCategory,
    required this.byPriority,
  });

  factory SupportStatistics.fromJson(Map<String, dynamic> json) {
    return SupportStatistics(
      total: _parseInt(json['total']),
      byStatus: SupportStatusBreakdown.fromJson(json['by_status'] ?? {}),
      byCategory: (json['by_category'] as List<dynamic>?)
          ?.map((item) => SupportCategoryBreakdown.fromJson(item))
          .toList() ?? [],
      byPriority: (json['by_priority'] as List<dynamic>?)
          ?.map((item) => SupportPriorityBreakdown.fromJson(item))
          .toList() ?? [],
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'by_status': byStatus.toJson(),
      'by_category': byCategory.map((item) => item.toJson()).toList(),
      'by_priority': byPriority.map((item) => item.toJson()).toList(),
    };
  }

  SupportStatistics copyWith({
    int? total,
    SupportStatusBreakdown? byStatus,
    List<SupportCategoryBreakdown>? byCategory,
    List<SupportPriorityBreakdown>? byPriority,
  }) {
    return SupportStatistics(
      total: total ?? this.total,
      byStatus: byStatus ?? this.byStatus,
      byCategory: byCategory ?? this.byCategory,
      byPriority: byPriority ?? this.byPriority,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportStatistics &&
        other.total == total &&
        other.byStatus == byStatus &&
        other.byCategory == byCategory &&
        other.byPriority == byPriority;
  }

  @override
  int get hashCode {
    return total.hashCode ^
        byStatus.hashCode ^
        byCategory.hashCode ^
        byPriority.hashCode;
  }

  @override
  String toString() {
    return 'SupportStatistics(total: $total, byStatus: $byStatus, byCategory: $byCategory, byPriority: $byPriority)';
  }
}

class SupportStatusBreakdown {
  final int open;
  final int inProgress;
  final int resolved;
  final int closed;

  const SupportStatusBreakdown({
    required this.open,
    required this.inProgress,
    required this.resolved,
    required this.closed,
  });

  factory SupportStatusBreakdown.fromJson(Map<String, dynamic> json) {
    return SupportStatusBreakdown(
      open: _parseInt(json['open']),
      inProgress: _parseInt(json['in_progress']),
      resolved: _parseInt(json['resolved']),
      closed: _parseInt(json['closed']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'open': open,
      'in_progress': inProgress,
      'resolved': resolved,
      'closed': closed,
    };
  }

  SupportStatusBreakdown copyWith({
    int? open,
    int? inProgress,
    int? resolved,
    int? closed,
  }) {
    return SupportStatusBreakdown(
      open: open ?? this.open,
      inProgress: inProgress ?? this.inProgress,
      resolved: resolved ?? this.resolved,
      closed: closed ?? this.closed,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportStatusBreakdown &&
        other.open == open &&
        other.inProgress == inProgress &&
        other.resolved == resolved &&
        other.closed == closed;
  }

  @override
  int get hashCode {
    return open.hashCode ^
        inProgress.hashCode ^
        resolved.hashCode ^
        closed.hashCode;
  }

  @override
  String toString() {
    return 'SupportStatusBreakdown(open: $open, inProgress: $inProgress, resolved: $resolved, closed: $closed)';
  }
}

class SupportCategoryBreakdown {
  final String category;
  final int count;

  const SupportCategoryBreakdown({
    required this.category,
    required this.count,
  });

  factory SupportCategoryBreakdown.fromJson(Map<String, dynamic> json) {
    return SupportCategoryBreakdown(
      category: json['category'] ?? '',
      count: _parseInt(json['count']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'count': count,
    };
  }

  SupportCategoryBreakdown copyWith({
    String? category,
    int? count,
  }) {
    return SupportCategoryBreakdown(
      category: category ?? this.category,
      count: count ?? this.count,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportCategoryBreakdown &&
        other.category == category &&
        other.count == count;
  }

  @override
  int get hashCode {
    return category.hashCode ^ count.hashCode;
  }

  @override
  String toString() {
    return 'SupportCategoryBreakdown(category: $category, count: $count)';
  }
}

class SupportPriorityBreakdown {
  final String priority;
  final int count;

  const SupportPriorityBreakdown({
    required this.priority,
    required this.count,
  });

  factory SupportPriorityBreakdown.fromJson(Map<String, dynamic> json) {
    return SupportPriorityBreakdown(
      priority: json['priority'] ?? '',
      count: _parseInt(json['count']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'priority': priority,
      'count': count,
    };
  }

  SupportPriorityBreakdown copyWith({
    String? priority,
    int? count,
  }) {
    return SupportPriorityBreakdown(
      priority: priority ?? this.priority,
      count: count ?? this.count,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportPriorityBreakdown &&
        other.priority == priority &&
        other.count == count;
  }

  @override
  int get hashCode {
    return priority.hashCode ^ count.hashCode;
  }

  @override
  String toString() {
    return 'SupportPriorityBreakdown(priority: $priority, count: $count)';
  }
}
