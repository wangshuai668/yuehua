import 'dart:math';

class Expense {
  final String id;
  final double amount;
  final String type;
  final String desc;
  final DateTime createTime;
  final bool isIncome;

  Expense({
    String? id,
    required this.amount,
    required this.type,
    required this.desc,
    required this.createTime,
    this.isIncome = false,
  }) : id = id ??
            '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}_${Random().nextInt(99999).toRadixString(36)}';

  Map<String, dynamic> toJson() => {
        "id": id,
        "amount": amount,
        "type": type,
        "desc": desc,
        "time": createTime.toIso8601String(),
        "isIncome": isIncome,
      };

  static Expense fromJson(Map<String, dynamic> json) => Expense(
        id: json["id"],
        amount: (json["amount"] as num).toDouble(),
        type: json["type"],
        desc: json["desc"],
        createTime: DateTime.parse(json["time"]),
        isIncome: json["isIncome"] ?? false,
      );

  Expense copyWith({
    double? amount,
    String? type,
    String? desc,
    DateTime? createTime,
    bool? isIncome,
  }) =>
      Expense(
        id: id,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        desc: desc ?? this.desc,
        createTime: createTime ?? this.createTime,
        isIncome: isIncome ?? this.isIncome,
      );
}
