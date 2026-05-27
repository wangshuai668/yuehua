import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/expense.dart';

const _paperCard = Color(0xFFFFF8F0);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _jade = Color(0xFF5B7B6F);
const _border = Color(0xFFD4C5A9);

class AddPage extends StatefulWidget {
  final List<Expense> expenseList;
  final double monthBudget;
  final double usedMoney;
  final String selectedType;
  final List<String> expenseType;
  final void Function(double, String, String) onAddExpense;
  final void Function(String) onTypeChanged;
  final Future<String> Function() onAnalyze;

  const AddPage({
    super.key,
    required this.expenseList,
    required this.monthBudget,
    required this.usedMoney,
    required this.selectedType,
    required this.expenseType,
    required this.onAddExpense,
    required this.onTypeChanged,
    required this.onAnalyze,
  });

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final money = double.tryParse(_amountCtrl.text) ?? 0;
    if (money <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("请输入有效金额")),
      );
      return;
    }
    widget.onAddExpense(money, widget.selectedType, _descCtrl.text);
    _amountCtrl.clear();
    _descCtrl.clear();
  }

  Future<void> _analyze() async {
    setState(() => _isAnalyzing = true);
    final res = await widget.onAnalyze();
    if (!mounted) return;
    setState(() => _isAnalyzing = false);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories, color: _vermilion, size: 22),
            SizedBox(width: 8),
            Text("消费分析报告"),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(res, style: GoogleFonts.notoSerifSc(height: 1.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("关闭"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.monthBudget - widget.usedMoney;
    final ratio = widget.monthBudget > 0
        ? (widget.usedMoney / widget.monthBudget).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      "本月余存",
                      style: GoogleFonts.notoSerifSc(
                        fontSize: 14,
                        color: _inkDark.withValues(alpha: 0.7),
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${remaining.toStringAsFixed(2)} 文",
                      style: GoogleFonts.zcoolXiaoWei(
                        fontSize: 36,
                        color: remaining < 0 ? _vermilion : _inkBlack,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        backgroundColor: _border.withValues(alpha: 0.4),
                        valueColor: AlwaysStoppedAnimation(
                          ratio > 0.8 ? _vermilion : _jade,
                        ),
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "已用 ${widget.usedMoney.toStringAsFixed(1)} / 总计 ${widget.monthBudget.toStringAsFixed(0)}",
                      style: GoogleFonts.notoSerifSc(
                        fontSize: 12,
                        color: _inkDark.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "— 录入新账 —",
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSerifSc(
                fontSize: 13,
                color: _inkDark.withValues(alpha: 0.5),
                letterSpacing: 6,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: const InputDecoration(
                labelText: "消费金额",
                prefixText: "¥ ",
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descCtrl,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: const InputDecoration(labelText: "消费备注"),
            ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: widget.selectedType,
            items: widget.expenseType
                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                .toList(),
            onChanged: (val) {
              if (val != null) widget.onTypeChanged(val);
            },
            decoration: const InputDecoration(labelText: "消费分类"),
            dropdownColor: _paperCard,
            style: GoogleFonts.notoSerifSc(color: _inkDark),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _save,
            child: const Text("记 录 入 账"),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _isAnalyzing ? null : _analyze,
            style: OutlinedButton.styleFrom(
              foregroundColor: _inkDark,
              side: const BorderSide(color: _border),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isAnalyzing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _jade,
                    ),
                  )
                : Text(
                    "AI 全局分析",
                    style: GoogleFonts.notoSerifSc(
                      fontSize: 16,
                      letterSpacing: 2,
                    ),
                  ),
          ),
          const SizedBox(height: 32),
          Divider(color: _border.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            "一粥一饭，当思来处不易\n半丝半缕，恒念物力维艰",
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSerifSc(
              fontSize: 12,
              color: _inkDark.withValues(alpha: 0.4),
              height: 1.8,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    ),
    );
  }
}
