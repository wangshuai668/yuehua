import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _paperBg = Color(0xFFFDF5E6);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _jade = Color(0xFF5B7B6F);
const _gold = Color(0xFFC9A96E);
const _border = Color(0xFFD4C5A9);

class SettingsPage extends StatefulWidget {
  final double monthBudget;
  final int salaryPayDay;
  final double usedMoney;
  final DateTime? cycleStart;
  final Future<void> Function(double, int) onSave;
  final Future<void> Function(DateTime) onSaveCycleStart;

  const SettingsPage({
    super.key,
    required this.monthBudget,
    required this.salaryPayDay,
    required this.usedMoney,
    required this.cycleStart,
    required this.onSave,
    required this.onSaveCycleStart,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _dayCtrl;

  @override
  void initState() {
    super.initState();
    _budgetCtrl = TextEditingController(text: widget.monthBudget.toStringAsFixed(0));
    _dayCtrl = TextEditingController(text: widget.salaryPayDay.toString());
  }

  @override
  void dispose() {
    _budgetCtrl.dispose();
    _dayCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final budget = double.tryParse(_budgetCtrl.text);
    final payDay = int.tryParse(_dayCtrl.text);

    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("请输入有效的生活费金额")),
      );
      return;
    }
    if (payDay == null || payDay < 1 || payDay > 31) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("请输入有效的发放日期（1-31）")),
      );
      return;
    }

    await widget.onSave(budget, payDay);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("周期设置生效")),
    );
  }

  Future<void> _pickCycleStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.cycleStart ?? now,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _inkDark,
              onPrimary: _paperBg,
              surface: _paperBg,
              onSurface: _inkBlack,
            ),
            textTheme: GoogleFonts.notoSerifScTextTheme(
              Theme.of(ctx).textTheme,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      await widget.onSaveCycleStart(picked);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("周期起始日已更新")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.monthBudget - widget.usedMoney;

    final int daysElapsed;
    final int daysRemaining;
    final double dailyBudget;

    if (widget.cycleStart != null) {
      final elapsed = DateTime.now().difference(widget.cycleStart!).inDays;
      daysElapsed = elapsed < 0 ? 0 : elapsed;
      final cycleDays = 30;
      final rem = (cycleDays - daysElapsed).clamp(0, cycleDays);
      daysRemaining = rem;
      dailyBudget = rem > 0 ? remaining / rem : 0;
    } else {
      daysElapsed = 0;
      daysRemaining = 0;
      dailyBudget = 0;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.settings_outlined,
                          color: _inkDark, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "月度经费设置",
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 17,
                          color: _inkBlack,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _budgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "每月生活费总数",
                      prefixText: "¥ ",
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _dayCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "每月发放日期",
                      suffixText: "日",
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _save,
                    child: const Text("确认保存"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_month_outlined,
                          color: _jade, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "周期起始日",
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 17,
                          color: _inkBlack,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _pickCycleStart,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: _border),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.cycleStart != null
                                ? "${widget.cycleStart!.year}-${widget.cycleStart!.month.toString().padLeft(2, '0')}-${widget.cycleStart!.day.toString().padLeft(2, '0')}"
                                : "尚未设置",
                            style: GoogleFonts.notoSerifSc(
                              fontSize: 15,
                              color: widget.cycleStart != null
                                  ? _inkBlack
                                  : _inkDark.withValues(alpha: 0.4),
                            ),
                          ),
                          const Icon(Icons.edit_calendar,
                              color: _inkDark, size: 20),
                        ],
                      ),
                    ),
                  ),
                  if (widget.cycleStart != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      "点击可修改起始日期（向前最多60天）",
                      style: GoogleFonts.notoSerifSc(
                        fontSize: 12,
                        color: _inkDark.withValues(alpha: 0.4),
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (widget.cycleStart != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: daysRemaining <= 5 ? _vermilion : _gold,
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_graph,
                              color: _jade, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "预算建议",
                            style: GoogleFonts.notoSerifSc(
                              fontSize: 17,
                              color: _inkBlack,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _infoRow(
                        "已过天数",
                        "$daysElapsed 天",
                        daysElapsed > 25 ? _vermilion : _inkDark,
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        "剩余天数",
                        "$daysRemaining 天",
                        daysRemaining <= 5 ? _vermilion : _jade,
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        "剩余可用",
                        "${remaining.toStringAsFixed(1)} 文",
                        remaining < 0 ? _vermilion : _inkDark,
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: _border),
                      const SizedBox(height: 8),
                      _infoRow(
                        "每日预算建议",
                        "${dailyBudget >= 0 ? dailyBudget.toStringAsFixed(1) : "0.0"} 文/天",
                        dailyBudget <= 10 ? _vermilion : _jade,
                        bold: true,
                      ),
                      if (dailyBudget <= 10) ...[
                        const SizedBox(height: 12),
                        Text(
                          "⚠ 余额紧张，建议节制消费",
                          style: GoogleFonts.notoSerifSc(
                            fontSize: 13,
                            color: _vermilion,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.menu_book_outlined,
                          color: _jade, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "使用说明",
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 16,
                          color: _inkBlack,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ruleItem("设置月度经费和发放日，自动保存"),
                  _ruleItem("设置实际收到生活费的日期作为周期起始"),
                  _ruleItem("周期为30天，系统自动计算每日可用预算"),
                  _ruleItem("每日亥时三刻（23点）推送当日账目"),
                  _ruleItem("点击明细可查看单日AI评点"),
                  _ruleItem("左滑可删除旧账记录"),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "静以修身，俭以养德",
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSerifSc(
              fontSize: 13,
              color: _inkDark.withValues(alpha: 0.35),
              height: 1.6,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "月华账本 · 记录每一文钱",
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSerifSc(
              fontSize: 11,
              color: _inkDark.withValues(alpha: 0.25),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, Color valueColor,
      {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.notoSerifSc(
            fontSize: 14,
            color: _inkDark.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.zcoolXiaoWei(
            fontSize: bold ? 22 : 18,
            color: valueColor,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _ruleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "·",
            style: TextStyle(
              color: _gold,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.notoSerifSc(
                fontSize: 14,
                color: _inkDark.withValues(alpha: 0.7),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
