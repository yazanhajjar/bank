import '../entities/employee.dart';

abstract class AuthRepository {
  Future<Employee?> login(String username, String password);
}
