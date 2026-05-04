import '../repositories/transaction_repository.dart';

class DeleteTransactionUseCase {
  final TransactionRepository repository;

  const DeleteTransactionUseCase(this.repository);

  Future<bool> call(int id) => repository.deleteTransaction(id);
}
