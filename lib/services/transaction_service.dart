import '../models/transaction.dart';
import '../models/category_model.dart';
import 'api_service.dart';

/// High-level wrapper for transaction CRUD operations.
/// All HTTP logic lives in [ApiService].
class TransactionService {
  /// Fetch transactions list and summary from `GET /api/transactions`.
  /// Returns a map with keys:
  ///   - `transactions`: `List<TransactionModel>`
  ///   - `summary`: `TransactionSummary`
  static Future<Map<String, dynamic>> getTransactions({
    String? type,
    String? startDate,
    String? endDate,
    String? category,
    int page = 1,
    int limit = 50,
  }) {
    return ApiService.getTransactions(
      type: type,
      startDate: startDate,
      endDate: endDate,
      category: category,
      page: page,
      limit: limit,
    );
  }

  /// Create a new transaction via POST /api/transactions.
  static Future<TransactionModel> addTransaction(TransactionModel tx) {
    return ApiService.addTransaction(tx);
  }

  /// Update an existing transaction via PUT /api/transactions/:id.
  static Future<TransactionModel> updateTransaction(
      String id, TransactionModel tx) {
    return ApiService.updateTransaction(id, tx);
  }

  /// Delete a transaction via DELETE /api/transactions/:id.
  static Future<void> deleteTransaction(String id) {
    return ApiService.deleteTransaction(id);
  }

  /// Convenience: returns only the transactions list (no summary).
  static Future<List<TransactionModel>> getTransactionList({
    String? type,
    int limit = 50,
  }) async {
    final result = await ApiService.getTransactions(type: type, limit: limit);
    return result['transactions'] as List<TransactionModel>;
  }

  /// Convenience: returns only the summary.
  static Future<TransactionSummary> getSummary() async {
    final result = await ApiService.getTransactions(limit: 1);
    return result['summary'] as TransactionSummary;
  }
}
