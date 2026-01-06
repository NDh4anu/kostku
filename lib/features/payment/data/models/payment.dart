class Payment {
  final int? id;
  final int tenantId;
  final String month;
  final double amount;
  final DateTime? paidDate;
  final String status;
  final String? receiptPhoto;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Payment({
    this.id,
    required this.tenantId,
    required this.month,
    required this.amount,
    this.paidDate,
    required this.status,
    this.receiptPhoto,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'month': month,
      'amount': amount,
      'paid_date': paidDate?.toIso8601String(),
      'status': status,
      'receipt_photo': receiptPhoto,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] as int?,
      tenantId: map['tenant_id'] as int,
      month: map['month'] as String,
      amount: (map['amount'] as num).toDouble(),
      paidDate: map['paid_date'] != null
          ? DateTime.parse(map['paid_date'] as String)
          : null,
      status: map['status'] as String,
      receiptPhoto: map['receipt_photo'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Payment copyWith({
    int? id,
    int? tenantId,
    String? month,
    double? amount,
    DateTime? paidDate,
    String? status,
    String? receiptPhoto,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Payment(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      month: month ?? this.month,
      amount: amount ?? this.amount,
      paidDate: paidDate ?? this.paidDate,
      status: status ?? this.status,
      receiptPhoto: receiptPhoto ?? this.receiptPhoto,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
