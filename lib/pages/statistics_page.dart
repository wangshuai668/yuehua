import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:fl_chart/fl_chart.dart' hide PieChart;
import '../models/expense.dart';

const _paperCard = Color(0xFFFFF8F0);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _jade = Color(0xFF5B7B6F);
const _border = Color(0xFFD4C5A9);
const _incomeGreen = Color(0xFF2E7D32);

class StatisticsPage extends StatefulWidget {
  final List<Expense> expenseList;
  final Future<String> Function(DateTime) onDayAnalyze;
  final void Function(Expense) onDeleteExpense;
  final Future<void> Function(Expense) onEditExpense;

  const StatisticsPage({
    super.key,
    required this.expenseList,
    required this.onDayAnalyze,
    required this.onDeleteExpense,
    required this.onEditExpense,
  });

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late DateTime _currentMonth;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = "";
  String? _typeFilter;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Expense> get _monthExpenses => widget.expenseList.where((e) {
        return e.createTime.year == _currentMonth.year &&
            e.createTime.month == _currentMonth.month;
      }).toList();

  List<Expense> get _filteredExpenses {
    var list = _monthExpenses;
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((e) =>
              e.desc.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    if (_typeFilter != null) {
      list = list.where((e) => e.type == _typeFilter).toList();
    }
    list.sort((a, b) => b.createTime.compareTo(a.createTime));
    return list;
  }

  double get _monthIncome => _monthExpenses
      .where((e) => e.isIncome)
      .fold(0.0, (s, e) => s + e.amount);

  double get _monthExpense => _monthExpenses
      .where((e) => !e.isIncome)
      .fold(0.0, (s, e) => s + e.amount);

  Set<String> get _typesInMonth {
    final s = <String>{};
    for (final e in _monthExpenses) {
      if (!e.isIncome) s.add(e.type);
    }
    return s;
  }

  Map<String, double> _buildPieData() {
    final data = <String, double>{};
    for (final e in _filteredExpenses.where((e) => !e.isIncome)) {
      data[e.type] = (data[e.type] ?? 0) + e.amount;
    }
    return data;
  }

  // Build daily spending data for the trend chart
  List<FlSpot> _buildDailySpots() {
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final dailyTotals = List.filled(daysInMonth + 1, 0.0);

    for (final e in _monthExpenses.where((e) => !e.isIncome)) {
      dailyTotals[e.createTime.day] += e.amount;
    }

    final spots = <FlSpot>[];
    for (int d = 1; d <= daysInMonth; d++) {
      if (dailyTotals[d] > 0) {
        spots.add(FlSpot(d.toDouble(), dailyTotals[d]));
      }
    }
    return spots;
  }

  void _prevMonth() =>
      setState(() => _currentMonth =
          DateTime(_currentMonth.year, _currentMonth.month - 1, 1));

  void _nextMonth() => setState(() {
        final next = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
        if (!next.isAfter(DateTime.now())) _currentMonth = next;
      });

  Future<void> _showDayAnalysis(BuildContext context, DateTime day) async {
    final advice = await widget.onDayAnalyze(day);
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories, color: _vermilion, size: 22),
            SizedBox(width: 8),
            Text("AI 消费建议"),
          ],
        ),
        content: Text(advice, style: GoogleFonts.notoSerifSc(height: 1.8)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("关闭"))
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Expense expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("删除记录"),
        content: Text(
          "确定删除「${expense.desc.isEmpty ? "未备注" : expense.desc}」${expense.amount}元 的${expense.isIncome ? "收入" : "消费"}记录？",
          style: GoogleFonts.notoSerifSc(height: 1.6),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("取消")),
          TextButton(
            onPressed: () {
              widget.onDeleteExpense(expense);
              Navigator.of(ctx).pop();
            },
            style: TextButton.styleFrom(foregroundColor: _vermilion),
            child: const Text("删除"),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(Expense expense) {
    final amountCtrl =
        TextEditingController(text: expense.amount.toStringAsFixed(0));
    final descCtrl = TextEditingController(text: expense.desc);
    bool isIncome = expense.isIncome;
    String type = expense.type;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text("编辑记录"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text("支出")),
                    ButtonSegment(value: true, label: Text("收入")),
                  ],
                  selected: {isIncome},
                  onSelectionChanged: (v) =>
                      setDialogState(() => isIncome = v.first),
                  style: ButtonStyle(
                    backgroundColor:
                        WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return isIncome ? _incomeGreen : _vermilion;
                      }
                      return _paperCard;
                    }),
                    foregroundColor:
                        WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return Colors.white;
                      }
                      return _inkDark;
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "金额"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: "备注"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _confirmDelete(context, expense);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              child: const Text("删除"),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("取消"),
            ),
            TextButton(
              onPressed: () async {
                final amt = double.tryParse(amountCtrl.text) ?? 0;
                if (amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("请输入有效金额")));
                  return;
                }
                await widget.onEditExpense(expense.copyWith(
                  amount: amt,
                  desc: descCtrl.text,
                  isIncome: isIncome,
                  type: type,
                ));
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(foregroundColor: _vermilion),
              child: const Text("保存"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pieData = _buildPieData();
    final filtered = _filteredExpenses;
    final dailySpots = _buildDailySpots();
    final maxY = dailySpots.isEmpty
        ? 100.0
        : dailySpots.map((s) => s.y).reduce(math.max) * 1.3;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: _border, width: 0.5)),
          ),
          child: Row(
            children: [
              IconButton(
                  onPressed: _prevMonth,
                  icon: const Icon(Icons.chevron_left),
                  color: _inkDark),
              Expanded(
                child: Text(
                  DateFormat("yyyy年M月").format(_currentMonth),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.zcoolXiaoWei(
                      fontSize: 20, color: _inkBlack, letterSpacing: 3),
                ),
              ),
              IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  color: _inkDark),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Income / Expense / Balance summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text("收入",
                                style: GoogleFonts.notoSerifSc(
                                    fontSize: 12,
                                    color: _inkDark.withValues(alpha: 0.6),
                                    letterSpacing: 2)),
                            const SizedBox(height: 4),
                            Text(_monthIncome.toStringAsFixed(0),
                                style: GoogleFonts.zcoolXiaoWei(
                                    fontSize: 24, color: _incomeGreen)),
                          ],
                        ),
                      ),
                      Container(
                          width: 1,
                          height: 40,
                          color: _border.withValues(alpha: 0.5)),
                      Expanded(
                        child: Column(
                          children: [
                            Text("支出",
                                style: GoogleFonts.notoSerifSc(
                                    fontSize: 12,
                                    color: _inkDark.withValues(alpha: 0.6),
                                    letterSpacing: 2)),
                            const SizedBox(height: 4),
                            Text(_monthExpense.toStringAsFixed(0),
                                style: GoogleFonts.zcoolXiaoWei(
                                    fontSize: 24, color: _vermilion)),
                          ],
                        ),
                      ),
                      Container(
                          width: 1,
                          height: 40,
                          color: _border.withValues(alpha: 0.5)),
                      Expanded(
                        child: Column(
                          children: [
                            Text("结余",
                                style: GoogleFonts.notoSerifSc(
                                    fontSize: 12,
                                    color: _inkDark.withValues(alpha: 0.6),
                                    letterSpacing: 2)),
                            const SizedBox(height: 4),
                            Text(
                                (_monthIncome - _monthExpense)
                                    .toStringAsFixed(0),
                                style: GoogleFonts.zcoolXiaoWei(
                                    fontSize: 24,
                                    color: _monthIncome - _monthExpense >= 0
                                        ? _jade
                                        : _vermilion)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Trend chart
              if (dailySpots.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
                    child: Column(
                      children: [
                        Text("每日消费趋势",
                            style: GoogleFonts.notoSerifSc(
                                fontSize: 14,
                                color: _inkDark,
                                letterSpacing: 3)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 160,
                          child: LineChart(
                            LineChartData(
                              minX: 1,
                              maxX: DateTime(_currentMonth.year,
                                      _currentMonth.month + 1, 0)
                                  .day
                                  .toDouble(),
                              minY: 0,
                              maxY: maxY,
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                horizontalInterval: maxY / 4,
                                getDrawingHorizontalLine: (_) => FlLine(
                                  color: _border.withValues(alpha: 0.3),
                                  strokeWidth: 0.5,
                                ),
                              ),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 24,
                                    interval: 7,
                                    getTitlesWidget: (v, _) => Text(
                                      v.toInt().toString(),
                                      style: TextStyle(
                                          fontSize: 10,
                                          color:
                                              _inkDark.withValues(alpha: 0.5)),
                                    ),
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 36,
                                    getTitlesWidget: (v, _) => Text(
                                      v.toInt().toString(),
                                      style: TextStyle(
                                          fontSize: 10,
                                          color:
                                              _inkDark.withValues(alpha: 0.5)),
                                    ),
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(
                                  show: false),
                              lineBarsData: [
                                // Daily spending bars
                                LineChartBarData(
                                  spots: dailySpots,
                                  isCurved: true,
                                  color: _vermilion,
                                  barWidth: 2,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (spot, _, __, ___) =>
                                        FlDotCirclePainter(
                                      radius: 3,
                                      color: _vermilion,
                                      strokeWidth: 0,
                                    ),
                                  ),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: _vermilion.withValues(alpha: 0.08),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Search
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: "搜索备注...",
                  prefixIcon: const Icon(Icons.search, color: _inkDark),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = "");
                          })
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              // Type filter chips
              if (_typesInMonth.isNotEmpty)
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text("全部",
                              style:
                                  GoogleFonts.notoSerifSc(fontSize: 12)),
                          selected: _typeFilter == null,
                          onSelected: (_) =>
                              setState(() => _typeFilter = null),
                          backgroundColor: _paperCard,
                          selectedColor: _inkDark.withValues(alpha: 0.15),
                          checkmarkColor: _inkDark,
                        ),
                      ),
                      ..._typesInMonth.map((t) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(t,
                                  style: GoogleFonts.notoSerifSc(
                                      fontSize: 12)),
                              selected: _typeFilter == t,
                              onSelected: (_) =>
                                  setState(() => _typeFilter = t),
                              backgroundColor: _paperCard,
                              selectedColor:
                                  _inkDark.withValues(alpha: 0.15),
                              checkmarkColor: _inkDark,
                            ),
                          )),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Pie chart
              if (pieData.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text("支出分类占比",
                            style: GoogleFonts.notoSerifSc(
                                fontSize: 14,
                                color: _inkDark,
                                letterSpacing: 3)),
                        const SizedBox(height: 16),
                        PieChart(
                          dataMap: pieData,
                          chartRadius: 100,
                          initialAngleInDegree: 0,
                          chartValuesOptions: const ChartValuesOptions(
                            showChartValueBackground: false,
                            showChartValuesInPercentage: true,
                          ),
                          legendOptions: const LegendOptions(
                            legendPosition: LegendPosition.bottom,
                            showLegendsInRow: true,
                            legendShape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Detail list
              Text("— 明细 —",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.notoSerifSc(
                      fontSize: 13,
                      color: _inkDark.withValues(alpha: 0.5),
                      letterSpacing: 6)),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text("暂无记录",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 14,
                            color: _inkDark.withValues(alpha: 0.4))),
                  ),
                )
              else
                ...filtered.map((item) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () =>
                            _showDayAnalysis(context, item.createTime),
                        onLongPress: () => _showEditDialog(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: (item.isIncome
                                          ? _incomeGreen
                                          : _vermilion)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  item.isIncome
                                      ? Icons.trending_up
                                      : Icons.trending_down,
                                  color: item.isIncome
                                      ? _incomeGreen
                                      : _vermilion,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.desc.isEmpty
                                          ? (item.isIncome ? "收入" : "支出")
                                          : item.desc,
                                      style: GoogleFonts.notoSerifSc(
                                          fontSize: 15, color: _inkBlack),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "${item.type} · ${DateFormat("M月d日 HH:mm").format(item.createTime)}",
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: _inkDark.withValues(
                                              alpha: 0.4)),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                "${item.isIncome ? "+" : "-"}${item.amount.toStringAsFixed(1)}",
                                style: GoogleFonts.zcoolXiaoWei(
                                    fontSize: 17,
                                    color: item.isIncome
                                        ? _incomeGreen
                                        : _vermilion),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}
