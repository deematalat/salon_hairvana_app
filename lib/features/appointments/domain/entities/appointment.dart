import '../../../../core/utils/logger.dart';

class Appointment {
  final String id;
  final String userId;
  final String salonId;
  final String staffId;
  final DateTime startAt;
  final DateTime endAt;
  final String status;
  final String? notes;
  final double totalPrice;
  final int duration;
  final String? specialRequests;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SalonInfo? salon;
  final List<Service> services;
  final StaffInfo? staff;
  final UserInfo? user;
  final PaymentInfo? payment;

  const Appointment({
    required this.id,
    required this.userId,
    required this.salonId,
    required this.staffId,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.notes,
    required this.totalPrice,
    required this.duration,
    this.specialRequests,
    this.cancellationReason,
    this.cancelledAt,
    this.cancelledBy,
    required this.createdAt,
    required this.updatedAt,
    this.salon,
    required this.services,
    this.staff,
    this.user,
    this.payment,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    try {
      Logger.info('Parsing appointment JSON: $json');
      
      final appointment = Appointment(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        salonId: json['salon_id'] ?? '',
        staffId: json['staff_id'] ?? '',
        startAt: DateTime.parse(json['start_at'] ?? DateTime.now().toIso8601String()),
        endAt: DateTime.parse(json['end_at'] ?? DateTime.now().toIso8601String()),
        status: json['status'] ?? '',
        notes: json['notes'],
        totalPrice: double.tryParse(json['total_price']?.toString() ?? '0') ?? 0.0,
        duration: json['duration'] ?? 0,
        specialRequests: json['special_requests'],
        cancellationReason: json['cancellation_reason'],
        cancelledAt: json['cancelled_at'] != null ? DateTime.parse(json['cancelled_at']) : null,
        cancelledBy: json['cancelled_by'],
        createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
        salon: json['salon'] != null ? 
            (() {
              try {
                return SalonInfo.fromJson(json['salon']);
              } catch (e) {
                Logger.error('Error parsing salon: $e');
                Logger.error('Salon data: ${json['salon']}');
                return null;
              }
            })() : null,
        services: (json['services'] as List<dynamic>? ?? [])
            .map((service) {
              try {
                return Service.fromJson(service);
              } catch (e) {
                Logger.error('Error parsing service: $e');
                Logger.error('Service data: $service');
                // Return a default service to avoid failing completely
                return Service(
                  id: service['id']?.toString() ?? '',
                  name: service['name']?.toString() ?? '',
                  price: double.tryParse(service['price']?.toString() ?? '0') ?? 0.0,
                  duration: service['duration'] ?? 0,
                  description: service['description']?.toString() ?? '',
                  appointmentServices: service['appointment_services'] != null 
                      ? AppointmentService.fromJson(service['appointment_services'])
                      : null,
                );
              }
            })
            .toList(),
        staff: json['staff'] != null ? 
            (() {
              try {
                return StaffInfo.fromJson(json['staff']);
              } catch (e) {
                Logger.error('Error parsing staff: $e');
                Logger.error('Staff data: ${json['staff']}');
                return null;
              }
            })() : null,
        user: json['user'] != null ? 
            (() {
              try {
                return UserInfo.fromJson(json['user']);
              } catch (e) {
                Logger.error('Error parsing user: $e');
                Logger.error('User data: ${json['user']}');
                return null;
              }
            })() : null,
        payment: json['payment'] != null ? 
            (() {
              try {
                return PaymentInfo.fromJson(json['payment']);
              } catch (e) {
                Logger.error('Error parsing payment: $e');
                Logger.error('Payment data: ${json['payment']}');
                return null;
              }
            })() : null,
      );
      
      Logger.info('Successfully parsed appointment: ID=${appointment.id}, Status=${appointment.status}');
      return appointment;
    } catch (e) {
      Logger.error('Error parsing appointment JSON: $e');
      Logger.error('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'salon_id': salonId,
      'staff_id': staffId,
      'start_at': startAt.toIso8601String(),
      'end_at': endAt.toIso8601String(),
      'status': status,
      'notes': notes,
      'total_price': totalPrice,
      'duration': duration,
      'special_requests': specialRequests,
      'cancellation_reason': cancellationReason,
      'cancelled_at': cancelledAt?.toIso8601String(),
      'cancelled_by': cancelledBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'salon': salon?.toJson(),
      'services': services.map((service) => service.toJson()).toList(),
      'staff': staff?.toJson(),
      'user': user?.toJson(),
      'payment': payment?.toJson(),
    };
  }
}

class SalonInfo {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? address;

  const SalonInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.address,
  });

  factory SalonInfo.fromJson(Map<String, dynamic> json) {
    return SalonInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
    };
  }
}

class Service {
  final String id;
  final String name;
  final double price;
  final int duration;
  final String description;
  final AppointmentService? appointmentServices;

  const Service({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.description,
    this.appointmentServices,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      duration: json['duration'] ?? 0,
      description: json['description'] ?? '',
      appointmentServices: json['appointment_services'] != null 
          ? AppointmentService.fromJson(json['appointment_services']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'duration': duration,
      'description': description,
      'appointment_services': appointmentServices?.toJson(),
    };
  }
}

class AppointmentService {
  final double price;

  const AppointmentService({required this.price});

  factory AppointmentService.fromJson(Map<String, dynamic> json) {
    return AppointmentService(
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price': price,
    };
  }
}

class StaffInfo {
  final String id;
  final String name;
  final String? avatar;
  final String? bio;
  final List<String> specializations;
  final String role;

  const StaffInfo({
    required this.id,
    required this.name,
    this.avatar,
    this.bio,
    required this.specializations,
    required this.role,
  });

  factory StaffInfo.fromJson(Map<String, dynamic> json) {
    return StaffInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'],
      bio: json['bio'],
      specializations: (json['specializations'] as List<dynamic>? ?? [])
          .map((spec) => spec.toString())
          .toList(),
      role: json['role'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'bio': bio,
      'specializations': specializations,
      'role': role,
    };
  }
}

class UserInfo {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;

  const UserInfo({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
    };
  }
}

class PaymentInfo {
  final String id;
  final String status;
  final double amount;
  final String method;
  final DateTime? paidAt;

  const PaymentInfo({
    required this.id,
    required this.status,
    required this.amount,
    required this.method,
    this.paidAt,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      id: json['id'] ?? '',
      status: json['status'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      method: json['method'] ?? '',
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'amount': amount,
      'method': method,
      'paid_at': paidAt?.toIso8601String(),
    };
  }
} 