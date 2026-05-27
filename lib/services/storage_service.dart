import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/expense.dart';
import 'database_service.dart';

class StorageService {
  static const _keyExpense = "expense";
  static const _keyBudget = "budget";
  static const _keyPayDay = "payDay";
  static const _keyCycleStart = "cycleStart";
  static const _keyExpenseTypes = "expenseTypes";
  static const _keyIncomeTypes = "incomeTypes";
  static const _keyMigrated = "migrated_to_db";

  static const List<String> defaultExpenseTypes = [
    "餐饮", "购物", "交通", "娱乐", "医疗", "住房", "其他"
  ];

  static const List<String> defaultIncomeTypes = [
    "工资", "兼职", "红包", "理财", "退还", "其他"
  ];

  Future<Map<String, dynamic>> loadAll() async {
    final sp = await SharedPreferences.getInstance();
    return {
      "budget": sp.getDouble(_keyBudget) ?? 1500.0,
      "payDay": sp.getInt(_keyPayDay) ?? 1,
      "cycleStart": sp.getString(_keyCycleStart),
      "expenses": <Expense>[],
      "expenseTypes": sp.getStringList(_keyExpenseTypes) ?? defaultExpenseTypes,
      "incomeTypes": sp.getStringList(_keyIncomeTypes) ?? defaultIncomeTypes,
    };
  }

  /// Migrate data from SharedPreferences to SQLite (one-time)
  Future<void> migrateIfNeeded() async {
    final sp = await SharedPreferences.getInstance();
    if (sp.getBool(_keyMigrated) == true) return;

    final oldList = sp.getStringList(_keyExpense);
    if (oldList != null && oldList.isNotEmpty) {
      final expenses = oldList
          .map((e) => Expense.fromJson(jsonDecode(e)))
          .toList();
      await DatabaseService.replaceAllExpenses(expenses);
    }

    await sp.setBool(_keyMigrated, true);
    await sp.remove(_keyExpense);
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    await DatabaseService.replaceAllExpenses(expenses);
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

  Future<void> saveExpenseTypes(List<String> types) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(_keyExpenseTypes, types);
  }

  Future<void> saveIncomeTypes(List<String> types) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(_keyIncomeTypes, types);
  }
}
