import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/expense.dart';
import 'services/storage_service.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'pages/add_page.dart';
import 'pages/statistics_page.dart';
import 'pages/settings_page.dart';

const _paperBg = Color(0xFFFDF5E6);
const _paperCard = Color(0xFFFFF8F0);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _gold = Color(0xFFC9A96E);
const _goldLight = Color(0xFFE8D5A3);
const _border = Color(0xFFD4C5A9);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await NotificationService.scheduleDailyReport();
  runApp(const YuehuaApp());
}

class YuehuaApp extends StatelessWidget {
  const YuehuaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.notoSerifScTextTheme(
      Theme.of(context).textTheme,
    );
    return MaterialApp(
      title: '月华账本',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: _paperBg,
        textTheme: textTheme,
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
          color: _paperCard,
          elevation: 2,
          shadowColor: _inkBlack.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: _border, width: 0.5),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: GoogleFonts.notoSerifSc(color: _inkDark.withValues(alpha: 0.7)),
          hintStyle: GoogleFonts.notoSerifSc(color: _inkDark.withValues(alpha: 0.4)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _vermilion, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: _border, width: 1),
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
            foregroundColor: _inkDark,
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
          backgroundColor: _paperBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _border),
          ),
          titleTextStyle: GoogleFonts.notoSerifSc(
            fontSize: 18,
            color: _inkBlack,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          contentTextStyle: GoogleFonts.notoSerifSc(
            fontSize: 15,
            color: _inkDark,
            height: 1.6,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: _border,
          thickness: 0.5,
          space: 1,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: _vermilion,
          surface: _paperBg,
          primary: _vermilion,
          secondary: _gold,
        ),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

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
  String _selectedType = "餐饮";

  final List<String> expenseType = ["餐饮", "购物", "交通", "娱乐", "医疗", "住房", "其他"];
  final Map<String, Color> typeColor = {
    "餐饮": const Color(0xFFC41E3A),
    "购物": const Color(0xFFC9A96E),
    "交通": const Color(0xFF5B7B6F),
    "娱乐": const Color(0xFFD4A017),
    "医疗": const Color(0xFF8B0000),
    "住房": const Color(0xFF6B3A2A),
    "其他": const Color(0xFF8B8378),
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _storage.loadAll();
    setState(() {
      monthBudget = data["budget"];
      salaryPayDay = data["payDay"];
      cycleStart = data["cycleStart"] != null ? DateTime.parse(data["cycleStart"]) : null;
      expenseList = data["expenses"];
      _calcUsedSum();
    });
  }

  void _calcUsedSum() {
    usedMoney = expenseList.fold(0, (sum, e) => sum + e.amount);
  }

  void _addExpense(double money, String type, String desc) {
    setState(() {
      expenseList.add(Expense(
        amount: money,
        type: type,
        desc: desc,
        createTime: DateTime.now(),
      ));
      _calcUsedSum();
    });
    _storage.saveExpenses(expenseList);
  }

  void _deleteExpense(Expense expense) {
    setState(() {
      expenseList.removeWhere((e) =>
          e.createTime == expense.createTime &&
          e.desc == expense.desc &&
          e.amount == expense.amount);
      _calcUsedSum();
    });
    _storage.saveExpenses(expenseList);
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

  Future<String> _wholeAnalyze() async {
    final Map<String, double> typeCost = {};
    for (final e in expenseList) {
      typeCost[e.type] = (typeCost[e.type] ?? 0) + e.amount;
    }
    final prompt =
        "月度生活费$monthBudget元，已消费$usedMoney元。各类花销：$typeCost。帮我分析哪类开销偏高，给出省钱规划建议";
    return _api.analyze(prompt);
  }

  Future<String> _dayAnalyze(DateTime day) async {
    final dayRecord =
        expenseList.where((e) => DateUtils.isSameDay(e.createTime, day)).toList();
    if (dayRecord.isEmpty) return "当日无消费记录";
    double daySum = 0;
    final buf = StringBuffer();
    for (final item in dayRecord) {
      daySum += item.amount;
      buf.write("${item.desc}${item.amount}元 ");
    }
    return _api.analyze("今日消费：$buf，合计$daySum元，简短点评并给出消费建议");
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
            selectedType: _selectedType,
            expenseType: expenseType,
            onAddExpense: _addExpense,
            onTypeChanged: (val) => setState(() => _selectedType = val),
            onAnalyze: _wholeAnalyze,
          ),
          StatisticsPage(
            expenseList: expenseList,
            monthBudget: monthBudget,
            usedMoney: usedMoney,
            expenseType: expenseType,
            typeColor: typeColor,
            onDayAnalyze: _dayAnalyze,
            onDeleteExpense: _deleteExpense,
          ),
          SettingsPage(
            monthBudget: monthBudget,
            salaryPayDay: salaryPayDay,
            usedMoney: usedMoney,
            cycleStart: cycleStart,
            onSave: _saveBudget,
            onSaveCycleStart: _saveCycleStart,
          ),
        ]),
      ),
    );
  }
}
