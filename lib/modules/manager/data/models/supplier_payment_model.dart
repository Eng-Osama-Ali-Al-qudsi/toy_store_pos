class SupplierPaymentModel {
  final int? id;
  final String uuid;
  final int supplierId;
  final int? purchaseId;
  final double amount;
  final String paymentMethod;
  final int? walletId;
  final String? notes;
  final String? businessDate;
  final int createdBy;
  final DateTime? createdAt;
  final String syncStatus;

  SupplierPaymentModel({
    this.id,
    required this.uuid,
    required this.supplierId,
    this.purchaseId,
    required this.amount,
    this.paymentMethod = 'cash',
    this.walletId,
    this.notes,
    this.businessDate,
    required this.createdBy,
    this.createdAt,
    this.syncStatus = 'pending',
  });

  factory SupplierPaymentModel.fromMap(Map<String, dynamic> map) {
    return SupplierPaymentModel(
      id: map['id'] as int?,
      uuid: map['uuid'] as String? ?? '',
      supplierId: map['supplier_id'] as int? ?? 0,
      purchaseId: map['purchase_id'] as int?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      paymentMethod: map['payment_method'] as String? ?? 'cash',
      walletId: map['wallet_id'] as int?,
      notes: map['notes'] as String?,
      businessDate: map['business_date'] as String?,
      createdBy: map['created_by'] as int? ?? 0,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
      syncStatus: map['sync_status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uuid': uuid,
      'supplier_id': supplierId,
      'purchase_id': purchaseId,
      'amount': amount,
      'payment_method': paymentMethod,
      'wallet_id': walletId,
      'notes': notes,
      'business_date': businessDate,
      'created_by': createdBy,
      'created_at': createdAt?.toIso8601String(),
      'sync_status': syncStatus,
    };
  }

  Map<String, dynamic> toDatabaseMap() {
    final map = toMap();
    map.remove('id');
    return map;
  }
}