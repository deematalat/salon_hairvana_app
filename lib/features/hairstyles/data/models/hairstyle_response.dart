import '../../domain/entities/hairstyle.dart';

class HairstyleResponse {
  final bool success;
  final Hairstyle hairstyle;

  HairstyleResponse({
    required this.success,
    required this.hairstyle,
  });

  factory HairstyleResponse.fromJson(Map<String, dynamic> json) {
    return HairstyleResponse(
      success: json['success'] ?? false,
      hairstyle: Hairstyle.fromJson(json['hairstyle'] ?? {}),
    );
  }
}

class HairstylesListResponse {
  final bool success;
  final List<Hairstyle> hairstyles;

  HairstylesListResponse({
    required this.success,
    required this.hairstyles,
  });

  factory HairstylesListResponse.fromJson(Map<String, dynamic> json) {
    return HairstylesListResponse(
      success: json['success'] ?? false,
      hairstyles: json['hairstyles'] != null 
          ? (json['hairstyles'] as List).map((item) => Hairstyle.fromJson(item)).toList()
          : [],
    );
  }
} 