import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local_data_source.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final LocalDataSource localDataSource;

  const TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<bool> addTransaction({
    required String customerName,
    required double oldAmount,
    required int employeeId,
    required int branchId,
  }) {
    return localDataSource.addTransaction(
      customerName: customerName,
      oldAmount: oldAmount,
      employeeId: employeeId,
      branchId: branchId,
    );
  }

  @override
  Future<bool> deleteTransaction(int id) {
    return localDataSource.deleteTransaction(id);
  }

  @override
  Future<List<TransactionEntity>> getTransactions({String? query}) {
    return localDataSource.getTransactions(query: query);
  }
}
