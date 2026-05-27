import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/expense.dart';
import '../models/category_budget.dart';
import '../models/recurring_expense.dart';
import '../services/auth_service.dart';

const _paperBg = Color(0xFFFDF5E6);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);
const _jade = Color(0xFF5B7B6F);
const _gold = Color(0xFFC9A96E);
const _border = Color(0xFFD4C5A9);
const _incomeGreen = Color(0xFF2E7D32);

class SettingsPage extends StatefulWidget {
  final double monthBudget;
  final int salaryPayDay;
  final double usedMoney;
  final DateTime? cycleStart;
  final List<Expense> expenseList;
  final List<String> expenseTypes;
  final List<String> incomeTypes;
  final Map<String, double> expenseBudgets;
  final Map<String, double> incomeBudgets;
  final List<RecurringExpense> recurringList;
  final bool isDark;

  final Future<void> Function(double, int) onSave;
  final Future<void> Function(DateTime) onSaveCycleStart;
  final Future<void> Function(List<String>) onSaveExpenseTypes;
  final Future<void> Function(List<String>) onSaveIncomeTypes;
  final Future<void> Function(Expense) onEditExpense;
  final Future<void> Function(CategoryBudget) onSetCategoryBudget;
  final Future<void> Function(String, bool) onDeleteCategoryBudget;
  final Future<void> Function(RecurringExpense) onAddRecurring;
  final Future<void> Function(RecurringExpense) onUpdateRecurring;
  final Future<void> Function(String) onDeleteRecurring;
  final VoidCallback onToggleTheme;

