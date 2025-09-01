class TransactionHistory {
  final String salonId;
  final List<Transaction> transactions;
  final Pagination pagination;
  final TransactionSummary summary;

  const TransactionHistory({
    required this.salonId,
    required this.transactions,
    required this.pagination,
    required this.summary,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) {
    return TransactionHistory(
      salonId: json['salonId'] ?? '',
      transactions: (json['transactions'] as List<dynamic>?)
          ?.map((item) => Transaction.fromJson(item))
          .toList() ?? [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
      summary: TransactionSummary.fromJson(json['summary'] ?? {}),
    );
  }
}

class Transaction {
  final String id;
  final double amount;
  final String method;
  final String status;
  final String transactionId;
  final String paymentDate;
  final double refundAmount;
  final String? refundReason;
  final String createdAt;
  final Appointment appointment;

  const Transaction({
    required this.id,
    required this.amount,
    required this.method,
    required this.status,
    required this.transactionId,
    required this.paymentDate,
    required this.refundAmount,
    this.refundReason,
    required this.createdAt,
    required this.appointment,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      method: json['method'] ?? '',
      status: json['status'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      paymentDate: json['payment_date'] ?? '',
      refundAmount: double.tryParse(json['refund_amount']?.toString() ?? '0') ?? 0.0,
      refundReason: json['refund_reason'],
      createdAt: json['created_at'] ?? '',
      appointment: Appointment.fromJson(json['appointment'] ?? {}),
    );
  }
}

class Appointment {
  final String id;
  final String userId;
  final String salonId;
  final String staffId;
  final String startAt;
  final String endAt;
  final String status;
  final String? notes;
  final double totalPrice;
  final int duration;
  final String? specialRequests;
  final String? cancellationReason;
  final String? cancelledAt;
  final String? cancelledBy;
  final String createdAt;
  final String updatedAt;
  final User user;
  final Staff staff;
  final List<AppointmentService> services;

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
    required this.user,
    required this.staff,
    required this.services,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      salonId: json['salon_id'] ?? '',
      staffId: json['staff_id'] ?? '',
      startAt: json['start_at'] ?? '',
      endAt: json['end_at'] ?? '',
      status: json['status'] ?? '',
      notes: json['notes'],
      totalPrice: double.tryParse(json['total_price']?.toString() ?? '0') ?? 0.0,
      duration: json['duration'] ?? 0,
      specialRequests: json['special_requests'],
      cancellationReason: json['cancellation_reason'],
      cancelledAt: json['cancelled_at'],
      cancelledBy: json['cancelled_by'],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      staff: Staff.fromJson(json['staff'] ?? {}),
      services: (json['services'] as List<dynamic>?)
          ?.map((item) => AppointmentService.fromJson(item))
          .toList() ?? [],
    );
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatar;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      avatar: json['avatar'],
    );
  }
}

class Staff {
  final String id;
  final String name;
  final String? avatar;

  const Staff({
    required this.id,
    required this.name,
    this.avatar,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'],
    );
  }
}

class AppointmentService {
  final String id;
  final String name;
  final double price;
  final int duration;
  final AppointmentServiceDetails appointmentServices;

  const AppointmentService({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.appointmentServices,
  });

  factory AppointmentService.fromJson(Map<String, dynamic> json) {
    return AppointmentService(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      duration: json['duration'] ?? 0,
      appointmentServices: AppointmentServiceDetails.fromJson(json['appointment_services'] ?? {}),
    );
  }
}

class AppointmentServiceDetails {
  final String createdAt;
  final String updatedAt;
  final String serviceId;
  final String appointmentId;

  const AppointmentServiceDetails({
    required this.createdAt,
    required this.updatedAt,
    required this.serviceId,
    required this.appointmentId,
  });

  factory AppointmentServiceDetails.fromJson(Map<String, dynamic> json) {
    return AppointmentServiceDetails(
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      serviceId: json['service_id'] ?? '',
      appointmentId: json['appointment_id'] ?? '',
    );
  }
}

class Pagination {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

class TransactionSummary {
  final double totalAmount;
  final int totalTransactions;
  final double averageAmount;

  const TransactionSummary({
    required this.totalAmount,
    required this.totalTransactions,
    required this.averageAmount,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      totalTransactions: json['totalTransactions'] ?? 0,
      averageAmount: (json['averageAmount'] ?? 0).toDouble(),
    );
  }
} 