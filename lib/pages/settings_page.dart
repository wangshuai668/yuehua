import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _jade = Color(0xFF5B7B6F);
const _gold = Color(0xFFC9A96E);

class SettingsPage extends StatefulWidget {
  final double monthBudget;
  final int salaryPayDay;
  final Future<void> Function(double, int) onSave;

  const SettingsPage({
    super.key,
    required this.monthBudget,
    required this.salaryPayDay,
    required this.onSave,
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

  @override
  Widget build(BuildContext context) {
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
                  _ruleItem("以设置发放日为周期起点"),
                  _ruleItem("满30天自动统计整月消费"),
                  _ruleItem("每日亥时三刻（23点）推送当日账目"),
                  _ruleItem("点击明细可查看单日AI评点"),
                  _ruleItem("左滑可删除旧账记录"),
                  _ruleItem("全局分析自动识别高额开销"),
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
