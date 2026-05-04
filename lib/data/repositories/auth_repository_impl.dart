import '../../domain/entities/employee.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDataSource localDataSource;

  const AuthRepositoryImpl(this.localDataSource);

  @override
  Future<Employee?> login(String username, String password) {
    return localDataSource.login(username, password);
  }
}
