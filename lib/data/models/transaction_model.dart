import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.customerId,
    required super.customerName,
    required super.oldAmount,
    required super.newAmount,
    required super.commission,
    required super.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map['id'] as int,
      customerId: map['customer_id'] as int,
      customerName: map['customer_name'] as String,
      oldAmount: (map['old_amount'] as num).toDouble(),
      newAmount: (map['new_amount'] as num).toDouble(),
      commission: (map['commission'] as num).toDouble(),
      createdAt: map['created_at'] as String,
    );
  }
}
