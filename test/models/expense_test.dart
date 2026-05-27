import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/models/expense.dart';

void main() {
  group('Expense', () {
    test('toJson / fromJson round trip', () {
      final now = DateTime(2026, 5, 27, 14, 30);
      final e = Expense(
        amount: 99.5,
        type: '餐饮',
        desc: '午餐',
        createTime: now,
        isIncome: false,
      );

      final json = e.toJson();
      expect(json['amount'], 99.5);
      expect(json['type'], '餐饮');
      expect(json['desc'], '午餐');
      expect(json['time'], now.toIso8601String());
      expect(json['isIncome'], false);
      expect(json['id'], isNotEmpty);

      final restored = Expense.fromJson(json);
      expect(restored.amount, e.amount);
      expect(restored.type, e.type);
      expect(restored.desc, e.desc);
      expect(restored.createTime, e.createTime);
      expect(restored.isIncome, e.isIncome);
      expect(restored.id, e.id);
    });

    test('income expense round trip', () {
      final now = DateTime.now();
      final e = Expense(
        amount: 5000,
        type: '工资',
        desc: '月薪',
        createTime: now,
        isIncome: true,
      );

      final json = e.toJson();
      expect(json['isIncome'], true);

      final restored = Expense.fromJson(json);
      expect(restored.isIncome, true);
      expect(restored.amount, 5000);
    });

    test('copyWith preserves identity', () {
      final now = DateTime.now();
      final e = Expense(
        amount: 50,
        type: '交通',
        desc: '地铁',
        createTime: now,
      );

      final modified = e.copyWith(amount: 100, desc: '打车');
      expect(modified.id, e.id);
      expect(modified.amount, 100);
      expect(modified.desc, '打车');
      expect(modified.type, '交通');
      expect(modified.createTime, now);
      expect(modified.isIncome, false);
    });

    test('default isIncome is false', () {
      final e = Expense(amount: 10, type: '其他', desc: '', createTime: DateTime.now());
      expect(e.isIncome, false);
    });

    test('id is auto generated', () {
      final e1 = Expense(amount: 1, type: 'a', desc: '', createTime: DateTime.now());
      final e2 = Expense(amount: 2, type: 'b', desc: '', createTime: DateTime.now());
      expect(e1.id, isNotEmpty);
      expect(e2.id, isNotEmpty);
      expect(e1.id, isNot(e2.id));
    });

    test('fromJson handles missing isIncome', () {
      final json = {
        'id': 'test123',
        'amount': 30,
        'type': '娱乐',
        'desc': '电影',
        'time': DateTime.now().toIso8601String(),
      };
      final e = Expense.fromJson(json);
      expect(e.isIncome, false);
      expect(e.amount, 30);
    });
  });
}
