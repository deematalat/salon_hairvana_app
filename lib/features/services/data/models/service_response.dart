import '../../../../core/models/shared_models.dart';

class ServicesResponse {
  final bool success;
  final List<Service> data;
  final int total;

  ServicesResponse({
    required this.success,
    required this.data,
    required this.total,
  });

  factory ServicesResponse.fromJson(Map<String, dynamic> json) {
    return ServicesResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => Service.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      total: json['total'] ?? 0,
    );
  }
}

class ServiceResponse {
  final bool success;
  final String? message;
  final Service service;

  ServiceResponse({
    required this.success,
    this.message,
    required this.service,
  });

  factory ServiceResponse.fromJson(Map<String, dynamic> json) {
    return ServiceResponse(
      success: json['success'] ?? false,
      message: json['message'],
      service: Service.fromJson(json['data'] ?? {}),
    );
  }
}

class DeleteServiceResponse {
  final bool success;
  final String? message;

  DeleteServiceResponse({
    required this.success,
    this.message,
  });

  factory DeleteServiceResponse.fromJson(Map<String, dynamic> json) {
    return DeleteServiceResponse(
      success: json['success'] ?? false,
      message: json['message'],
    );
  }
} 