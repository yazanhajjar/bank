import '../entities/employee.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  const LoginUseCase(this.repository);

  Future<Employee?> call(String username, String password) {
    return repository.login(username, password);
  }
}