  const SettingsPage({
    super.key,
    required this.monthBudget,
    required this.salaryPayDay,
    required this.usedMoney,
    required this.cycleStart,
    required this.expenseList,
    required this.expenseTypes,
    required this.incomeTypes,
    required this.expenseBudgets,
    required this.incomeBudgets,
    required this.recurringList,
    required this.isDark,
    required this.onSave,
    required this.onSaveCycleStart,
    required this.onSaveExpenseTypes,
    required this.onSaveIncomeTypes,
    required this.onEditExpense,
    required this.onSetCategoryBudget,
    required this.onDeleteCategoryBudget,
    required this.onAddRecurring,
    required this.onUpdateRecurring,
    required this.onDeleteRecurring,
    required this.onToggleTheme,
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
    _budgetCtrl =
        TextEditingController(text: widget.monthBudget.toStringAsFixed(0));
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
          const SnackBar(content: Text("请输入有效的生活费金额")));
      return;
    }
    if (payDay == null || payDay < 1 || payDay > 31) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("请输入有效的发放日期（1-31）")));
      return;
    }
    await widget.onSave(budget, payDay);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("周期设置已生效")));
  }

  Future<void> _pickCycleStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.cycleStart ?? now,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
              primary: _inkDark, onPrimary: _paperBg,
              surface: _paperBg, onSurface: _inkBlack),
          textTheme: GoogleFonts.notoSerifScTextTheme(Theme.of(ctx).textTheme),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      await widget.onSaveCycleStart(picked);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("周期起始日已更新")));
    }
  }

  void _showBudgetDialog({required bool forExpense}) {
    final types = forExpense ? widget.expenseTypes : widget.incomeTypes;
    final budgets =
        forExpense ? widget.expenseBudgets : widget.incomeBudgets;
    final ctrls = <String, TextEditingController>{};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(forExpense ? "支出分类预算" : "收入分类预算"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: types.map((t) {
                ctrls[t] ??= TextEditingController(
                    text: budgets[t]?.toStringAsFixed(0) ?? "");
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(t,
                            style: GoogleFonts.notoSerifSc(fontSize: 14)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: ctrls[t],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            isDense: true,
                            prefixText: "¥ ",
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                          ),
                        ),
                      ),
                      if (budgets.containsKey(t))
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            widget.onDeleteCategoryBudget(t, !forExpense);
                            setDlgState(() => ctrls.remove(t));
                          },
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text("取消")),
            TextButton(
              onPressed: () {
                for (final t in types) {
                  final v = double.tryParse(ctrls[t]?.text ?? "") ?? 0;
                  if (v > 0) {
                    widget.onSetCategoryBudget(CategoryBudget(
                      category: t,
                      budget: v,
                      isIncome: !forExpense,
                    ));
                  }
                }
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

  void _showAddRecurringDialog() {
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    bool isIncome = false;
    String type = widget.expenseTypes.first;
    int day = 1;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text("新增固定记账"),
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
                      setDlgState(() => isIncome = v.first),
                  style: ButtonStyle(
                    backgroundColor:
                        WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return isIncome ? _incomeGreen : _vermilion;
                      }
                      return _paperBg;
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
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: "金额", isDense: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                      labelText: "备注", isDense: true),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: day,
                  items: List.generate(28, (i) => i + 1)
                      .map((d) => DropdownMenuItem(
                          value: d, child: Text("每月${d}日")))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) day = v;
                  },
                  decoration: const InputDecoration(
                      labelText: "生成日期", isDense: true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text("取消")),
            TextButton(
              onPressed: () {
                final amt = double.tryParse(amountCtrl.text) ?? 0;
                if (amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("请输入有效金额")));
                  return;
                }
                widget.onAddRecurring(RecurringExpense(
                  amount: amt,
                  type: type,
                  desc: descCtrl.text,
                  dayOfMonth: day,
                  isIncome: isIncome,
                ));
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(foregroundColor: _vermilion),
              child: const Text("添加"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportCSV() async {
    if (widget.expenseList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("暂无数据可导出")));
      return;
    }
    final sorted = List<Expense>.from(widget.expenseList)
      ..sort((a, b) => a.createTime.compareTo(b.createTime));
    final buf = StringBuffer();
    buf.writeln("时间,类型,分类,金额,备注");
    for (final e in sorted) {
      final time =
          "${e.createTime.year}-${e.createTime.month.toString().padLeft(2, '0')}-${e.createTime.day.toString().padLeft(2, '0')} ${e.createTime.hour.toString().padLeft(2, '0')}:${e.createTime.minute.toString().padLeft(2, '0')}";
      final t = e.isIncome ? "收入" : "支出";
      final sign = e.isIncome ? "+" : "-";
      buf.writeln(
          "$time,$t,${e.type},$sign${e.amount.toStringAsFixed(2)},${e.desc}");
    }
    try {
      final dir =
          Directory("${Platform.environment['USERPROFILE']}\\Downloads");
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final now = DateTime.now();
      final filename =
          "月华账本_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.csv";
      final file = File("${dir.path}\\$filename");
      await file.writeAsString(buf.toString(), encoding: utf8);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("已导出到：${file.path}")));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("导出失败：$e")));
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
      final rem = (30 - daysElapsed).clamp(0, 30);
      daysRemaining = rem;
      dailyBudget = rem > 0 ? remaining / rem : 0;
    } else {
      daysElapsed = 0;
      daysRemaining = 0;
      dailyBudget = 0;
    }

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Theme toggle
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(widget.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                      color: _inkDark, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text("深色模式",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 15, color: _inkDark, letterSpacing: 2)),
                  ),
                  Switch(
                    value: widget.isDark,
                    onChanged: (_) => widget.onToggleTheme(),
                    activeTrackColor: _jade,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Password
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.lock_outline,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("密码保护",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
                  const SizedBox(height: 16),
                  _PasswordSection(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Budget settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.settings_outlined,
                        color: _inkDark, size: 20),
                    const SizedBox(width: 8),
                    Text("月度经费设置",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _budgetCtrl,
                    keyboardType: TextInputType.number,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    decoration: const InputDecoration(
                      labelText: "每月生活费总数",
                      prefixText: "¥ ",
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _dayCtrl,
                    keyboardType: TextInputType.number,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    decoration: const InputDecoration(
                      labelText: "每月发放日期",
                      suffixText: "日",
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                      onPressed: _save, child: const Text("确认保存")),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Cycle start
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.calendar_month_outlined,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("周期起始日",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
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
                                    : _inkDark.withValues(alpha: 0.4)),
                          ),
                          const Icon(Icons.edit_calendar,
                              color: _inkDark, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.cycleStart != null) ...[
            const SizedBox(height: 16),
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
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.auto_graph,
                            color: _jade, size: 20),
                        const SizedBox(width: 8),
                        Text("预算建议",
                            style: GoogleFonts.notoSerifSc(
                                fontSize: 17,
                                color: _inkBlack,
                                letterSpacing: 3)),
                      ]),
                      const SizedBox(height: 20),
                      _infoRow("已过天数", "$daysElapsed 天",
                          daysElapsed > 25 ? _vermilion : _inkDark),
                      const SizedBox(height: 12),
                      _infoRow("剩余天数", "$daysRemaining 天",
                          daysRemaining <= 5 ? _vermilion : _jade),
                      const SizedBox(height: 12),
                      _infoRow("剩余可用", "${remaining.toStringAsFixed(1)} 文",
                          remaining < 0 ? _vermilion : _inkDark),
                      const SizedBox(height: 12),
                      const Divider(color: _border),
                      const SizedBox(height: 8),
                      _infoRow(
                          "每日预算建议",
                          "${dailyBudget >= 0 ? dailyBudget.toStringAsFixed(1) : "0.0"} 文/天",
                          dailyBudget <= 10 ? _vermilion : _jade,
                          bold: true),
                      if (dailyBudget <= 10) ...[
                        const SizedBox(height: 12),
                        Text("⚠ 余额紧张，建议节制消费",
                            style: GoogleFonts.notoSerifSc(
                                fontSize: 13,
                                color: _vermilion,
                                letterSpacing: 1)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Category budgets
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("分类预算",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
                  const SizedBox(height: 12),
                  Text("为每个支出/收入分类设置月度预算上限，超支时提醒",
                      style: GoogleFonts.notoSerifSc(
                          fontSize: 12,
                          color: _inkDark.withValues(alpha: 0.5),
                          height: 1.5)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              _showBudgetDialog(forExpense: true),
                          child: const Text("支出预算"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              _showBudgetDialog(forExpense: false),
                          child: const Text("收入预算"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Recurring expenses
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.repeat_outlined,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("固定记账",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
                  const SizedBox(height: 12),
                  Text("每月固定日期自动生成记账条目（如房租、话费、工资等）",
                      style: GoogleFonts.notoSerifSc(
                          fontSize: 12,
                          color: _inkDark.withValues(alpha: 0.5),
                          height: 1.5)),
                  const SizedBox(height: 12),
                  if (widget.recurringList.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text("暂无固定记账项",
                          style: GoogleFonts.notoSerifSc(
                              fontSize: 13,
                              color: _inkDark.withValues(alpha: 0.4))),
                    )
                  else
                    ...widget.recurringList.map((r) => Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              r.isIncome
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              color: r.isIncome ? _incomeGreen : _vermilion,
                              size: 18,
                            ),
                            title: Text(
                              "${r.desc.isEmpty ? (r.isIncome ? "收入" : "支出") : r.desc}  ·  每月${r.dayOfMonth}日",
                              style: GoogleFonts.notoSerifSc(fontSize: 13),
                            ),
                            subtitle: Text(
                              "${r.type}  ·  ${r.amount.toStringAsFixed(0)}元  ·  ${r.enabled ? "启用" : "停用"}",
                              style: TextStyle(
                                  fontSize: 11,
                                  color: _inkDark.withValues(alpha: 0.5)),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    r.enabled
                                        ? Icons.check_circle
                                        : Icons.cancel_outlined,
                                    color: r.enabled ? _jade : Colors.grey,
                                    size: 18,
                                  ),
                                  onPressed: () => widget
                                      .onUpdateRecurring(r.copyWith(
                                          enabled: !r.enabled)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      size: 16, color: Colors.grey),
                                  onPressed: () =>
                                      widget.onDeleteRecurring(r.id),
                                ),
                              ],
                            ),
                          ),
                        )),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _showAddRecurringDialog,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text("新增固定记账"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _inkDark,
                      side: const BorderSide(color: _border),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Category management
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.category_outlined,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("分类管理",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
                  const SizedBox(height: 16),
                  _buildCategoryEditor(
                    title: "支出分类",
                    types: widget.expenseTypes,
                    color: _vermilion,
                    onAdd: (t) {
                      if (widget.expenseTypes.contains(t)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("该分类已存在")));
                        return;
                      }
                      widget.onSaveExpenseTypes([...widget.expenseTypes, t]);
                    },
                    onRemove: (t) {
                      if (widget.expenseTypes.length <= 1) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("至少保留一个分类")));
                        return;
                      }
                      widget.onSaveExpenseTypes(
                          widget.expenseTypes.where((x) => x != t).toList());
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryEditor(
                    title: "收入分类",
                    types: widget.incomeTypes,
                    color: _incomeGreen,
                    onAdd: (t) {
                      if (widget.incomeTypes.contains(t)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("该分类已存在")));
                        return;
                      }
                      widget.onSaveIncomeTypes([...widget.incomeTypes, t]);
                    },
                    onRemove: (t) {
                      if (widget.incomeTypes.length <= 1) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("至少保留一个分类")));
                        return;
                      }
                      widget.onSaveIncomeTypes(
                          widget.incomeTypes.where((x) => x != t).toList());
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Export
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.download_outlined,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("数据导出",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 17, color: _inkBlack, letterSpacing: 3)),
                  ]),
                  const SizedBox(height: 16),
                  Text("将所有记账记录导出为 CSV 格式，可用 Excel 打开",
                      style: GoogleFonts.notoSerifSc(
                          fontSize: 13,
                          color: _inkDark.withValues(alpha: 0.6),
                          height: 1.5)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _exportCSV,
                    icon: const Icon(Icons.file_download),
                    label: const Text("导出为 CSV"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _inkDark,
                      side: const BorderSide(color: _border),
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Instructions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.menu_book_outlined,
                        color: _jade, size: 20),
                    const SizedBox(width: 8),
                    Text("使用说明",
                        style: GoogleFonts.notoSerifSc(
                            fontSize: 16, color: _inkBlack, letterSpacing: 2)),
                  ]),
                  const SizedBox(height: 16),
                  _ruleItem("设置月度经费和发放日，自动保存"),
                  _ruleItem("设置实际收到生活费的日期作为周期起始"),
                  _ruleItem("周期为30天，系统自动计算每日可用预算"),
                  _ruleItem("支持收入/支出双向记账，分类自定义"),
                  _ruleItem("为每个分类设置预算上限，超支提醒"),
                  _ruleItem("固定记账每月自动生成（房租、话费等）"),
                  _ruleItem("趋势图展示每日消费波动，辅助分析"),
                  _ruleItem("点击明细查看单日AI评点，长按编辑记录"),
                  _ruleItem("左右滑动月份切换，搜索筛选一目了然"),
                  _ruleItem("每日亥时三刻（23点）推送当日账目"),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text("静以修身，俭以养德",
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSerifSc(
                  fontSize: 13,
                  color: _inkDark.withValues(alpha: 0.35),
                  height: 1.6,
                  letterSpacing: 3)),
          const SizedBox(height: 8),
          Text("月华账本 · 记录每一文钱",
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSerifSc(
                  fontSize: 11,
                  color: _inkDark.withValues(alpha: 0.25),
                  letterSpacing: 2)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCategoryEditor({
    required String title,
    required List<String> types,
    required Color color,
    required void Function(String) onAdd,
    required void Function(String) onRemove,
  }) {
    final ctrl = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: GoogleFonts.notoSerifSc(
                fontSize: 14, color: _inkDark, letterSpacing: 1)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: types
              .map((t) => Chip(
                    label: Text(t,
                        style: GoogleFonts.notoSerifSc(fontSize: 13)),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => onRemove(t),
                    backgroundColor: color.withValues(alpha: 0.1),
                    side: BorderSide(color: color.withValues(alpha: 0.3)),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: ctrl,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: const InputDecoration(
                  hintText: "新分类名称",
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                final t = ctrl.text.trim();
                if (t.isNotEmpty) {
                  onAdd(t);
                  ctrl.clear();
                }
              },
              child: const Text("添加"),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value, Color valueColor,
      {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.notoSerifSc(
                fontSize: 14, color: _inkDark.withValues(alpha: 0.7))),
        Text(value,
            style: GoogleFonts.zcoolXiaoWei(
                fontSize: bold ? 22 : 18,
                color: valueColor,
                letterSpacing: 1)),
      ],
    );
  }

  Widget _ruleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("·",
              style: TextStyle(
                  color: _gold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: GoogleFonts.notoSerifSc(
                    fontSize: 14,
                    color: _inkDark.withValues(alpha: 0.7),
                    height: 1.5)),
          ),
        ],
      ),
    );
  }
}

