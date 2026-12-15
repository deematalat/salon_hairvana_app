class SupportCategory {
  final String value;
  final String label;
  final String description;

  const SupportCategory({
    required this.value,
    required this.label,
    required this.description,
  });

  factory SupportCategory.fromJson(Map<String, dynamic> json) {
    return SupportCategory(
      value: json['value'] ?? '',
      label: json['label'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
      'description': description,
    };
  }

  SupportCategory copyWith({
    String? value,
    String? label,
    String? description,
  }) {
    return SupportCategory(
      value: value ?? this.value,
      label: label ?? this.label,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportCategory &&
        other.value == value &&
        other.label == label &&
        other.description == description;
  }

  @override
  int get hashCode {
    return value.hashCode ^ label.hashCode ^ description.hashCode;
  }

  @override
  String toString() {
    return 'SupportCategory(value: $value, label: $label, description: $description)';
  }
}








