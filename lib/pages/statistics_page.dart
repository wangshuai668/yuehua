import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pie_chart/pie_chart.dart';
import '../models/expense.dart';

const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _border = Color(0xFFD4C5A9);

class StatisticsPage extends StatelessWidget {
  final List<Expense> expenseList;
  final double monthBudget;
  final double usedMoney;
  final List<String> expenseType;
  final Map<String, Color> typeColor;
  final Future<String> Function(DateTime) onDayAnalyze;
  final void Function(Expense) onDeleteExpense;

  const StatisticsPage({
    super.key,
    required this.expenseList,
    required this.monthBudget,
    required this.usedMoney,
    required this.expenseType,
    required this.typeColor,
    required this.onDayAnalyze,
    required this.onDeleteExpense,
  });

  Map<String, double> _buildPieData() {
    final data = <String, double>{};
    for (final e in expenseList) {
      data[e.type] = (data[e.type] ?? 0) + e.amount;
    }
    return data;
  }

  Future<void> _showDayAnalysis(BuildContext context, DateTime day) async {
    final advice = await onDayAnalyze(day);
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
            child: const Text("关闭"),
          )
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
          "确定删除「${expense.desc}」${expense.amount}元 的消费记录？",
          style: GoogleFonts.notoSerifSc(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () {
              onDeleteExpense(expense);
              Navigator.of(ctx).pop();
            },
            style: TextButton.styleFrom(foregroundColor: _vermilion),
            child: const Text("删除"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pieData = _buildPieData();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "月度预算",
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 13,
                          color: _inkDark.withValues(alpha: 0.6),
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${monthBudget.toStringAsFixed(0)} 文",
                        style: GoogleFonts.zcoolXiaoWei(
                          fontSize: 24,
                          color: _inkBlack,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 40, color: _border.withValues(alpha: 0.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "已花销",
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 13,
                          color: _inkDark.withValues(alpha: 0.6),
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${usedMoney.toStringAsFixed(1)} 文",
                        style: GoogleFonts.zcoolXiaoWei(
                          fontSize: 24,
                          color: _vermilion,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (pieData.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                "尚无消费记录",
                style: GoogleFonts.notoSerifSc(
                  fontSize: 14,
                  color: _inkDark.withValues(alpha: 0.4),
                  letterSpacing: 2,
                ),
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    "各类开销占比",
                    style: GoogleFonts.notoSerifSc(
                      fontSize: 14,
                      color: _inkDark,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PieChart(
                    dataMap: pieData,
                    chartRadius: 110,
                    colorList: expenseType.map((t) => typeColor[t]!).toList(),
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
        Text(
          "— 消费明细 —",
          textAlign: TextAlign.center,
          style: GoogleFonts.notoSerifSc(
            fontSize: 13,
            color: _inkDark.withValues(alpha: 0.5),
            letterSpacing: 6,
          ),
        ),
        const SizedBox(height: 12),
        if (expenseList.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                "暂无记录",
                style: GoogleFonts.notoSerifSc(
                  fontSize: 14,
                  color: _inkDark.withValues(alpha: 0.4),
                ),
              ),
            ),
          )
        else
          ...expenseList.reversed.map(
            (item) => Dismissible(
              key: ValueKey("${item.createTime}_${item.desc}_${item.amount}"),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: _vermilion.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.delete_outline, color: Colors.white),
              ),
              confirmDismiss: (_) async {
                _confirmDelete(context, item);
                return false;
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: typeColor[item.type]?.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: typeColor[item.type]?.withValues(alpha: 0.4) ??
                                _border,
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          item.type,
                          style: TextStyle(
                            fontSize: 11,
                            color: typeColor[item.type] ?? _inkDark,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.desc.isEmpty ? "未备注" : item.desc,
                          style: GoogleFonts.notoSerifSc(
                            fontSize: 15,
                            color: _inkBlack,
                          ),
                        ),
                      ),
                      Text(
                        "${item.amount.toStringAsFixed(1)}文",
                        style: GoogleFonts.zcoolXiaoWei(
                          fontSize: 17,
                          color: _vermilion,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat("M月d日 HH:mm").format(item.createTime),
                      style: TextStyle(
                        fontSize: 12,
                        color: _inkDark.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  onTap: () => _showDayAnalysis(context, item.createTime),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
