import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/expense.dart';
import 'models/category_budget.dart';
import 'models/recurring_expense.dart';
import 'services/storage_service.dart';
import 'services/database_service.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'pages/add_page.dart';
import 'pages/statistics_page.dart';
import 'pages/settings_page.dart';
import 'pages/lock_screen.dart';

const _paperBg = Color(0xFFFDF5E6);
const _paperCard = Color(0xFFFFF8F0);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _gold = Color(0xFFC9A96E);
const _goldLight = Color(0xFFE8D5A3);
const _border = Color(0xFFD4C5A9);

const _darkBg = Color(0xFF1A1410);
const _darkCard = Color(0xFF2C2418);
const _darkText = Color(0xFFE8D5C0);
const _darkBorder = Color(0xFF3E3528);

ThemeData _buildTheme({required bool dark}) {
  final bg = dark ? _darkBg : _paperBg;
  final card = dark ? _darkCard : _paperCard;
  final text = dark ? _darkText : _inkBlack;
  final textSub = dark ? _darkText.withValues(alpha: 0.7) : _inkDark.withValues(alpha: 0.7);
  final border = dark ? _darkBorder : _border;
  final shadow = dark ? Colors.black26 : _inkBlack.withValues(alpha: 0.1);

  final base = GoogleFonts.notoSerifScTextTheme();
  return ThemeData(
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: bg,
    textTheme: base,
    appBarTheme: AppBarTheme(
      backgroundColor: _inkDark,
      foregroundColor: _paperBg,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.zcoolXiaoWei(
        fontSize: 22,
        color: _paperBg,
        letterSpacing: 4,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: _goldLight,
      unselectedLabelColor: _paperBg.withValues(alpha: 0.6),
      labelStyle: GoogleFonts.notoSerifSc(fontSize: 15, letterSpacing: 2),
      unselectedLabelStyle: GoogleFonts.notoSerifSc(fontSize: 15, letterSpacing: 2),
      indicatorColor: _gold,
      indicatorSize: TabBarIndicatorSize.tab,
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 2,
      shadowColor: shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: border, width: 0.5),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: GoogleFonts.notoSerifSc(color: textSub),
      hintStyle: GoogleFonts.notoSerifSc(color: textSub.withValues(alpha: 0.6)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: _vermilion, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: border, width: 1),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _vermilion,
        foregroundColor: _paperBg,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: GoogleFonts.notoSerifSc(fontSize: 16, letterSpacing: 2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: text,
        textStyle: GoogleFonts.notoSerifSc(fontSize: 14, letterSpacing: 1),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _inkDark,
      contentTextStyle: GoogleFonts.notoSerifSc(color: _paperBg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? _darkCard : _paperBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
      titleTextStyle: GoogleFonts.notoSerifSc(
        fontSize: 18,
        color: text,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
      contentTextStyle: GoogleFonts.notoSerifSc(
        fontSize: 15,
        color: textSub,
        height: 1.6,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: border,
      thickness: 0.5,
      space: 1,
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: _vermilion,
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: bg,
      primary: _vermilion,
      secondary: _gold,
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database & migrate from SharedPreferences
  await DatabaseService.database;
  final storage = StorageService();
  await storage.migrateIfNeeded();

  // Generate recurring expenses
  final generated = await DatabaseService.generateRecurringIfNeeded();
  if (generated.isNotEmpty) {
    debugPrint('Generated ${generated.length} recurring expenses');
  }

  await NotificationService.init();
  await NotificationService.scheduleDailyReport();
  runApp(const YuehuaApp());
}

class YuehuaApp extends StatefulWidget {
  const YuehuaApp({super.key});

  @override
  State<YuehuaApp> createState() => _YuehuaAppState();
}

class _YuehuaAppState extends State<YuehuaApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '月华账本',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(dark: false),
      darkTheme: _buildTheme(dark: true),
      themeMode: _themeMode,
      home: LockScreen(
        child: MainPage(onToggleTheme: toggleTheme, isDark: _themeMode == ThemeMode.dark),
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const MainPage({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();

  List<Expense> expenseList = [];
  double monthBudget = 1500;
  int salaryPayDay = 1;
  double usedMoney = 0;
  DateTime? cycleStart;
  List<String> expenseTypes = StorageService.defaultExpenseTypes;
  List<String> incomeTypes = StorageService.defaultIncomeTypes;
  Map<String, double> expenseBudgets = {};
  Map<String, double> incomeBudgets = {};
  List<RecurringExpense> recurringList = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _storage.loadAll();
    final expenses = await DatabaseService.getExpenses();
    final budgets = await DatabaseService.getCategoryBudgets();
    final recurrings = await DatabaseService.getRecurringExpenses();

    final eBudgets = <String, double>{};
    final iBudgets = <String, double>{};
    for (final b in budgets) {
      if (b.isIncome) {
        iBudgets[b.category] = b.budget;
      } else {
        eBudgets[b.category] = b.budget;
      }
    }

    setState(() {
      monthBudget = data["budget"];
      salaryPayDay = data["payDay"];
      cycleStart = data["cycleStart"] != null ? DateTime.parse(data["cycleStart"]) : null;
      expenseList = expenses;
      expenseTypes = data["expenseTypes"];
      incomeTypes = data["incomeTypes"];
      expenseBudgets = eBudgets;
      incomeBudgets = iBudgets;
      recurringList = recurrings;
      _calcUsedSum();
    });
  }

  double get monthIncome {
    final now = DateTime.now();
    return expenseList
        .where((e) =>
            e.isIncome &&
            e.createTime.year == now.year &&
            e.createTime.month == now.month)
        .fold(0.0, (s, e) => s + e.amount);
  }

  void _calcUsedSum() {
    final now = DateTime.now();
    usedMoney = expenseList
        .where((e) =>
            !e.isIncome &&
            e.createTime.year == now.year &&
            e.createTime.month == now.month)
        .fold(0.0, (s, e) => s + e.amount);
  }

  void _addExpense(double money, String type, String desc, bool isIncome) {
    final e = Expense(
      amount: money,
      type: type,
      desc: desc,
      createTime: DateTime.now(),
      isIncome: isIncome,
    );
    DatabaseService.insertExpense(e);
    setState(() {
      expenseList.add(e);
      _calcUsedSum();
    });
  }

  void _deleteExpense(Expense expense) {
    DatabaseService.deleteExpense(expense.id);
    setState(() {
      expenseList.removeWhere((e) => e.id == expense.id);
      _calcUsedSum();
    });
  }

  Future<void> _editExpense(Expense updated) async {
    await DatabaseService.updateExpense(updated);
    setState(() {
      final index = expenseList.indexWhere((e) => e.id == updated.id);
      if (index != -1) {
        expenseList[index] = updated;
      }
      _calcUsedSum();
    });
  }

  Future<void> _saveBudget(double budget, int payDay) async {
    await _storage.saveBudget(budget, payDay);
    setState(() {
      monthBudget = budget;
      salaryPayDay = payDay;
      cycleStart = DateTime.now();
    });
  }

  Future<void> _saveCycleStart(DateTime date) async {
    await _storage.saveCycleStart(date);
    setState(() {
      cycleStart = date;
    });
  }

  Future<void> _saveExpenseTypes(List<String> types) async {
    await _storage.saveExpenseTypes(types);
    setState(() {
      expenseTypes = types;
    });
  }

  Future<void> _saveIncomeTypes(List<String> types) async {
    await _storage.saveIncomeTypes(types);
    setState(() {
      incomeTypes = types;
    });
  }

  Future<void> _setCategoryBudget(CategoryBudget cb) async {
    await DatabaseService.setCategoryBudget(cb);
    setState(() {
      if (cb.isIncome) {
        incomeBudgets[cb.category] = cb.budget;
      } else {
        expenseBudgets[cb.category] = cb.budget;
      }
    });
  }

  Future<void> _deleteCategoryBudget(String category, bool isIncome) async {
    await DatabaseService.deleteCategoryBudget(category);
    setState(() {
      if (isIncome) {
        incomeBudgets.remove(category);
      } else {
        expenseBudgets.remove(category);
      }
    });
  }

  Future<void> _addRecurring(RecurringExpense re) async {
    await DatabaseService.insertRecurring(re);
    setState(() {
      recurringList.add(re);
    });
  }

  Future<void> _updateRecurring(RecurringExpense re) async {
    await DatabaseService.updateRecurring(re);
    setState(() {
      final i = recurringList.indexWhere((r) => r.id == re.id);
      if (i != -1) recurringList[i] = re;
    });
  }

  Future<void> _deleteRecurring(String id) async {
    await DatabaseService.deleteRecurring(id);
    setState(() {
      recurringList.removeWhere((r) => r.id == id);
    });
  }

  Future<String> _wholeAnalyze() async {
    final now = DateTime.now();
    final monthExpenses = expenseList
        .where((e) =>
            !e.isIncome &&
            e.createTime.year == now.year &&
            e.createTime.month == now.month)
        .toList();
    final Map<String, double> typeCost = {};
    for (final e in monthExpenses) {
      typeCost[e.type] = (typeCost[e.type] ?? 0) + e.amount;
    }
    final prompt =
        "月度生活费${monthBudget}元，已消费${usedMoney}元，本月收入${monthIncome}元。各类花销：${typeCost}。帮我分析哪类开销偏高，给出省钱规划建议";
    return _api.analyze(prompt);
  }

  Future<String> _dayAnalyze(DateTime day) async {
    final dayRecord = expenseList
        .where((e) => DateUtils.isSameDay(e.createTime, day))
        .toList();
    if (dayRecord.isEmpty) return "当日无消费记录";
    double daySum = 0;
    double dayIncome = 0;
    final buf = StringBuffer();
    for (final item in dayRecord) {
      if (item.isIncome) {
        dayIncome += item.amount;
        buf.write("收入${item.desc}${item.amount}元 ");
      } else {
        daySum += item.amount;
        buf.write("${item.desc}${item.amount}元 ");
      }
    }
    return _api.analyze(
        "今日收支：${buf}，支出合计${daySum}元，收入合计${dayIncome}元，简短点评并给出消费建议");
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wb_twilight, color: _goldLight, size: 26),
              const SizedBox(width: 10),
              Text("月华账本"),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _gold, width: 0.5)),
              ),
              child: const TabBar(
                tabs: [
                  Tab(text: "记 账"),
                  Tab(text: "统 计"),
                  Tab(text: "设 置"),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(children: [
          AddPage(
            expenseList: expenseList,
            monthBudget: monthBudget,
            usedMoney: usedMoney,
            monthIncome: monthIncome,
            expenseType: expenseTypes,
            incomeType: incomeTypes,
            expenseBudgets: expenseBudgets,
            onAddExpense: _addExpense,
            onAnalyze: _wholeAnalyze,
          ),
          StatisticsPage(
            expenseList: expenseList,
            onDayAnalyze: _dayAnalyze,
            onDeleteExpense: _deleteExpense,
            onEditExpense: _editExpense,
          ),
          SettingsPage(
            monthBudget: monthBudget,
            salaryPayDay: salaryPayDay,
            usedMoney: usedMoney,
            cycleStart: cycleStart,
            expenseList: expenseList,
            expenseTypes: expenseTypes,
            incomeTypes: incomeTypes,
            expenseBudgets: expenseBudgets,
            incomeBudgets: incomeBudgets,
            recurringList: recurringList,
            isDark: widget.isDark,
            onSave: _saveBudget,
            onSaveCycleStart: _saveCycleStart,
            onSaveExpenseTypes: _saveExpenseTypes,
            onSaveIncomeTypes: _saveIncomeTypes,
            onSetCategoryBudget: _setCategoryBudget,
            onDeleteCategoryBudget: _deleteCategoryBudget,
            onEditExpense: _editExpense,
            onAddRecurring: _addRecurring,
            onUpdateRecurring: _updateRecurring,
            onDeleteRecurring: _deleteRecurring,
            onToggleTheme: widget.onToggleTheme,
          ),
        ]),
      ),
    );
  }
}
