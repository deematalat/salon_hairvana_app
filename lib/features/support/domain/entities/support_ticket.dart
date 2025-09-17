class SupportTicket {
  final String id;
  final String ticketNumber;
  final String userId;
  final String? assignedTo;
  final String? subscriptionId;
  final String category;
  final String priority;
  final String status;
  final String subject;
  final String description;
  final String? resolutionNotes;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final SupportTicketMetadata metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SupportTicketUser user;
  final SupportTicketSubscription? subscription;
  final SupportTicketUser? assignedAdmin;
  final List<SupportTicketMessage> messages;

  const SupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.userId,
    this.assignedTo,
    this.subscriptionId,
    required this.category,
    required this.priority,
    required this.status,
    required this.subject,
    required this.description,
    this.resolutionNotes,
    this.resolvedAt,
    this.closedAt,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    this.subscription,
    this.assignedAdmin,
    this.messages = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] ?? '',
      ticketNumber: json['ticket_number'] ?? '',
      userId: json['user_id'] ?? '',
      assignedTo: json['assigned_to'],
      subscriptionId: json['subscription_id'],
      category: json['category'] ?? '',
      priority: json['priority'] ?? '',
      status: json['status'] ?? '',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      resolutionNotes: json['resolution_notes'],
      resolvedAt: json['resolved_at'] != null 
          ? DateTime.parse(json['resolved_at']) 
          : null,
      closedAt: json['closed_at'] != null 
          ? DateTime.parse(json['closed_at']) 
          : null,
      metadata: SupportTicketMetadata.fromJson(json['metadata'] ?? {}),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      user: SupportTicketUser.fromJson(json['user'] ?? {}),
      subscription: json['subscription'] != null 
          ? SupportTicketSubscription.fromJson(json['subscription']) 
          : null,
      assignedAdmin: json['assignedAdmin'] != null 
          ? SupportTicketUser.fromJson(json['assignedAdmin']) 
          : null,
      messages: (json['messages'] as List<dynamic>?)
          ?.map((item) => SupportTicketMessage.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_number': ticketNumber,
      'user_id': userId,
      'assigned_to': assignedTo,
      'subscription_id': subscriptionId,
      'category': category,
      'priority': priority,
      'status': status,
      'subject': subject,
      'description': description,
      'resolution_notes': resolutionNotes,
      'resolved_at': resolvedAt?.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
      'metadata': metadata.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'user': user.toJson(),
      'subscription': subscription?.toJson(),
      'assignedAdmin': assignedAdmin?.toJson(),
      'messages': messages.map((message) => message.toJson()).toList(),
    };
  }

  SupportTicket copyWith({
    String? id,
    String? ticketNumber,
    String? userId,
    String? assignedTo,
    String? subscriptionId,
    String? category,
    String? priority,
    String? status,
    String? subject,
    String? description,
    String? resolutionNotes,
    DateTime? resolvedAt,
    DateTime? closedAt,
    SupportTicketMetadata? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    SupportTicketUser? user,
    SupportTicketSubscription? subscription,
    SupportTicketUser? assignedAdmin,
    List<SupportTicketMessage>? messages,
  }) {
    return SupportTicket(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      userId: userId ?? this.userId,
      assignedTo: assignedTo ?? this.assignedTo,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      closedAt: closedAt ?? this.closedAt,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      subscription: subscription ?? this.subscription,
      assignedAdmin: assignedAdmin ?? this.assignedAdmin,
      messages: messages ?? this.messages,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicket &&
        other.id == id &&
        other.ticketNumber == ticketNumber &&
        other.userId == userId &&
        other.assignedTo == assignedTo &&
        other.subscriptionId == subscriptionId &&
        other.category == category &&
        other.priority == priority &&
        other.status == status &&
        other.subject == subject &&
        other.description == description &&
        other.resolutionNotes == resolutionNotes &&
        other.resolvedAt == resolvedAt &&
        other.closedAt == closedAt &&
        other.metadata == metadata &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.user == user &&
        other.subscription == subscription &&
        other.assignedAdmin == assignedAdmin &&
        other.messages == messages;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        ticketNumber.hashCode ^
        userId.hashCode ^
        assignedTo.hashCode ^
        subscriptionId.hashCode ^
        category.hashCode ^
        priority.hashCode ^
        status.hashCode ^
        subject.hashCode ^
        description.hashCode ^
        resolutionNotes.hashCode ^
        resolvedAt.hashCode ^
        closedAt.hashCode ^
        metadata.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        user.hashCode ^
        subscription.hashCode ^
        assignedAdmin.hashCode ^
        messages.hashCode;
  }

  @override
  String toString() {
    return 'SupportTicket(id: $id, ticketNumber: $ticketNumber, subject: $subject, status: $status, priority: $priority)';
  }
}

