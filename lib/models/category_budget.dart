class CategoryBudget {
  final String category;
  final double budget;
  final bool isIncome;

  CategoryBudget({
    required this.category,
    required this.budget,
    this.isIncome = false,
  });

  Map<String, dynamic> toMap() => {
        'category': category,
        'budget': budget,
        'is_income': isIncome ? 1 : 0,
      };

  static CategoryBudget fromMap(Map<String, dynamic> m) => CategoryBudget(
        category: m['category'],
        budget: (m['budget'] as num).toDouble(),
        isIncome: m['is_income'] == 1,
      );
}
