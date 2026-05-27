import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/expense.dart';
import '../models/category_budget.dart';
import '../models/recurring_expense.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'yuehua.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
    return _db!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        desc TEXT NOT NULL DEFAULT '',
        create_time TEXT NOT NULL,
        is_income INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE category_budgets (
        category TEXT PRIMARY KEY,
        budget REAL NOT NULL,
        is_income INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE recurring_expenses (
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        desc TEXT NOT NULL DEFAULT '',
        day_of_month INTEGER NOT NULL,
        is_income INTEGER NOT NULL DEFAULT 0,
        enabled INTEGER NOT NULL DEFAULT 1,
        last_generated TEXT
      )
    ''');
  }

  // ─── Expenses ───

  static Future<List<Expense>> getExpenses() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'create_time ASC');
    return rows.map((r) => Expense.fromJson({
          'id': r['id'],
          'amount': r['amount'],
          'type': r['type'],
          'desc': r['desc'],
          'time': r['create_time'],
          'isIncome': r['is_income'],
        })).toList();
  }

  static Future<void> insertExpense(Expense e) async {
    final db = await database;
    await db.insert('expenses', {
      'id': e.id,
      'amount': e.amount,
      'type': e.type,
      'desc': e.desc,
      'create_time': e.createTime.toIso8601String(),
      'is_income': e.isIncome ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateExpense(Expense e) async {
    final db = await database;
    await db.update('expenses', {
      'amount': e.amount,
      'type': e.type,
      'desc': e.desc,
      'is_income': e.isIncome ? 1 : 0,
    }, where: 'id = ?', whereArgs: [e.id]);
  }

  static Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> replaceAllExpenses(List<Expense> expenses) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('expenses');
      for (final e in expenses) {
        await txn.insert('expenses', {
          'id': e.id,
          'amount': e.amount,
          'type': e.type,
          'desc': e.desc,
          'create_time': e.createTime.toIso8601String(),
          'is_income': e.isIncome ? 1 : 0,
        });
      }
    });
  }

  // ─── Category Budgets ───

  static Future<List<CategoryBudget>> getCategoryBudgets() async {
    final db = await database;
    final rows = await db.query('category_budgets');
    return rows.map(CategoryBudget.fromMap).toList();
  }

  static Future<void> setCategoryBudget(CategoryBudget cb) async {
    final db = await database;
    await db.insert('category_budgets', cb.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> deleteCategoryBudget(String category) async {
    final db = await database;
    await db.delete('category_budgets',
        where: 'category = ?', whereArgs: [category]);
  }

  // ─── Recurring Expenses ───

  static Future<List<RecurringExpense>> getRecurringExpenses() async {
    final db = await database;
    final rows = await db.query('recurring_expenses');
    return rows.map(RecurringExpense.fromMap).toList();
  }

  static Future<void> insertRecurring(RecurringExpense re) async {
    final db = await database;
    await db.insert('recurring_expenses', re.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateRecurring(RecurringExpense re) async {
    final db = await database;
    await db.update('recurring_expenses', {
      'amount': re.amount,
      'type': re.type,
      'desc': re.desc,
      'day_of_month': re.dayOfMonth,
      'is_income': re.isIncome ? 1 : 0,
      'enabled': re.enabled ? 1 : 0,
      'last_generated': re.lastGenerated?.toIso8601String(),
    }, where: 'id = ?', whereArgs: [re.id]);
  }

  static Future<void> deleteRecurring(String id) async {
    final db = await database;
    await db.delete('recurring_expenses',
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> updateRecurringLastGenerated(
      String id, DateTime dt) async {
    final db = await database;
    await db.update('recurring_expenses', {
      'last_generated': dt.toIso8601String(),
    }, where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Expense>> generateRecurringIfNeeded() async {
    final recurring = await getRecurringExpenses();
    final generated = <Expense>[];
    final now = DateTime.now();

    for (final re in recurring) {
      if (!re.needsGeneration) continue;

      final genDate = DateTime(now.year, now.month, re.dayOfMonth.clamp(1, 28));
      if (genDate.isAfter(now)) continue;

      final expense = Expense(
        amount: re.amount,
        type: re.type,
        desc: '[自动] ${re.desc}',
        createTime: genDate,
        isIncome: re.isIncome,
      );
      await insertExpense(expense);
      await updateRecurringLastGenerated(re.id, now);
      generated.add(expense);
    }
    return generated;
  }
}
