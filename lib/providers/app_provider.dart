import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../services/backup_service.dart';
import '../models/user.dart';
import '../models/income_category.dart';
import '../models/expense_group.dart';
import '../models/expense_category.dart';
import '../models/transaction.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Users
  List<User> _users = [];
  List<User> get users => _users;

  // Income Categories
  List<IncomeCategory> _incomeCategories = [];
  List<IncomeCategory> get incomeCategories => _incomeCategories;

  // Expense Groups
  List<ExpenseGroup> _expenseGroups = [];
  List<ExpenseGroup> get expenseGroups => _expenseGroups;

  // Expense Categories
  List<ExpenseCategory> _expenseCategories = [];
  List<ExpenseCategory> get expenseCategories => _expenseCategories;

  // Transactions
  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;
  int _totalPages = 1;
  int get totalPages => _totalPages;
  int _currentPage = 1;
  int get currentPage => _currentPage;
  int _limit = 10;
  int get limit => _limit;

  // Filters
  String _filterType = '';
  String get filterType => _filterType;
  String _filterStartDate = '';
  String get filterStartDate => _filterStartDate;
  String _filterEndDate = '';
  String get filterEndDate => _filterEndDate;

  // Stats
  double _totalIncome = 0;
  double _totalExpense = 0;
  double _balance = 0;
  double get totalIncome => _totalIncome;
  double get totalExpense => _totalExpense;
  double get balance => _balance;

  List<Map<String, dynamic>> _categoryStats = [];
  List<Map<String, dynamic>> get categoryStats => _categoryStats;

  bool _loading = false;
  bool get loading => _loading;

  // =========== USERS ===========
  Future<void> loadUsers() async {
    _users = await _db.getUsers();
    notifyListeners();
  }

  Future<void> addUser(User user) async {
    await _db.insertUser(user);
    await loadUsers();
  }

  Future<void> editUser(User user) async {
    await _db.updateUser(user);
    await loadUsers();
  }

  Future<void> removeUser(int id) async {
    await _db.deleteUser(id);
    await loadUsers();
  }

  // =========== INCOME CATEGORIES ===========
  Future<void> loadIncomeCategories() async {
    _incomeCategories = await _db.getIncomeCategories();
    notifyListeners();
  }

  Future<void> addIncomeCategory(IncomeCategory cat) async {
    await _db.insertIncomeCategory(cat);
    await loadIncomeCategories();
  }

  Future<void> editIncomeCategory(IncomeCategory cat) async {
    await _db.updateIncomeCategory(cat);
    await loadIncomeCategories();
  }

  Future<void> removeIncomeCategory(int id) async {
    await _db.deleteIncomeCategory(id);
    await loadIncomeCategories();
  }

  // =========== EXPENSE GROUPS ===========
  Future<void> loadExpenseGroups() async {
    _expenseGroups = await _db.getExpenseGroups();
    notifyListeners();
  }

  Future<void> addExpenseGroup(ExpenseGroup group) async {
    await _db.insertExpenseGroup(group);
    await loadExpenseGroups();
  }

  Future<void> editExpenseGroup(ExpenseGroup group) async {
    await _db.updateExpenseGroup(group);
    await loadExpenseGroups();
  }

  Future<void> removeExpenseGroup(int id) async {
    await _db.deleteExpenseGroup(id);
    await loadExpenseGroups();
  }

  // =========== EXPENSE CATEGORIES ===========
  Future<void> loadExpenseCategories() async {
    _expenseCategories = await _db.getExpenseCategories();
    notifyListeners();
  }

  Future<void> addExpenseCategory(ExpenseCategory cat) async {
    await _db.insertExpenseCategory(cat);
    await loadExpenseCategories();
  }

  Future<void> editExpenseCategory(ExpenseCategory cat) async {
    await _db.updateExpenseCategory(cat);
    await loadExpenseCategories();
  }

  Future<void> removeExpenseCategory(int id) async {
    await _db.deleteExpenseCategory(id);
    await loadExpenseCategories();
  }

  // =========== TRANSACTIONS ===========
  Future<void> loadTransactions({int? page}) async {
    _loading = true;
    notifyListeners();

    if (page != null) _currentPage = page;

    final result = await _db.getTransactions(
      page: _currentPage,
      limit: _limit,
      type: _filterType.isEmpty ? null : _filterType,
      startDate: _filterStartDate.isEmpty ? null : _filterStartDate,
      endDate: _filterEndDate.isEmpty ? null : _filterEndDate,
    );

    _transactions = result['data'] as List<Transaction>;
    _totalPages = result['totalPages'] as int;
    _loading = false;
    notifyListeners();
  }

  void setFilterType(String type) {
    _filterType = type;
    _currentPage = 1;
    loadTransactions();
  }

  void setFilterStartDate(String date) {
    _filterStartDate = date;
    _currentPage = 1;
    loadTransactions();
  }

  void setFilterEndDate(String date) {
    _filterEndDate = date;
    _currentPage = 1;
    loadTransactions();
  }

  void setPage(int page) {
    _currentPage = page;
    loadTransactions();
  }

  void setLimit(int limit) {
    _limit = limit;
    _currentPage = 1;
    loadTransactions();
  }

  Future<void> addTransaction(Transaction t) async {
    await _db.insertTransaction(t);
    await loadTransactions();
    await loadStats();
  }

  Future<void> editTransaction(Transaction t) async {
    await _db.updateTransaction(t);
    await loadTransactions();
    await loadStats();
  }

  Future<void> removeTransaction(int id) async {
    await _db.deleteTransaction(id);
    await loadTransactions();
    await loadStats();
  }

  // =========== STATS ===========
  Future<void> loadStats() async {
    final summary = await _db.getSummary();
    _totalIncome = summary['total_income']!;
    _totalExpense = summary['total_expense']!;
    _balance = summary['balance']!;
    _categoryStats = await _db.getCategoryStats();
    notifyListeners();
  }

  // =========== INIT ===========
  Future<void> init() async {
    await Future.wait([
      BackupService.instance.tryDailyBackup(),
      loadUsers(),
      loadIncomeCategories(),
      loadExpenseGroups(),
      loadExpenseCategories(),
      loadTransactions(),
      loadStats(),
    ]);
  }
}
