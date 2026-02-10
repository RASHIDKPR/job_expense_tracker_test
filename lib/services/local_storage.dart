import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';

class LocalStorageService {
  static const _expenseKey = 'expenses';
  static const _dailyIncomeKey = 'daily_income';
  static const _absentDaysKey = 'absent_days';

  // ---------- EXPENSE ----------
  Future<void> saveExpenses(List<ExpenseModel> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final data = expenses.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_expenseKey, data);
  }

  Future<List<ExpenseModel>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_expenseKey) ?? [];
    return data.map((e) => ExpenseModel.fromJson(jsonDecode(e))).toList();
  }

  // ---------- DAILY INCOME ----------
  Future<void> saveDailyIncome(double income) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_dailyIncomeKey, income);
  }

  Future<double> loadDailyIncome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_dailyIncomeKey) ?? 550;
  }

  // ---------- ABSENT DAYS ----------
  Future<void> saveAbsentDays(Set<String> days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_absentDaysKey, days.toList());
  }

  Future<Set<String>> loadAbsentDays() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_absentDaysKey) ?? [];
    return list.toSet();
  }

  // ---------- CLEAR ----------
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