class _PasswordSection extends StatefulWidget {
  @override
  State<_PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends State<_PasswordSection> {
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hasPassword = false;
  bool _showSetForm = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final has = await AuthService.hasPassword();
    if (mounted) setState(() => _hasPassword = has);
  }

  Future<void> _set() async {
    final newPw = _newCtrl.text;
    final confirm = _confirmCtrl.text;
    if (newPw.isEmpty || newPw.length < 4) {
      _snack("密码至少4位");
      return;
    }
    if (newPw != confirm) {
      _snack("两次密码不一致");
      return;
    }
    if (_hasPassword) {
      final ok = await AuthService.verify(_oldCtrl.text);
      if (!ok) { _snack("旧密码错误"); return; }
    }
    await AuthService.setPassword(newPw);
    _newCtrl.clear();
    _confirmCtrl.clear();
    _oldCtrl.clear();
    if (mounted) {
      setState(() { _hasPassword = true; _showSetForm = false; });
      _snack("密码已设置");
    }
  }

  Future<void> _remove() async {
    final ok = await AuthService.verify(_oldCtrl.text);
    if (!ok) { _snack("密码错误"); return; }
    await AuthService.removePassword();
    _oldCtrl.clear();
    if (mounted) {
      setState(() { _hasPassword = false; _showSetForm = false; });
      _snack("密码已移除");
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPassword && !_showSetForm) {
      return ElevatedButton(
        onPressed: () => setState(() => _showSetForm = true),
        child: const Text("设置密码"),
      );
    }
    return Column(
      children: [
        if (_hasPassword)
          Text("已开启密码保护",
              style: GoogleFonts.notoSerifSc(
                  fontSize: 13, color: _jade, letterSpacing: 1)),
        const SizedBox(height: 12),
        if (_hasPassword) TextField(
          controller: _oldCtrl,
          obscureText: true,
          decoration: const InputDecoration(
              labelText: "当前密码", isDense: true),
        ),
        if (_showSetForm || !_hasPassword) ...[
          if (_hasPassword) const SizedBox(height: 8),
          TextField(
            controller: _newCtrl,
            obscureText: true,
            decoration: InputDecoration(
                labelText: _hasPassword ? "新密码" : "设置密码", isDense: true),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmCtrl,
            obscureText: true,
            decoration: const InputDecoration(
                labelText: "确认密码", isDense: true),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _set,
            child: Text(_hasPassword ? "更新密码" : "确认设置"),
          ),
        ],
        if (_hasPassword && !_showSetForm) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => setState(() => _showSetForm = true),
                child: const Text("修改密码"),
              ),
              const SizedBox(width: 16),
              TextButton(
                onPressed: _remove,
                style: TextButton.styleFrom(foregroundColor: _vermilion),
                child: const Text("移除密码"),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
