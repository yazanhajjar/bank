import '../repositories/transaction_repository.dart';

class AddTransactionUseCase {
  final TransactionRepository repository;

  const AddTransactionUseCase(this.repository);

  Future<bool> call({
    required String customerName,
    required double oldAmount,
    required int employeeId,
    required int branchId,
  }) {
    return repository.addTransaction(
      customerName: customerName,
      oldAmount: oldAmount,
      employeeId: employeeId,
      branchId: branchId,
    );
  }
}
