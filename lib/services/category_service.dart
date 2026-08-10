import '../models/category_model.dart';
import 'api_service.dart';

/// Service for fetching categories from GET /api/categories.
/// Caches the result in memory to avoid repeated network calls within a session.
class CategoryService {
  static CategoryData? _cache;

  /// Fetch categories, returning from cache if already loaded.
  /// Pass [forceRefresh] = true to bypass the cache.
  static Future<CategoryData> getCategories({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) {
      return _cache!;
    }
    final data = await ApiService.getCategories();
    _cache = data;
    return data;
  }

  /// Returns the list of income category names (for dropdown menus).
  static Future<List<String>> getIncomeNames({bool forceRefresh = false}) async {
    final data = await getCategories(forceRefresh: forceRefresh);
    return data.income.map((c) => c.name).toList();
  }

  /// Returns the list of expense category names (for dropdown menus).
  static Future<List<String>> getExpenseNames({bool forceRefresh = false}) async {
    final data = await getCategories(forceRefresh: forceRefresh);
    return data.expense.map((c) => c.name).toList();
  }

  /// Returns category names filtered by [type] ('income' or 'expense').
  static Future<List<String>> getCategoryNames(String type,
      {bool forceRefresh = false}) async {
    final data = await getCategories(forceRefresh: forceRefresh);
    if (type == 'income') {
      return data.income.map((c) => c.name).toList();
    } else {
      return data.expense.map((c) => c.name).toList();
    }
  }

  /// Clears the in-memory cache (useful after logout).
  static void clearCache() {
    _cache = null;
  }
}
