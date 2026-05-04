import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<List<TransactionEntity>> getTransactions({String? query});
  Future<bool> addTransaction({
    required String customerName,
    required double oldAmount,
    required int employeeId,
    required int branchId,
  });

  Future<bool> deleteTransaction(int id);
}
