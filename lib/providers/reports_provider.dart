import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';

class ReportsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool _loading = false;
  bool get loading => _loading;

  // Monthly data
  List<Map<String, dynamic>> _monthlyData = [];
  List<Map<String, dynamic>> get monthlyData => _monthlyData;

  // Yearly data
  List<Map<String, dynamic>> _yearlyData = [];
  List<Map<String, dynamic>> get yearlyData => _yearlyData;

  // Current period summary
  Map<String, dynamic> _currentPeriod = {};
  Map<String, dynamic> get currentPeriod => _currentPeriod;

  // Top categories
  List<Map<String, dynamic>> _topIncomeCategories = [];
  List<Map<String, dynamic>> get topIncomeCategories => _topIncomeCategories;
  List<Map<String, dynamic>> _topExpenseCategories = [];
  List<Map<String, dynamic>> get topExpenseCategories => _topExpenseCategories;

  // Selected year
  int _selectedYear = DateTime.now().year;
  int get selectedYear => _selectedYear;

  void setYear(int year) {
    _selectedYear = year;
    loadReports();
  }

  Future<void> loadReports() async {
    _loading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _db.getMonthlySummary(year: _selectedYear),
        _db.getYearlySummary(),
        _db.getPeriodSummary(
          '$_selectedYear-01-01',
          '$_selectedYear-12-31',
        ),
        _db.getTopCategories('income'),
        _db.getTopCategories('expense'),
      ]);

      _monthlyData = results[0] as List<Map<String, dynamic>>;
      _yearlyData = results[1] as List<Map<String, dynamic>>;
      _currentPeriod = results[2] as Map<String, dynamic>;
      _topIncomeCategories = results[3] as List<Map<String, dynamic>>;
      _topExpenseCategories = results[4] as List<Map<String, dynamic>>;
    } catch (_) {}

    _loading = false;
    notifyListeners();
  }
}
