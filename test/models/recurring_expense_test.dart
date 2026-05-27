import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/models/recurring_expense.dart';

void main() {
  group('RecurringExpense', () {
    test('toMap / fromMap round trip', () {
      final re = RecurringExpense(
        amount: 2000,
        type: '住房',
        desc: '房租',
        dayOfMonth: 5,
        isIncome: false,
        enabled: true,
        lastGenerated: DateTime(2026, 4, 5),
      );

      final map = re.toMap();
      expect(map['amount'], 2000);
      expect(map['day_of_month'], 5);
      expect(map['is_income'], 0);
      expect(map['enabled'], 1);

      final restored = RecurringExpense.fromMap(map);
      expect(restored.amount, re.amount);
      expect(restored.type, re.type);
      expect(restored.desc, re.desc);
      expect(restored.dayOfMonth, re.dayOfMonth);
      expect(restored.isIncome, re.isIncome);
      expect(restored.enabled, re.enabled);
      expect(restored.lastGenerated, re.lastGenerated);
    });

    test('needsGeneration returns true when never generated', () {
      final re = RecurringExpense(
        amount: 100,
        type: '其他',
        desc: 'test',
        dayOfMonth: 1,
        lastGenerated: null,
      );
      expect(re.needsGeneration, isTrue);
    });

    test('needsGeneration returns false when disabled', () {
      final re = RecurringExpense(
        amount: 100,
        type: '其他',
        desc: 'test',
        dayOfMonth: 1,
        enabled: false,
        lastGenerated: null,
      );
      expect(re.needsGeneration, isFalse);
    });

    test('needsGeneration returns true for previous month', () {
      final re = RecurringExpense(
        amount: 100,
        type: '其他',
        desc: 'test',
        dayOfMonth: 1,
        lastGenerated: DateTime(2024, 1, 1),
      );
      expect(re.needsGeneration, isTrue);
    });

    test('needsGeneration returns false for current month', () {
      final now = DateTime.now();
      final re = RecurringExpense(
        amount: 100,
        type: '其他',
        desc: 'test',
        dayOfMonth: 1,
        lastGenerated: DateTime(now.year, now.month, 1),
      );
      expect(re.needsGeneration, isFalse);
    });

    test('copyWith works correctly', () {
      final re = RecurringExpense(
        amount: 500,
        type: '交通',
        desc: '公交卡',
        dayOfMonth: 15,
        isIncome: false,
        enabled: true,
      );

      final copy = re.copyWith(amount: 600, enabled: false);
      expect(copy.id, re.id);
      expect(copy.amount, 600);
      expect(copy.enabled, false);
      expect(copy.dayOfMonth, 15);
    });

    test('id is auto generated', () {
      final re1 = RecurringExpense(amount: 1, type: 'a', desc: '', dayOfMonth: 1);
      final re2 = RecurringExpense(amount: 2, type: 'b', desc: '', dayOfMonth: 2);
      expect(re1.id, isNot(re2.id));
    });
  });
}
