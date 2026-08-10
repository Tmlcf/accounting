/// Represents a single category item returned by GET /api/categories
class CategoryModel {
  final String id;
  final String name;
  final String icon; // Material icon name string (e.g. "restaurant")

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'category',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
    };
  }
}

/// Holds both income and expense categories
class CategoryData {
  final List<CategoryModel> income;
  final List<CategoryModel> expense;

  const CategoryData({
    required this.income,
    required this.expense,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    final incomeList = (json['income'] as List<dynamic>? ?? [])
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final expenseList = (json['expense'] as List<dynamic>? ?? [])
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return CategoryData(income: incomeList, expense: expenseList);
  }
}

/// Summary returned alongside transactions from GET /api/transactions
class TransactionSummary {
  final double totalIncome;
  final double totalExpense;
  final double balance;

  const TransactionSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '0') ?? 0.0;

    return TransactionSummary(
      totalIncome: parseDouble(json['totalIncome']),
      totalExpense: parseDouble(json['totalExpense']),
      balance: parseDouble(json['balance']),
    );
  }
}
