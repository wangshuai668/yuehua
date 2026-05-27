import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/models/category_budget.dart';

void main() {
  group('CategoryBudget', () {
    test('toMap / fromMap round trip', () {
      final cb = CategoryBudget(
        category: '餐饮',
        budget: 1500,
        isIncome: false,
      );

      final map = cb.toMap();
      expect(map['category'], '餐饮');
      expect(map['budget'], 1500);
      expect(map['is_income'], 0);

      final restored = CategoryBudget.fromMap(map);
      expect(restored.category, cb.category);
      expect(restored.budget, cb.budget);
      expect(restored.isIncome, cb.isIncome);
    });

    test('income budget round trip', () {
      final cb = CategoryBudget(
        category: '工资',
        budget: 8000,
        isIncome: true,
      );

      final map = cb.toMap();
      expect(map['is_income'], 1);

      final restored = CategoryBudget.fromMap(map);
      expect(restored.isIncome, true);
    });

    test('budget can be zero', () {
      final cb = CategoryBudget(category: '其他', budget: 0);
      expect(cb.budget, 0);
      expect(cb.isIncome, false);
    });
  });
}
