class Payment {
  final String id;
  final String tenantId;
  final String propertyId;
  final double amount;
  final String paymentType; // 'Rent', 'Security Deposit', 'Late Fee', 'Maintenance', 'Other'
  final String status; // 'Pending', 'Paid', 'Overdue', 'Cancelled'
  final String? paymentMethod; // 'Cash', 'Check', 'Bank Transfer', 'Credit Card', 'Online'
  final DateTime dueDate;
  final DateTime? paidDate;
  final String? transactionId;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Payment({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.amount,
    required this.paymentType,
    required this.status,
    this.paymentMethod,
    required this.dueDate,
    this.paidDate,
    this.transactionId,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isPaid => status == 'Paid';
  bool get isOverdue => status == 'Overdue' || 
      (status == 'Pending' && DateTime.now().isAfter(dueDate));
  
  int get daysPastDue {
    if (!isOverdue) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      tenantId: json['tenantId'] as String,
      propertyId: json['propertyId'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentType: json['paymentType'] as String,
      status: json['status'] as String,
      paymentMethod: json['paymentMethod'] as String?,
      dueDate: DateTime.parse(json['dueDate'] as String),
      paidDate: json['paidDate'] != null 
          ? DateTime.parse(json['paidDate'] as String) 
          : null,
      transactionId: json['transactionId'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenantId': tenantId,
      'propertyId': propertyId,
      'amount': amount,
      'paymentType': paymentType,
      'status': status,
      'paymentMethod': paymentMethod,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'transactionId': transactionId,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
