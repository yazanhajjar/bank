import '../../domain/entities/employee.dart';

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.branchId,
    required super.name,
    required super.role,
  });

  factory EmployeeModel.fromMap(Map<String, Object?> map) {
    return EmployeeModel(
      id: map['id'] as int,
      branchId: map['branch_id'] as int,
      name: map['name'] as String,
      role: map['role'] as String,
    );
  }
}
