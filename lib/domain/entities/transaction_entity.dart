class TransactionEntity {
  final int id;
  final int customerId;
  final String customerName;
  final double oldAmount;
  final double newAmount;
  final double commission;
  final String createdAt;

  const TransactionEntity({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.oldAmount,
    required this.newAmount,
    required this.commission,
    required this.createdAt,
  });
}
