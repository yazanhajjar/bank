import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const _dbName = 'BANK_DB.db';
  static const _dbVersion = 2;

  static Database? _database;

  static Future<Database> instance() async {
    if (_database != null) return _database!;

    final path = join(await getDatabasesPath(), _dbName);
    _database = await openDatabase(path, version: _dbVersion, onCreate: _onCreate, onUpgrade: _onUpgrade);
    return _database!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE branches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        city TEXT NOT NULL,
        address TEXT NOT NULL,
        new_currency_stock REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        branch_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        phone TEXT NOT NULL UNIQUE,
        role TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        FOREIGN KEY(branch_id) REFERENCES branches(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        national_id TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        address TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        employee_id INTEGER NOT NULL,
        branch_id INTEGER NOT NULL,
        old_amount REAL NOT NULL,
        new_amount REAL NOT NULL,
        commission REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(customer_id) REFERENCES customers(id),
        FOREIGN KEY(employee_id) REFERENCES employees(id),
        FOREIGN KEY(branch_id) REFERENCES branches(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE old_currency_packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        branch_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(transaction_id) REFERENCES transactions(id),
        FOREIGN KEY(branch_id) REFERENCES branches(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        branch_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        movement_type TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(branch_id) REFERENCES branches(id)
      )
    ''');

    await _seedData(db);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS old_currency_packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        branch_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
      ''');

      await db.execute('''
      CREATE TABLE IF NOT EXISTS stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        branch_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        movement_type TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
      ''');
    }
  }

  static Future<void> _seedData(Database db) async {
    await db.insert('branches', {
      'name': 'فرع دمشق الرئيسي',
      'city': 'دمشق',
      'address': 'ساحة الأمويين',
      'new_currency_stock': 1000000.0,
    });
    await db.insert('branches', {'name': 'فرع حلب', 'city': 'حلب', 'address': 'السبع بحرات', 'new_currency_stock': 800000.0});
    await db.insert('branches', {'name': 'فرع حمص', 'city': 'حمص', 'address': 'الساعة', 'new_currency_stock': 600000.0});
    await db.insert('branches', {'name': 'فرع اللاذقية', 'city': 'اللاذقية', 'address': 'الكورنيش', 'new_currency_stock': 500000.0});
    await db.insert('branches', {'name': 'فرع طرطوس', 'city': 'طرطوس', 'address': 'الميناء', 'new_currency_stock': 400000.0});

    await db.insert('employees', {
      'branch_id': 1,
      'name': 'أحمد خالد',
      'phone': '0999000001',
      'role': 'صراف',
      'username': 'cashier',
      'password': '123456',
    });
    await db.insert('employees', {
      'branch_id': 1,
      'name': 'نور علي',
      'phone': '0999000002',
      'role': 'مراقب',
      'username': 'auditor',
      'password': '123456',
    });
    await db.insert('employees', {
      'branch_id': 2,
      'name': 'ليث محمد',
      'phone': '0999000003',
      'role': 'صراف',
      'username': 'cashier2',
      'password': '123456',
    });
    await db.insert('employees', {
      'branch_id': 3,
      'name': 'سلمى عمر',
      'phone': '0999000004',
      'role': 'مراقب',
      'username': 'auditor3',
      'password': '123456',
    });
    await db.insert('employees', {
      'branch_id': 4,
      'name': 'مجد حسان',
      'phone': '0999000005',
      'role': 'صراف',
      'username': 'cashier4',
      'password': '123456',
    });

    for (var i = 1; i <= 5; i++) {
      await db.insert('customers', {
        'full_name': 'عميل $i',
        'national_id': '10000$i',
        'phone': '09991111$i',
        'address': 'دمشق',
      });
    }
  }
}
