class Expense {
  final double amount;
  final String type;
  final String desc;
  final DateTime createTime;

  Expense({
    required this.amount,
    required this.type,
    required this.desc,
    required this.createTime,
  });

  Map<String, dynamic> toJson() => {
        "amount": amount,
        "type": type,
        "desc": desc,
        "time": createTime.toIso8601String(),
      };

  static Expense fromJson(Map<String, dynamic> json) => Expense(
        amount: (json["amount"] as num).toDouble(),
        type: json["type"],
        desc: json["desc"],
        createTime: DateTime.parse(json["time"]),
      );

  Expense copyWith({
    double? amount,
    String? type,
    String? desc,
    DateTime? createTime,
  }) =>
      Expense(
        amount: amount ?? this.amount,
        type: type ?? this.type,
        desc: desc ?? this.desc,
        createTime: createTime ?? this.createTime,
      );
}
