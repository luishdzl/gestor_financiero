import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/income_category.dart';
import '../models/expense_group.dart';
import '../models/expense_category.dart';
import '../models/transaction.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gestor_financiero.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        default_currency TEXT NOT NULL DEFAULT 'USD'
      )
    ''');

    await db.execute('''
      CREATE TABLE income_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE expense_groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expense_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        group_id INTEGER,
        FOREIGN KEY (group_id) REFERENCES expense_groups(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        amount REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'USD',
        date TEXT NOT NULL,
        description TEXT,
        category_id INTEGER NOT NULL,
        user_id INTEGER,
        FOREIGN KEY (category_id) REFERENCES income_categories(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
      )
    ''');
  }

  // === USERS ===
  Future<List<User>> getUsers() async {
    final db = await database;
    final maps = await db.query('users');
    return maps.map((m) => User.fromMap(m)).toList();
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap()..remove('id'));
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('users', user.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // === INCOME CATEGORIES ===
  Future<List<IncomeCategory>> getIncomeCategories() async {
    final db = await database;
    final maps = await db.query('income_categories');
    return maps.map((m) => IncomeCategory.fromMap(m)).toList();
  }

  Future<int> insertIncomeCategory(IncomeCategory cat) async {
    final db = await database;
    return await db.insert('income_categories', cat.toMap()..remove('id'));
  }

  Future<int> updateIncomeCategory(IncomeCategory cat) async {
    final db = await database;
    return await db.update('income_categories', cat.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [cat.id]);
  }

  Future<int> deleteIncomeCategory(int id) async {
    final db = await database;
    return await db.delete('income_categories', where: 'id = ?', whereArgs: [id]);
  }

  // === EXPENSE GROUPS ===
  Future<List<ExpenseGroup>> getExpenseGroups() async {
    final db = await database;
    final maps = await db.query('expense_groups');
    return maps.map((m) => ExpenseGroup.fromMap(m)).toList();
  }

  Future<int> insertExpenseGroup(ExpenseGroup group) async {
    final db = await database;
    return await db.insert('expense_groups', group.toMap()..remove('id'));
  }

  Future<int> updateExpenseGroup(ExpenseGroup group) async {
    final db = await database;
    return await db.update('expense_groups', group.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [group.id]);
  }

  Future<int> deleteExpenseGroup(int id) async {
    final db = await database;
    return await db.delete('expense_groups', where: 'id = ?', whereArgs: [id]);
  }

  // === EXPENSE CATEGORIES ===
  Future<List<ExpenseCategory>> getExpenseCategories() async {
    final db = await database;
    final maps = await db.query('expense_categories');
    return maps.map((m) => ExpenseCategory.fromMap(m)).toList();
  }

  Future<int> insertExpenseCategory(ExpenseCategory cat) async {
    final db = await database;
    return await db.insert('expense_categories', cat.toMap()..remove('id'));
  }

  Future<int> updateExpenseCategory(ExpenseCategory cat) async {
    final db = await database;
    return await db.update('expense_categories', cat.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [cat.id]);
  }

  Future<int> deleteExpenseCategory(int id) async {
    final db = await database;
    return await db.delete('expense_categories', where: 'id = ?', whereArgs: [id]);
  }

  // === TRANSACTIONS ===
  Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    int limit = 10,
    String? type,
    String? startDate,
    String? endDate,
  }) async {
    final db = await database;
    List<String> conditions = [];
    List<dynamic> args = [];

    if (type != null && type.isNotEmpty) {
      conditions.add('t.type = ?');
      args.add(type);
    }
    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('t.date >= ?');
      args.add(startDate);
    }
    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('t.date <= ?');
      args.add(endDate);
    }

    final where = conditions.isNotEmpty ? 'WHERE ${conditions.join(' AND ')}' : '';

    final countResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM transactions t $where', args);
    final total = Sqflite.firstIntValue(countResult) ?? 0;
    final totalPages = (total / limit).ceil();

    final offset = (page - 1) * limit;

    final maps = await db.rawQuery('''
      SELECT t.*, 
        COALESCE(ic.name, ec.name) as category_name
      FROM transactions t
      LEFT JOIN income_categories ic ON t.type = 'income' AND t.category_id = ic.id
      LEFT JOIN expense_categories ec ON t.type = 'expense' AND t.category_id = ec.id
      $where
      ORDER BY t.date DESC, t.id DESC
      LIMIT ? OFFSET ?
    ''', [...args, limit, offset]);

    return {
      'data': maps.map((m) => Transaction.fromMap(m)).toList(),
      'totalPages': totalPages,
    };
  }

  Future<Transaction?> getTransactionById(int id) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT t.*, 
        COALESCE(ic.name, ec.name) as category_name
      FROM transactions t
      LEFT JOIN income_categories ic ON t.type = 'income' AND t.category_id = ic.id
      LEFT JOIN expense_categories ec ON t.type = 'expense' AND t.category_id = ec.id
      WHERE t.id = ?
    ''', [id]);
    if (maps.isEmpty) return null;
    return Transaction.fromMap(maps.first);
  }

  Future<int> insertTransaction(Transaction t) async {
    final db = await database;
    return await db.insert('transactions', t.toMap()..remove('id'));
  }

  Future<int> updateTransaction(Transaction t) async {
    final db = await database;
    return await db.update('transactions', t.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // === STATS ===
  Future<Map<String, double>> getSummary() async {
    final db = await database;
    final income = await db.rawQuery(
        "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = 'income'");
    final expense = await db.rawQuery(
        "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = 'expense'");

    final totalIncome = (income.first['total'] as num).toDouble();
    final totalExpense = (expense.first['total'] as num).toDouble();

    return {
      'total_income': totalIncome,
      'total_expense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }

  Future<List<Map<String, dynamic>>> getCategoryStats() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        COALESCE(ic.name, ec.name) as category,
        SUM(t.amount) as total
      FROM transactions t
      LEFT JOIN income_categories ic ON t.type = 'income' AND t.category_id = ic.id
      LEFT JOIN expense_categories ec ON t.type = 'expense' AND t.category_id = ec.id
      GROUP BY t.category_id, t.type
    ''');
  }

  // === REPORTS ===
  Future<List<Map<String, dynamic>>> getMonthlySummary({int? year}) async {
    final db = await database;
    final yearFilter = year != null ? "AND strftime('%Y', date) = '$year'" : '';
    return await db.rawQuery('''
      SELECT 
        strftime('%m', date) as month,
        SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END) as income,
        SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END) as expense
      FROM transactions
      WHERE 1=1 $yearFilter
      GROUP BY month
      ORDER BY month
    ''');
  }

  Future<List<Map<String, dynamic>>> getYearlySummary() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        strftime('%Y', date) as year,
        SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END) as income,
        SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END) as expense
      FROM transactions
      GROUP BY year
      ORDER BY year
    ''');
  }

  Future<Map<String, dynamic>> getPeriodSummary(String startDate, String endDate) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_transactions,
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) as income,
        COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) as expense,
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END), 0) as balance
      FROM transactions
      WHERE date >= ? AND date <= ?
    ''', [startDate, endDate]);
    if (result.isEmpty) return {};
    return result.first;
  }

  Future<List<Map<String, dynamic>>> getTopCategories(String type, {int limit = 5}) async {
    final db = await database;
    final table = type == 'income' ? 'income_categories' : 'expense_categories';
    return await db.rawQuery('''
      SELECT 
        c.name as category,
        SUM(t.amount) as total,
        COUNT(*) as count
      FROM transactions t
      JOIN $table c ON t.category_id = c.id
      WHERE t.type = ?
      GROUP BY t.category_id
      ORDER BY total DESC
      LIMIT ?
    ''', [type, limit]);
  }

  Future close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
