import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/expense.dart';

class StorageService {
  static const _keyExpense = "expense";
  static const _keyBudget = "budget";
  static const _keyPayDay = "payDay";
  static const _keyCycleStart = "cycleStart";

  Future<Map<String, dynamic>> loadAll() async {
    final sp = await SharedPreferences.getInstance();
    return {
      "budget": sp.getDouble(_keyBudget) ?? 1500.0,
      "payDay": sp.getInt(_keyPayDay) ?? 1,
      "cycleStart": sp.getString(_keyCycleStart),
      "expenses": _decodeExpenses(sp.getStringList(_keyExpense)),
    };
  }

  List<Expense> _decodeExpenses(List<String>? list) {
    if (list == null) return [];
    return list.map((e) => Expense.fromJson(jsonDecode(e))).toList();
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final sp = await SharedPreferences.getInstance();
    final list = expenses.map((e) => jsonEncode(e.toJson())).toList();
    await sp.setStringList(_keyExpense, list);
  }

  Future<void> saveBudget(double budget, int payDay) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setDouble(_keyBudget, budget);
    await sp.setInt(_keyPayDay, payDay);
    await sp.setString(_keyCycleStart, DateTime.now().toIso8601String());
  }

  Future<void> saveCycleStart(DateTime date) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_keyCycleStart, date.toIso8601String());
  }
}
