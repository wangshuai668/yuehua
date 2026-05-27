class RecurringExpense {
  final String id;
  final double amount;
  final String type;
  final String desc;
  final int dayOfMonth;
  final bool isIncome;
  final bool enabled;
  final DateTime? lastGenerated;

  static int _counter = 0;

  RecurringExpense({
    String? id,
    required this.amount,
    required this.type,
    required this.desc,
    required this.dayOfMonth,
    this.isIncome = false,
    this.enabled = true,
    this.lastGenerated,
  }) : id = id ?? 'recur_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}_${_counter++}';

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'type': type,
        'desc': desc,
        'day_of_month': dayOfMonth,
        'is_income': isIncome ? 1 : 0,
        'enabled': enabled ? 1 : 0,
        'last_generated': lastGenerated?.toIso8601String(),
      };

  static RecurringExpense fromMap(Map<String, dynamic> m) => RecurringExpense(
        id: m['id'],
        amount: (m['amount'] as num).toDouble(),
        type: m['type'],
        desc: m['desc'] ?? '',
        dayOfMonth: m['day_of_month'],
        isIncome: m['is_income'] == 1,
        enabled: m['enabled'] == 1,
        lastGenerated: m['last_generated'] != null
            ? DateTime.parse(m['last_generated'])
            : null,
      );

  bool get needsGeneration {
    final now = DateTime.now();
    if (!enabled) return false;
    if (lastGenerated == null) return true;
    return lastGenerated!.year < now.year ||
        lastGenerated!.month < now.month;
  }

  RecurringExpense copyWith({
    double? amount,
    String? type,
    String? desc,
    int? dayOfMonth,
    bool? isIncome,
    bool? enabled,
    DateTime? lastGenerated,
  }) =>
      RecurringExpense(
        id: id,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        desc: desc ?? this.desc,
        dayOfMonth: dayOfMonth ?? this.dayOfMonth,
        isIncome: isIncome ?? this.isIncome,
        enabled: enabled ?? this.enabled,
        lastGenerated: lastGenerated ?? this.lastGenerated,
      );
}
