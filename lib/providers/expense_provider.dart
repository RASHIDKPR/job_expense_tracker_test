import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import '../services/local_storage.dart';

class ExpenseProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();

  double _dailyIncome = 550;
  DateTime _selectedDate = DateTime.now();

  final List<ExpenseModel> _expenses = [];
  Set<String> _absentDays = {}; // yyyy-MM-dd

  // ================= GETTERS =================

  double get dailyIncome => _dailyIncome;
  DateTime get selectedDate => _selectedDate;
  List<ExpenseModel> get expenses => _expenses;
  Set<String> get absentDays => _absentDays;

  bool get isSelectedDayAbsent => _absentDays.contains(_dateKey(_selectedDate));

  // Expenses ONLY for selected day
  List<ExpenseModel> get selectedDayExpenses {
    return _expenses.where((e) => _sameDay(e.date, _selectedDate)).toList();
  }

  // =========================
  // DAILY CALCULATIONS
  // =========================

  double get selectedDayExpenseTotal {
    return selectedDayExpenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  double get selectedDayIncome {
    return isSelectedDayAbsent ? 0 : _dailyIncome;
  }

  double get selectedDayBalance {
    return selectedDayIncome - selectedDayExpenseTotal;
  }

  bool get isSelectedDayProfit {
    return selectedDayBalance >= 0;
  }

  // ================= CUMULATIVE BALANCE =================

  double get cumulativeBalance {
    if (_expenses.isEmpty && _absentDays.isEmpty) return 0;

    final allDates = <DateTime>{};

    for (final e in _expenses) {
      allDates.add(_dateOnly(e.date));
    }
    for (final d in _absentDays) {
      allDates.add(DateTime.parse(d));
    }

    final firstDay = allDates.reduce((a, b) => a.isBefore(b) ? a : b);
    final lastDay = _dateOnly(_selectedDate);

    double balance = 0;
    DateTime day = firstDay;

    while (!day.isAfter(lastDay)) {
      final key = _dateKey(day);

      if (!_absentDays.contains(key)) {
        balance += _dailyIncome;
      }

      balance -= _expenses
          .where((e) => _sameDay(e.date, day))
          .fold(0.0, (s, e) => s + e.amount);

      day = day.add(const Duration(days: 1));
    }

    return balance;
  }

  // ================= ACTIONS =================

  Future<void> loadData() async {
    _dailyIncome = await _storage.loadDailyIncome();
    _expenses
      ..clear()
      ..addAll(await _storage.loadExpenses());
    _absentDays = await _storage.loadAbsentDays();
    notifyListeners();
  }

  Future<void> setDailyIncome(double income) async {
    _dailyIncome = income;
    await _storage.saveDailyIncome(income);
    notifyListeners();
  }

  void changeSelectedDate(DateTime date) {
    _selectedDate = _dateOnly(date);
    notifyListeners();
  }

  Future<void> toggleAbsentForSelectedDay() async {
    final key = _dateKey(_selectedDate);

    if (_absentDays.contains(key)) {
      _absentDays.remove(key);
    } else {
      _absentDays.add(key);
    }

    await _storage.saveAbsentDays(_absentDays);
    notifyListeners();
  }

  Future<void> addExpense(
    double amount,
    DateTime date,
    String category, {
    String note = '',
  }) async {
    _expenses.add(
      ExpenseModel(amount: amount, date: date, category: category, note: note),
    );
    await _storage.saveExpenses(_expenses);
    notifyListeners();
  }

  // ================= CLEAR ALL (CORRECT) =================

  Future<void> clearAll() async {
    _expenses.clear();
    _absentDays.clear();
    _dailyIncome = 550;
    _selectedDate = DateTime.now();

    await _storage.clearAllData();
    notifyListeners();
  }

  // ================= BACKUP RESTORE =================

  Future<void> restoreFromBackup(Map<String, dynamic> data) async {
    _dailyIncome = (data['dailyIncome'] as num).toDouble();

    _absentDays = (data['absentDays'] as List).map((e) => e.toString()).toSet();

    _expenses
      ..clear()
      ..addAll(
        (data['expenses'] as List)
            .map((e) => ExpenseModel.fromJson(e))
            .toList(),
      );

    await _storage.saveDailyIncome(_dailyIncome);
    await _storage.saveAbsentDays(_absentDays);
    await _storage.saveExpenses(_expenses);

    notifyListeners();
  }

  // ================= HELPERS =================

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    await _storage.saveExpenses(_expenses);
    notifyListeners();
  }

  Future<void> updateExpense(
    String id,
    double amount,
    DateTime date,
    String category, {
    String note = '',
  }) async {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) return;

    _expenses[index] = ExpenseModel(
      id: id,
      amount: amount,
      date: date,
      category: category,
      note: note,
    );

    await _storage.saveExpenses(_expenses);
    notifyListeners();
  }

  // =========================
  // WEEKLY CALCULATIONS
  // =========================

  DateTime get weekStart {
    final d = selectedDate;
    return d.subtract(Duration(days: d.weekday - 1));
  }

  DateTime get weekEnd {
    return weekStart.add(const Duration(days: 6));
  }

  List<ExpenseModel> get weeklyExpenses {
    return expenses.where((e) {
      final dateOnly = DateTime(e.date.year, e.date.month, e.date.day);
      return !dateOnly.isBefore(weekStart) && !dateOnly.isAfter(weekEnd);
    }).toList();
  }

  double get weeklyExpenseTotal {
    return weeklyExpenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  Set<DateTime> get weeklyWorkingDays {
    return weeklyExpenses
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet();
  }

  double get weeklyIncome {
    double income = 0;
    for (final day in weeklyWorkingDays) {
      final key = DateFormat('yyyy-MM-dd').format(day);
      if (!absentDays.contains(key)) {
        income += _dailyIncome;
      }
    }
    return income;
  }

  double get weeklyBalance {
    return weeklyIncome - weeklyExpenseTotal;
  }

  bool get isWeeklyProfit {
    return weeklyBalance >= 0;
  }

  // =========================
  // MONTHLY CALCULATIONS
  // =========================

  List<ExpenseModel> get monthlyExpenses {
    return expenses
        .where(
          (e) =>
              e.date.month == selectedDate.month &&
              e.date.year == selectedDate.year,
        )
        .toList();
  }

  Map<String, double> get categoryTotals {
    final Map<String, double> data = {};
    for (final e in monthlyExpenses) {
      data[e.category] = (data[e.category] ?? 0) + e.amount;
    }
    return data;
  }

  Map<int, double> get dailyTotals {
    final Map<int, double> data = {};
    for (final e in monthlyExpenses) {
      final day = e.date.day;
      data[day] = (data[day] ?? 0) + e.amount;
    }
    return data;
  }

  // =========================
  // SMART ALERTS
  // =========================

  bool get isOverspentToday {
    if (!DateUtils.isSameDay(selectedDate, DateTime.now())) {
      return false;
    }
    return selectedDayExpenseTotal > selectedDayIncome;
  }

  bool get hasNoExpenseToday {
    if (!DateUtils.isSameDay(selectedDate, DateTime.now())) {
      return false;
    }
    return selectedDayExpenses.isEmpty;
  }
}
