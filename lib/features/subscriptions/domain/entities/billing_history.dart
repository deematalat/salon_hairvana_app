class BillingHistory {
  final String id;
  final String subscriptionId;
  final String date;
  final String amount;
  final String status;
  final String description;
  final String invoiceNumber;
  final String taxAmount;
  final String subtotal;
  final String total;
  final String createdAt;
  final String updatedAt;

  const BillingHistory({
    required this.id,
    required this.subscriptionId,
    required this.date,
    required this.amount,
    required this.status,
    required this.description,
    required this.invoiceNumber,
    required this.taxAmount,
    required this.subtotal,
    required this.total,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BillingHistory.fromJson(Map<String, dynamic> json) {
    return BillingHistory(
      id: json['id'] ?? '',
      subscriptionId: json['subscription_id'] ?? '',
      date: json['date'] ?? '',
      amount: json['amount'] ?? '0.00',
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      invoiceNumber: json['invoice_number'] ?? '',
      taxAmount: json['tax_amount'] ?? '0.00',
      subtotal: json['subtotal'] ?? '0.00',
      total: json['total'] ?? '0.00',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subscription_id': subscriptionId,
      'date': date,
      'amount': amount,
      'status': status,
      'description': description,
      'invoice_number': invoiceNumber,
      'tax_amount': taxAmount,
      'subtotal': subtotal,
      'total': total,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Helper methods for UI display
  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
  double get taxAmountAsDouble => double.tryParse(taxAmount) ?? 0.0;
  double get subtotalAsDouble => double.tryParse(subtotal) ?? 0.0;
  double get totalAsDouble => double.tryParse(total) ?? 0.0;

  DateTime? get dateAsDateTime {
    try {
      return DateTime.parse(date);
    } catch (e) {
      return null;
    }
  }

  DateTime? get createdAtAsDateTime {
    try {
      return DateTime.parse(createdAt);
    } catch (e) {
      return null;
    }
  }

  DateTime? get updatedAtAsDateTime {
    try {
      return DateTime.parse(updatedAt);
    } catch (e) {
      return null;
    }
  }

  // Format date for display
  String get formattedDate {
    final dateTime = dateAsDateTime;
    if (dateTime == null) return date;
    
    return '${dateTime.day.toString().padLeft(2, '0')}/'
           '${dateTime.month.toString().padLeft(2, '0')}/'
           '${dateTime.year}';
  }

  // Format date with month name
  String get formattedDateWithMonth {
    final dateTime = dateAsDateTime;
    if (dateTime == null) return date;
    
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  // Format amount with currency symbol
  String get formattedAmount => '\$${amountAsDouble.toStringAsFixed(2)}';
  String get formattedTaxAmount => '\$${taxAmountAsDouble.toStringAsFixed(2)}';
  String get formattedSubtotal => '\$${subtotalAsDouble.toStringAsFixed(2)}';
  String get formattedTotal => '\$${totalAsDouble.toStringAsFixed(2)}';

  // Status checking
  bool get isPaid => status.toLowerCase() == 'paid';
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isFailed => status.toLowerCase() == 'failed';
  bool get isRefunded => status.toLowerCase() == 'refunded';

  // Status display
  BillingStatus get billingStatus {
    switch (status.toLowerCase()) {
      case 'paid':
        return BillingStatus.paid;
      case 'pending':
        return BillingStatus.pending;
      case 'failed':
        return BillingStatus.failed;
      case 'refunded':
        return BillingStatus.refunded;
      default:
        return BillingStatus.unknown;
    }
  }

  // Get status color
  String get statusDisplayText {
    switch (billingStatus) {
      case BillingStatus.paid:
        return 'Paid';
      case BillingStatus.pending:
        return 'Pending';
      case BillingStatus.failed:
        return 'Failed';
      case BillingStatus.refunded:
        return 'Refunded';
      case BillingStatus.unknown:
        return status.toUpperCase();
    }
  }

  // Time ago display
  String get timeAgo {
    final now = DateTime.now();
    final createdDate = createdAtAsDateTime;
    if (createdDate == null) return '';
    
    final difference = now.difference(createdDate);
    
    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  // Check if invoice has tax
  bool get hasTax => taxAmountAsDouble > 0;

  // Get breakdown for display
  List<BillingLineItem> get lineItems {
    final items = <BillingLineItem>[
      BillingLineItem(
        label: 'Subtotal',
        amount: formattedSubtotal,
        type: BillingLineItemType.subtotal,
      ),
    ];

    if (hasTax) {
      items.add(BillingLineItem(
        label: 'Tax',
        amount: formattedTaxAmount,
        type: BillingLineItemType.tax,
      ));
    }

    items.add(BillingLineItem(
      label: 'Total',
      amount: formattedTotal,
      type: BillingLineItemType.total,
    ));

    return items;
  }
}

enum BillingStatus {
  paid,
  pending,
  failed,
  refunded,
  unknown,
}

enum BillingLineItemType {
  subtotal,
  tax,
  discount,
  total,
}

class BillingLineItem {
  final String label;
  final String amount;
  final BillingLineItemType type;

  const BillingLineItem({
    required this.label,
    required this.amount,
    required this.type,
  });

  bool get isTotal => type == BillingLineItemType.total;
  bool get isTax => type == BillingLineItemType.tax;
  bool get isDiscount => type == BillingLineItemType.discount;
}

extension BillingStatusExtension on BillingStatus {
  String get displayName {
    switch (this) {
      case BillingStatus.paid:
        return 'Paid';
      case BillingStatus.pending:
        return 'Pending';
      case BillingStatus.failed:
        return 'Failed';
      case BillingStatus.refunded:
        return 'Refunded';
      case BillingStatus.unknown:
        return 'Unknown';
    }
  }

  String get description {
    switch (this) {
      case BillingStatus.paid:
        return 'Payment completed successfully';
      case BillingStatus.pending:
        return 'Payment is being processed';
      case BillingStatus.failed:
        return 'Payment was unsuccessful';
      case BillingStatus.refunded:
        return 'Payment was refunded';
      case BillingStatus.unknown:
        return 'Payment status unknown';
    }
  }
}
