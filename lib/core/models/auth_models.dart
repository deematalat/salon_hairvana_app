

import '../../features/settings/domain/entities/salon_info.dart';

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class LoginResponse {
  final bool success;
  final String token;
  final String? refreshToken;
  final User user;

  LoginResponse({
    required this.success,
    required this.token,
    this.refreshToken,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      token: json['accessToken'] ?? json['token'] ?? '',
      refreshToken: json['refreshToken'],
      user: User.fromJson(json['user'] ?? {}),
    );
  }
}

class User {
  final String id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
    };
  }
}

class RegisterResponse {
  final bool success;
  final String message;
  final User? user;
  final String? token;

  RegisterResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      token: json['accessToken'] ?? json['token'],
    );
  }
}

class VerifySalonRequest {
  final List<String> documents;

  VerifySalonRequest({
    required this.documents,
  });

  Map<String, dynamic> toJson() {
    return {
      'documents': documents,
    };
  }
}

class VerifySalonResponse {
  final bool success;
  final Document? document;

  VerifySalonResponse({
    required this.success,
    this.document,
  });

  factory VerifySalonResponse.fromJson(Map<String, dynamic> json) {
    return VerifySalonResponse(
      success: json['success'] ?? false,
      document: json['document'] != null ? Document.fromJson(json['document']) : null,
    );
  }
}

class Document {
  final String id;
  final String ownerId;
  final String commercialRegistrationUrl;
  final String certificateUrl;
  final String? additionalInfo;
  final String updatedAt;
  final String createdAt;

  Document({
    required this.id,
    required this.ownerId,
    required this.commercialRegistrationUrl,
    required this.certificateUrl,
    this.additionalInfo,
    required this.updatedAt,
    required this.createdAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? '',
      ownerId: json['owner_id'] ?? '',
      commercialRegistrationUrl: json['commercial_registration_url'] ?? '',
      certificateUrl: json['certificate_url'] ?? '',
      additionalInfo: json['additional_info'],
      updatedAt: json['updatedAt'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class VerifyRequest {
  final String commercialDoc;
  final String stylistCert;
  final String? additionalInfo;

  VerifyRequest({
    required this.commercialDoc,
    required this.stylistCert,
    this.additionalInfo,
  });

  Map<String, dynamic> toJson() {
    return {
      'commercial_doc': commercialDoc,
      'stylist_cert': stylistCert,
      if (additionalInfo != null) 'additional_info': additionalInfo,
    };
  }
}

class AuthResponse {
  final bool success;
  final String message;
  final User user;
  final Salon? salon;

  AuthResponse({
    required this.success,
    required this.message,
    required this.user,
    this.salon,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      salon: json['salon'] != null ? Salon.fromJson(json['salon']) : null,
    );
  }
}

class Salon {
  final String id;
  final String name;

  Salon({
    required this.id,
    required this.name,
  });

  factory Salon.fromJson(Map<String, dynamic> json) {
    return Salon(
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

class ForgotPasswordRequest {
  final String email;

  ForgotPasswordRequest({
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }
}

class ResetPasswordRequest {
  final String token;
  final String password;
  final String passwordConfirmation;

  ResetPasswordRequest({
    required this.token,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }
}

class LogoutResponse {
  final bool success;
  final String message;

  LogoutResponse({
    required this.success,
    required this.message,
  });

  factory LogoutResponse.fromJson(Map<String, dynamic> json) {
    return LogoutResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class SalonResponse {
  final bool success;
  final SalonInfo salon;

  SalonResponse({
    required this.success,
    required this.salon,
  });

  factory SalonResponse.fromJson(Map<String, dynamic> json) {
    return SalonResponse(
      success: json['success'] ?? false,
      salon: SalonInfo.fromJson(json['salon'] ?? {}),
    );
  }
}

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final int? statusCode;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>)? fromJson) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJson != null ? fromJson(json['data']) : null,
      statusCode: json['status_code'],
    );
  }

  factory ApiResponse.error(String message, [int? statusCode]) {
    return ApiResponse(
      success: false,
      message: message,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.success(T data, [String message = 'Success']) {
    return ApiResponse(
      success: true,
      message: message,
      data: data,
    );
  }
} 