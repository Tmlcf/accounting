enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String title; // maps to 'description' from API
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String category;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    required this.category,
  });

  /// Parse from Backend API response.
  /// Backend sends: id, type, amount (String), category, description, date (YYYY-MM-DD)
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    // Backend sends 'description' as the display text; fall back to 'title' if present
    final rawTitle = (json['description'] ?? json['title'] ?? '').toString();

    // Backend sends amount as String (e.g. "150.00"), parse to double
    final rawAmount = json['amount'];
    final double parsedAmount =
        rawAmount is num ? rawAmount.toDouble() : double.tryParse(rawAmount.toString()) ?? 0.0;

    // Backend sends date as "YYYY-MM-DD" — append time so DateTime.parse succeeds
    String rawDate = json['date']?.toString() ?? '';
    if (rawDate.isNotEmpty && !rawDate.contains('T')) {
      rawDate = '${rawDate}T00:00:00.000';
    }

    return TransactionModel(
      id: json['id']?.toString() ?? '',
      title: rawTitle,
      amount: parsedAmount,
      type: json['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      date: rawDate.isNotEmpty ? DateTime.parse(rawDate) : DateTime.now(),
      category: json['category']?.toString() ?? '',
    );
  }

  /// Serialize for sending to the Backend API (POST / PUT)
  Map<String, dynamic> toApiJson() {
    return {
      'type': type == TransactionType.income ? 'income' : 'expense',
      'amount': amount,
      'category': category,
      'description': title,
      'date':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    };
  }

  /// Full JSON (used internally / for debugging)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'date': date.toIso8601String(),
      'category': category,
    };
  }

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    DateTime? date,
    String? category,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      category: category ?? this.category,
    );
  }
}