class SupportTicketMetadata {
  final List<SupportTicketSalon> salons;
  final String createdBy;

  const SupportTicketMetadata({
    required this.salons,
    required this.createdBy,
  });

  factory SupportTicketMetadata.fromJson(Map<String, dynamic> json) {
    return SupportTicketMetadata(
      salons: (json['salons'] as List<dynamic>?)
          ?.map((item) => SupportTicketSalon.fromJson(item))
          .toList() ?? [],
      createdBy: json['created_by'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'salons': salons.map((salon) => salon.toJson()).toList(),
      'created_by': createdBy,
    };
  }

  SupportTicketMetadata copyWith({
    List<SupportTicketSalon>? salons,
    String? createdBy,
  }) {
    return SupportTicketMetadata(
      salons: salons ?? this.salons,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicketMetadata &&
        other.salons == salons &&
        other.createdBy == createdBy;
  }

  @override
  int get hashCode {
    return salons.hashCode ^ createdBy.hashCode;
  }

  @override
  String toString() {
    return 'SupportTicketMetadata(salons: ${salons.length}, createdBy: $createdBy)';
  }
}

class SupportTicketSalon {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? website;
  final String addressId;

  const SupportTicketSalon({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.website,
    required this.addressId,
  });

  factory SupportTicketSalon.fromJson(Map<String, dynamic> json) {
    return SupportTicketSalon(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      website: json['website'],
      addressId: json['address_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'website': website,
      'address_id': addressId,
    };
  }

  SupportTicketSalon copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? website,
    String? addressId,
  }) {
    return SupportTicketSalon(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      addressId: addressId ?? this.addressId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicketSalon &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.phone == phone &&
        other.website == website &&
        other.addressId == addressId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        email.hashCode ^
        phone.hashCode ^
        website.hashCode ^
        addressId.hashCode;
  }

  @override
  String toString() {
    return 'SupportTicketSalon(id: $id, name: $name, email: $email)';
  }
}

class SupportTicketUser {
  final String id;
  final String name;
  final String email;
  final String? avatar;

  const SupportTicketUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
  });

  factory SupportTicketUser.fromJson(Map<String, dynamic> json) {
    return SupportTicketUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
    };
  }

  SupportTicketUser copyWith({
    String? id,
    String? name,
    String? email,
    String? avatar,
  }) {
    return SupportTicketUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicketUser &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.avatar == avatar;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ email.hashCode ^ avatar.hashCode;
  }

  @override
  String toString() {
    return 'SupportTicketUser(id: $id, name: $name, email: $email)';
  }
}

class SupportTicketSubscription {
  final String id;
  final String name;
  final String status;

  const SupportTicketSubscription({
    required this.id,
    required this.name,
    required this.status,
  });

  factory SupportTicketSubscription.fromJson(Map<String, dynamic> json) {
    return SupportTicketSubscription(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
    };
  }

  SupportTicketSubscription copyWith({
    String? id,
    String? name,
    String? status,
  }) {
    return SupportTicketSubscription(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicketSubscription &&
        other.id == id &&
        other.name == name &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ status.hashCode;
  }

  @override
  String toString() {
    return 'SupportTicketSubscription(id: $id, name: $name, status: $status)';
  }
}

// Request model for creating a support ticket
class CreateSupportTicketRequest {
  final String category;
  final String? priority;
  final String subject;
  final String description;

  const CreateSupportTicketRequest({
    required this.category,
    this.priority,
    required this.subject,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      if (priority != null) 'priority': priority,
      'subject': subject,
      'description': description,
    };
  }

  Map<String, String> toFormData() {
    final data = <String, String>{
      'category': category,
      'subject': subject,
      'description': description,
    };
    
    if (priority != null) {
      data['priority'] = priority!;
    }
    
    return data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateSupportTicketRequest &&
        other.category == category &&
        other.priority == priority &&
        other.subject == subject &&
        other.description == description;
  }

  @override
  int get hashCode {
    return category.hashCode ^
        priority.hashCode ^
        subject.hashCode ^
        description.hashCode;
  }

