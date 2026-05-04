import 'package:sqflite/sqflite.dart';

import '../../core/db/app_database.dart';
import '../../core/utils/app_constants.dart';
import '../models/employee_model.dart';
import '../models/transaction_model.dart';

class LocalDataSource {
  Future<EmployeeModel?> login(String username, String password) async {
    final db = await AppDatabase.instance();
    final result = await db.query(
      'employees',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return EmployeeModel.fromMap(result.first);
  }

  Future<List<Map<String, Object?>>> getBranches({String? query}) async {
    final db = await AppDatabase.instance();
    return db.query(
      'branches',
      where: (query != null && query.isNotEmpty) ? '(name LIKE ? OR city LIKE ?)' : null,
      whereArgs: (query != null && query.isNotEmpty) ? ['%$query%', '%$query%'] : null,
      orderBy: 'name ASC',
    );
  }

  Future<bool> saveBranch({int? id, required String name, required String city, required String address}) async {
    final db = await AppDatabase.instance();
    try {
      if (id == null) {
        await db.insert('branches', {'name': name, 'city': city, 'address': address, 'new_currency_stock': 0.0});
      } else {
        await db.update('branches', {'name': name, 'city': city, 'address': address}, where: 'id = ?', whereArgs: [id]);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, Object?>>> getEmployees(int branchId, {String? query}) async {
    final db = await AppDatabase.instance();
    return db.query(
      'employees',
      where: query == null || query.isEmpty ? 'branch_id = ?' : 'branch_id = ? AND name LIKE ?',
      whereArgs: query == null || query.isEmpty ? [branchId] : [branchId, '%$query%'],
      orderBy: 'name ASC',
    );
  }

  Future<bool> saveEmployee({
    int? id,
    required int branchId,
    required String name,
    required String phone,
    required String role,
    required String username,
    required String password,
  }) async {
    final db = await AppDatabase.instance();
    try {
      if (id == null) {
        await db.insert('employees', {
          'branch_id': branchId,
          'name': name,
          'phone': phone,
          'role': role,
          'username': username,
          'password': password,
        });
      } else {
        await db.update(
          'employees',
          {'name': name, 'phone': phone, 'role': role, 'username': username, 'password': password},
          where: 'id = ?',
          whereArgs: [id],
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteEmployee(int id) async {
    final db = await AppDatabase.instance();
    final tx = await db.query('transactions', where: 'employee_id = ?', whereArgs: [id], limit: 1);
    if (tx.isNotEmpty) return false;
    return (await db.delete('employees', where: 'id = ?', whereArgs: [id])) > 0;
  }

  Future<List<Map<String, Object?>>> getCustomers({String? query}) async {
    final db = await AppDatabase.instance();
    return db.query(
      'customers',
      where: (query != null && query.isNotEmpty) ? '(full_name LIKE ? OR national_id LIKE ?)' : null,
      whereArgs: (query != null && query.isNotEmpty) ? ['%$query%', '%$query%'] : null,
      orderBy: 'full_name ASC',
    );
  }

  Future<bool> saveCustomer({
    int? id,
    required String fullName,
    required String nationalId,
    required String phone,
    required String address,
  }) async {
    final db = await AppDatabase.instance();
    try {
      if (id == null) {
        await db.insert('customers', {
          'full_name': fullName,
          'national_id': nationalId,
          'phone': phone,
          'address': address,
        });
      } else {
        await db.update(
          'customers',
          {'full_name': fullName, 'national_id': nationalId, 'phone': phone, 'address': address},
          where: 'id = ?',
          whereArgs: [id],
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteCustomer(int id) async {
    final db = await AppDatabase.instance();
    final tx = await db.query('transactions', where: 'customer_id = ?', whereArgs: [id], limit: 1);
    if (tx.isNotEmpty) return false;
    return (await db.delete('customers', where: 'id = ?', whereArgs: [id])) > 0;
  }

  Future<List<Map<String, Object?>>> getCustomerTransactions(int customerId) async {
    final db = await AppDatabase.instance();
    return db.query('transactions', where: 'customer_id = ?', whereArgs: [customerId], orderBy: 'created_at DESC');
  }

  Future<List<TransactionModel>> getTransactions({String? query}) async {
    final db = await AppDatabase.instance();
    final filter = (query != null && query.trim().isNotEmpty) ? "WHERE c.full_name LIKE ?" : '';
    final args = (query != null && query.trim().isNotEmpty) ? ['%$query%'] : <Object?>[];

    final rows = await db.rawQuery('''
      SELECT t.id, t.customer_id, c.full_name as customer_name, t.old_amount, t.new_amount, t.commission, t.created_at
      FROM transactions t
      INNER JOIN customers c ON c.id = t.customer_id
      $filter
      ORDER BY t.created_at DESC
    ''', args);

    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<bool> addTransaction({
    required String customerName,
    required double oldAmount,
    required int employeeId,
    required int branchId,
  }) async {
    if (oldAmount <= 0 || oldAmount >= AppConstants.maxOldAmount) return false;

    final db = await AppDatabase.instance();
    return db.transaction((txn) async {
      final customerId = await _findOrCreateCustomer(txn, customerName);
      final newAmount = oldAmount / AppConstants.exchangeDivisor;
      final commission = oldAmount * AppConstants.commissionRate;

      final branchStock = await txn.query(
        'branches',
        columns: ['new_currency_stock'],
        where: 'id = ?',
        whereArgs: [branchId],
        limit: 1,
      );

      if (branchStock.isEmpty) return false;
      final currentStock = (branchStock.first['new_currency_stock'] as num).toDouble();
      if (currentStock < newAmount) return false;

      final txId = await txn.insert('transactions', {
        'customer_id': customerId,
        'employee_id': employeeId,
        'branch_id': branchId,
        'old_amount': oldAmount,
        'new_amount': newAmount,
        'commission': commission,
        'created_at': DateTime.now().toIso8601String(),
      });

      await txn.rawUpdate('UPDATE branches SET new_currency_stock = new_currency_stock - ? WHERE id = ?', [newAmount, branchId]);
      await txn.insert('old_currency_packages', {
        'transaction_id': txId,
        'branch_id': branchId,
        'status': 'مستلمة',
        'created_at': DateTime.now().toIso8601String(),
      });
      await txn.insert('stock_movements', {
        'branch_id': branchId,
        'amount': -newAmount,
        'movement_type': 'exchange_out',
        'created_at': DateTime.now().toIso8601String(),
      });

      return true;
    });
  }

  Future<bool> updateTransaction(int id, double oldAmount) async {
    if (oldAmount <= 0 || oldAmount >= AppConstants.maxOldAmount) return false;
    final db = await AppDatabase.instance();
    return db.transaction((txn) async {
      final rows = await txn.query('transactions', where: 'id = ?', whereArgs: [id], limit: 1);
      if (rows.isEmpty) return false;

      final row = rows.first;
      final branchId = row['branch_id'] as int;
      final oldNewAmount = (row['new_amount'] as num).toDouble();
      final newNewAmount = oldAmount / AppConstants.exchangeDivisor;
      final commission = oldAmount * AppConstants.commissionRate;
      final delta = newNewAmount - oldNewAmount;

      final branch = await txn.query('branches', where: 'id = ?', whereArgs: [branchId], limit: 1);
      final stock = (branch.first['new_currency_stock'] as num).toDouble();
      if (stock < delta) return false;

      await txn.update(
        'transactions',
        {'old_amount': oldAmount, 'new_amount': newNewAmount, 'commission': commission},
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.rawUpdate('UPDATE branches SET new_currency_stock = new_currency_stock - ? WHERE id = ?', [delta, branchId]);
      return true;
    });
  }

  Future<bool> deleteTransaction(int id) async {
    final db = await AppDatabase.instance();
    return db.transaction((txn) async {
      final txRows = await txn.query('transactions', where: 'id = ?', whereArgs: [id], limit: 1);
      if (txRows.isEmpty) return false;

      final tx = txRows.first;
      final branchId = tx['branch_id'] as int;
      final newAmount = (tx['new_amount'] as num).toDouble();

      await txn.rawUpdate('UPDATE branches SET new_currency_stock = new_currency_stock + ? WHERE id = ?', [newAmount, branchId]);
      await txn.delete('old_currency_packages', where: 'transaction_id = ?', whereArgs: [id]);
      await txn.insert('stock_movements', {
        'branch_id': branchId,
        'amount': newAmount,
        'movement_type': 'exchange_revert',
        'created_at': DateTime.now().toIso8601String(),
      });
      final deleted = await txn.delete('transactions', where: 'id = ?', whereArgs: [id]);
      return deleted > 0;
    });
  }

  Future<List<Map<String, Object?>>> getPackages({String? status}) async {
    final db = await AppDatabase.instance();
    final where = status == null || status.isEmpty ? null : 'status = ?';
    final args = status == null || status.isEmpty ? null : [status];
    return db.query('old_currency_packages', where: where, whereArgs: args, orderBy: 'created_at DESC');
  }

  Future<bool> updatePackageStatus(int id, String status) async {
    final db = await AppDatabase.instance();
    return (await db.update('old_currency_packages', {'status': status}, where: 'id = ?', whereArgs: [id])) > 0;
  }

  Future<double> getBranchStock(int branchId) async {
    final db = await AppDatabase.instance();
    final row = await db.query('branches', columns: ['new_currency_stock'], where: 'id = ?', whereArgs: [branchId], limit: 1);
    return row.isEmpty ? 0 : (row.first['new_currency_stock'] as num).toDouble();
  }

  Future<bool> addStockShipment(int branchId, double amount) async {
    if (amount <= 0) return false;
    final db = await AppDatabase.instance();
    return db.transaction((txn) async {
      await txn.rawUpdate('UPDATE branches SET new_currency_stock = new_currency_stock + ? WHERE id = ?', [amount, branchId]);
      await txn.insert('stock_movements', {
        'branch_id': branchId,
        'amount': amount,
        'movement_type': 'shipment_in',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    });
  }

  Future<List<Map<String, Object?>>> highValueCustomersReport() async {
    final db = await AppDatabase.instance();
    return db.rawQuery('''
      SELECT c.full_name, date(t.created_at) day, SUM(t.old_amount) total_old
      FROM transactions t
      JOIN customers c ON c.id = t.customer_id
      GROUP BY c.id, date(t.created_at)
      HAVING SUM(t.old_amount) > 10000000
      ORDER BY total_old DESC
    ''');
  }

  Future<List<Map<String, Object?>>> monthlyBranchTotals(String monthPrefix) async {
    final db = await AppDatabase.instance();
    return db.rawQuery('''
      SELECT b.name branch_name, SUM(t.old_amount) total_old
      FROM transactions t
      JOIN branches b ON b.id = t.branch_id
      WHERE strftime('%Y-%m', t.created_at) = ?
      GROUP BY b.id
      ORDER BY total_old DESC
    ''', [monthPrefix]);
  }

  Future<List<Map<String, Object?>>> dailyBranchSummary() async {
    final db = await AppDatabase.instance();
    return db.rawQuery('''
      SELECT b.name branch_name, date(t.created_at) day,
             COUNT(*) tx_count,
             SUM(t.old_amount) total_old,
             SUM(t.new_amount) total_new
      FROM transactions t
      JOIN branches b ON b.id = t.branch_id
      GROUP BY b.id, date(t.created_at)
      ORDER BY day DESC
    ''');
  }

  Future<List<Map<String, Object?>>> cityBranchGrandTotals() async {
    final db = await AppDatabase.instance();
    return db.rawQuery('''
      SELECT b.city as level1, b.name as level2, SUM(t.old_amount) total_old
      FROM transactions t
      JOIN branches b ON b.id = t.branch_id
      GROUP BY b.city, b.name
      UNION ALL
      SELECT b.city as level1, 'ALL_BRANCHES' as level2, SUM(t.old_amount) total_old
      FROM transactions t JOIN branches b ON b.id = t.branch_id
      GROUP BY b.city
      UNION ALL
      SELECT 'ALL_CITIES' as level1, 'TOTAL' as level2, SUM(old_amount) total_old
      FROM transactions
    ''');
  }

  Future<int> _findOrCreateCustomer(Transaction txn, String customerName) async {
    final existing = await txn.query('customers', columns: ['id'], where: 'full_name = ?', whereArgs: [customerName], limit: 1);
    if (existing.isNotEmpty) return existing.first['id'] as int;

    return txn.insert('customers', {
      'full_name': customerName,
      'national_id': DateTime.now().microsecondsSinceEpoch.toString(),
      'phone': '0000000000',
      'address': 'غير محدد',
    });
  }
}
