import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/expense.dart';

const _paperCard = Color(0xFFFFF8F0);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _jade = Color(0xFF5B7B6F);
const _border = Color(0xFFD4C5A9);
const _incomeGreen = Color(0xFF2E7D32);
const _amber = Color(0xFFE6A817);

class AddPage extends StatefulWidget {
  final List<Expense> expenseList;
  final double monthBudget;
  final double usedMoney;
  final double monthIncome;
  final List<String> expenseType;
  final List<String> incomeType;
  final Map<String, double> expenseBudgets;
  final void Function(double, String, String, bool) onAddExpense;
  final Future<String> Function() onAnalyze;

  const AddPage({
    super.key,
    required this.expenseList,
    required this.monthBudget,
    required this.usedMoney,
    required this.monthIncome,
    required this.expenseType,
    required this.incomeType,
    required this.expenseBudgets,
    required this.onAddExpense,
    required this.onAnalyze,
  });

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isAnalyzing = false;
  bool _isIncome = false;
  String _selectedType = "餐饮";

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

    // Budget warning for expense categories
    if (!_isIncome && widget.expenseBudgets.containsKey(_selectedType)) {
      final budgetLimit = widget.expenseBudgets[_selectedType]!;
      final currentSpent = widget.expenseList
          .where((e) =>
              !e.isIncome &&
              e.type == _selectedType &&
              e.createTime.year == DateTime.now().year &&
              e.createTime.month == DateTime.now().month)
          .fold(0.0, (s, e) => s + e.amount);
      if (currentSpent + money > budgetLimit) {
        _showBudgetWarning(_selectedType, budgetLimit, currentSpent + money);
        return;
      }
    }

    widget.onAddExpense(money, _selectedType, _descCtrl.text, _isIncome);
    _amountCtrl.clear();
    _descCtrl.clear();
  }

  void _showBudgetWarning(String type, double limit, double total) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, color: _amber, size: 22),
            SizedBox(width: 8),
            Text("预算超限"),
          ],
        ),
        content: Text(
          "「$type」分类预算为 ${limit.toStringAsFixed(0)} 元\n"
          "本次记账后将达 ${total.toStringAsFixed(1)} 元\n\n"
          "是否仍然记录？",
          style: GoogleFonts.notoSerifSc(height: 1.8),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onAddExpense(
                  double.tryParse(_amountCtrl.text) ?? 0,
                  _selectedType,
                  _descCtrl.text,
                  _isIncome);
              _amountCtrl.clear();
              _descCtrl.clear();
            },
            style: TextButton.styleFrom(foregroundColor: _vermilion),
            child: const Text("仍要记录"),
          ),
        ],
      ),
    );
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
    final types = _isIncome ? widget.incomeType : widget.expenseType;
    if (!types.contains(_selectedType)) {
      _selectedType = types.first;
    }

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text("本月支出",
                                style: GoogleFonts.notoSerifSc(
                                    fontSize: 12,
                                    color: _inkDark.withValues(alpha: 0.6),
                                    letterSpacing: 2)),
                            const SizedBox(height: 4),
                            Text(widget.usedMoney.toStringAsFixed(1),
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
                            Text("本月收入",
                                style: GoogleFonts.notoSerifSc(
                                    fontSize: 12,
                                    color: _inkDark.withValues(alpha: 0.6),
                                    letterSpacing: 2)),
                            const SizedBox(height: 4),
                            Text(widget.monthIncome.toStringAsFixed(1),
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
                            Text("本月结余",
                                style: GoogleFonts.notoSerifSc(
                                    fontSize: 12,
                                    color: _inkDark.withValues(alpha: 0.6),
                                    letterSpacing: 2)),
                            const SizedBox(height: 4),
                            Text(
                                (widget.monthIncome - widget.usedMoney)
                                    .toStringAsFixed(1),
                                style: GoogleFonts.zcoolXiaoWei(
                                    fontSize: 24,
                                    color: _inkBlack)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      backgroundColor: _border.withValues(alpha: 0.4),
                      valueColor: AlwaysStoppedAnimation(
                          ratio > 0.8 ? _vermilion : _jade),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "预算剩余 ${remaining.toStringAsFixed(1)} / 总计 ${widget.monthBudget.toStringAsFixed(0)}",
                    style: GoogleFonts.notoSerifSc(
                        fontSize: 12,
                        color: _inkDark.withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text("— 录入新账 —",
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSerifSc(
                  fontSize: 13,
                  color: _inkDark.withValues(alpha: 0.5),
                  letterSpacing: 6)),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text("支出")),
              ButtonSegment(value: true, label: Text("收入")),
            ],
            selected: {_isIncome},
            onSelectionChanged: (v) => setState(() => _isIncome = v.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return _isIncome ? _incomeGreen : _vermilion;
                }
                return _paperCard;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return Colors.white;
                return _inkDark;
              }),
              shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => FocusScope.of(context).unfocus(),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              labelText: _isIncome ? "收入金额" : "消费金额",
              prefixText: "¥ ",
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descCtrl,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => FocusScope.of(context).unfocus(),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(labelText: "备注说明"),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey(_isIncome),
            initialValue: _selectedType,
            items: types
                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedType = val);
            },
            decoration: InputDecoration(
              labelText: _isIncome ? "收入分类" : "消费分类",
            ),
            dropdownColor: _paperCard,
            style: GoogleFonts.notoSerifSc(color: _inkDark),
          ),
          // Budget hint for the selected expense category
          if (!_isIncome && widget.expenseBudgets.containsKey(_selectedType))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _budgetHint(_selectedType,
                  widget.expenseBudgets[_selectedType]!),
            ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
                backgroundColor: _isIncome ? _incomeGreen : _vermilion),
            child: Text(_isIncome ? "收 入 入 账" : "记 录 入 账"),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _isAnalyzing ? null : _analyze,
            style: OutlinedButton.styleFrom(
              foregroundColor: _inkDark,
              side: const BorderSide(color: _border),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: _isAnalyzing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: _jade))
                : Text("AI 全局分析",
                    style: GoogleFonts.notoSerifSc(
                        fontSize: 16, letterSpacing: 2)),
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
                letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _budgetHint(String type, double limit) {
    final current = widget.expenseList
        .where((e) =>
            !e.isIncome &&
            e.type == type &&
            e.createTime.year == DateTime.now().year &&
            e.createTime.month == DateTime.now().month)
        .fold(0.0, (s, e) => s + e.amount);
    final ratio = limit > 0 ? (current / limit).clamp(0.0, 1.0) : 0.0;
    final color = ratio > 0.85
        ? _vermilion
        : ratio > 0.6
            ? _amber
            : _jade;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.pie_chart_outline, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "$type 预算 ${limit.toStringAsFixed(0)}  ·  已用 ${current.toStringAsFixed(1)}",
              style: GoogleFonts.notoSerifSc(fontSize: 12, color: color),
            ),
          ),
          Text(
            "${(ratio * 100).toStringAsFixed(0)}%",
            style: GoogleFonts.zcoolXiaoWei(fontSize: 14, color: color),
          ),
        ],
      ),
    );
  }
}