  @override
  String toString() {
    return 'CreateSupportTicketRequest(category: $category, priority: $priority, subject: $subject)';
  }
}

// Request model for adding a message to a support ticket
class AddSupportTicketMessageRequest {
  final String message;

  const AddSupportTicketMessageRequest({
    required this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'message': message,
    };
  }

  // For form-urlencoded requests
  Map<String, String> toFormData() {
    return {
      'message': message,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddSupportTicketMessageRequest &&
        other.message == message;
  }

  @override
  int get hashCode {
    return message.hashCode;
  }

  @override
  String toString() {
    return 'AddSupportTicketMessageRequest(message: $message)';
  }
}

class SupportTicketMessage {
  final String id;
  final String ticketId;
  final String senderId;
  final String message;
  final bool isInternal;
  final List<dynamic> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SupportTicketUser sender;

  const SupportTicketMessage({
    required this.id,
    required this.ticketId,
    required this.senderId,
    required this.message,
    required this.isInternal,
    required this.attachments,
    required this.createdAt,
    required this.updatedAt,
    required this.sender,
  });

  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessage(
      id: json['id'] ?? '',
      ticketId: json['ticket_id'] ?? '',
      senderId: json['sender_id'] ?? '',
      message: json['message'] ?? '',
      isInternal: json['is_internal'] ?? false,
      attachments: json['attachments'] ?? [],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      sender: SupportTicketUser.fromJson(json['sender'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'sender_id': senderId,
      'message': message,
      'is_internal': isInternal,
      'attachments': attachments,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'sender': sender.toJson(),
    };
  }

  SupportTicketMessage copyWith({
    String? id,
    String? ticketId,
    String? senderId,
    String? message,
    bool? isInternal,
    List<dynamic>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
    SupportTicketUser? sender,
  }) {
    return SupportTicketMessage(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      senderId: senderId ?? this.senderId,
      message: message ?? this.message,
      isInternal: isInternal ?? this.isInternal,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sender: sender ?? this.sender,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicketMessage &&
        other.id == id &&
        other.ticketId == ticketId &&
        other.senderId == senderId &&
        other.message == message &&
        other.isInternal == isInternal &&
        other.attachments == attachments &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.sender == sender;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        ticketId.hashCode ^
        senderId.hashCode ^
        message.hashCode ^
        isInternal.hashCode ^
        attachments.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        sender.hashCode;
  }

  @override
  String toString() {
    return 'SupportTicketMessage(id: $id, ticketId: $ticketId, message: $message, isInternal: $isInternal)';
  }
}

class PaginatedSupportTickets {
  final List<SupportTicket> tickets;
  final PaginationInfo pagination;

  const PaginatedSupportTickets({
    required this.tickets,
    required this.pagination,
  });

  factory PaginatedSupportTickets.fromJson(Map<String, dynamic> json) {
    return PaginatedSupportTickets(
      tickets: (json['data'] as List<dynamic>?)
          ?.map((item) => SupportTicket.fromJson(item))
          .toList() ?? [],
      pagination: PaginationInfo.fromJson(json['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': tickets.map((ticket) => ticket.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  PaginatedSupportTickets copyWith({
    List<SupportTicket>? tickets,
    PaginationInfo? pagination,
  }) {
    return PaginatedSupportTickets(
      tickets: tickets ?? this.tickets,
      pagination: pagination ?? this.pagination,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaginatedSupportTickets &&
        other.tickets == tickets &&
        other.pagination == pagination;
  }

  @override
  int get hashCode {
    return tickets.hashCode ^ pagination.hashCode;
  }

  @override
  String toString() {
    return 'PaginatedSupportTickets(tickets: ${tickets.length}, pagination: $pagination)';
  }
}

class PaginationInfo {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const PaginationInfo({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }

  bool get hasMorePages => page < totalPages;

  PaginationInfo copyWith({
    int? page,
    int? limit,
    int? total,
    int? totalPages,
  }) {
    return PaginationInfo(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaginationInfo &&
        other.page == page &&
        other.limit == limit &&
        other.total == total &&
        other.totalPages == totalPages;
  }

  @override
  int get hashCode {
    return page.hashCode ^
        limit.hashCode ^
        total.hashCode ^
        totalPages.hashCode;
  }

  @override
  String toString() {
    return 'PaginationInfo(page: $page, limit: $limit, total: $total, totalPages: $totalPages)';
  }
}
