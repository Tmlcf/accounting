import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../models/transaction.dart';
import '../models/category_model.dart';

/// Low-level HTTP client for the Daily Accounting REST API.
///
/// All HTTP requests live here. Higher-level services
/// (AuthService, TransactionService, CategoryService) delegate to this class.
class ApiService {
  static const String baseUrl = 'https://flutter-backend-iota.vercel.app/api';
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = 'jwt_token';

  // ---------------------------------------------------------------------------
  // Token Management (flutter_secure_storage)
  // ---------------------------------------------------------------------------

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // ---------------------------------------------------------------------------
  // Internal Helpers
  // ---------------------------------------------------------------------------

  static Map<String, String> _headers([String? token]) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Converts HTTP / network errors into user-friendly Thai messages.
  static String parseErrorMessage(http.Response response) {
    switch (response.statusCode) {
      case 400:
        try {
          final data = jsonDecode(response.body);
          if (data is Map && data['error'] != null) {
            return 'ข้อมูลไม่ถูกต้อง: ${data['error']}';
          }
        } catch (_) {}
        return 'ข้อมูลที่ส่งไม่ถูกต้อง (400)';
      case 401:
        return 'ยืนยันตัวตนล้มเหลว: โปรดเข้าสู่ระบบใหม่อีกครั้ง (401)';
      case 403:
        return 'ไม่มีสิทธิ์เข้าถึงข้อมูลนี้ (403)';
      case 404:
        return 'ไม่พบข้อมูลที่ต้องการ (404)';
      case 429:
        return 'ส่งคำขอบ่อยเกินไป โปรดรอสักครู่แล้วลองใหม่ (429)';
      case 500:
        return 'เกิดข้อผิดพลาดภายในเซิร์ฟเวอร์ โปรดลองใหม่อีกครั้ง (500)';
      default:
        try {
          final data = jsonDecode(response.body);
          if (data is Map && data['error'] != null) {
            return data['error'].toString();
          }
        } catch (_) {}
        return 'เกิดข้อผิดพลาดในการเชื่อมต่อเซิร์ฟเวอร์ (${response.statusCode})';
    }
  }

  /// Wraps network calls and converts socket/timeout exceptions to Thai messages.
  static Future<T> _safeCall<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on SocketException {
      throw Exception('ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ โปรดตรวจสอบการเชื่อมต่อ');
    } on HttpException {
      throw Exception('เกิดข้อผิดพลาดในการเชื่อมต่อ HTTP');
    } on FormatException {
      throw Exception('ไม่สามารถอ่านข้อมูลจากเซิร์ฟเวอร์ได้');
    }
  }

  // ---------------------------------------------------------------------------
  // 1. Authentication
  // ---------------------------------------------------------------------------

  /// POST /api/auth/login — Returns UserModel and saves JWT token.
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    return _safeCall(() async {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers(),
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String token = data['token'] as String;
        await saveToken(token);
        return UserModel.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  /// POST /api/auth/register — Returns UserModel and saves JWT token.
  static Future<UserModel> register({
    required String fname,
    required String lname,
    required String email,
    required String password,
  }) async {
    return _safeCall(() async {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers(),
        body: jsonEncode({
          'fname': fname,
          'lname': lname,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String token = data['token'] as String;
        await saveToken(token);
        return UserModel.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  /// GET /api/auth/me — Returns the currently authenticated user's profile.
  static Future<UserModel> getMe() async {
    return _safeCall(() async {
      final token = await getToken();
      if (token == null) {
        throw Exception('ไม่พบ Token โปรดเข้าสู่ระบบก่อน');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: _headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        if (response.statusCode == 401) {
          await deleteToken(); // Token revoked — force re-login
        }
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  /// POST /api/auth/logout — Revokes the token server-side and deletes local copy.
  static Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: _headers(token),
        );
      } catch (_) {
        // Even if the server call fails, we still delete the local token
      }
    }
    await deleteToken();
  }

  // ---------------------------------------------------------------------------
  // 2. Transactions
  // ---------------------------------------------------------------------------

  /// GET /api/transactions — Returns transactions list + summary.
  static Future<Map<String, dynamic>> getTransactions({
    String? type,
    String? startDate,
    String? endDate,
    String? category,
    int page = 1,
    int limit = 50,
  }) async {
    return _safeCall(() async {
      final token = await getToken();
      if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (type != null && type.isNotEmpty) queryParams['type'] = type;
      if (startDate != null && startDate.isNotEmpty) queryParams['startDate'] = startDate;
      if (endDate != null && endDate.isNotEmpty) queryParams['endDate'] = endDate;
      if (category != null && category.isNotEmpty) queryParams['category'] = category;

      final uri = Uri.parse('$baseUrl/transactions').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> listJson = data['transactions'] as List<dynamic>? ?? [];
        final List<TransactionModel> transactions = listJson
            .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList();

        final summaryJson = data['summary'] as Map<String, dynamic>? ?? {};
        final summary = TransactionSummary.fromJson(summaryJson);

        return {
          'transactions': transactions,
          'summary': summary,
        };
      } else {
        if (response.statusCode == 401) await deleteToken();
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  /// POST /api/transactions — Creates a new transaction.
  static Future<TransactionModel> addTransaction(TransactionModel tx) async {
    return _safeCall(() async {
      final token = await getToken();
      if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

      final response = await http.post(
        Uri.parse('$baseUrl/transactions'),
        headers: _headers(token),
        body: jsonEncode(tx.toApiJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return TransactionModel.fromJson(
            data['transaction'] as Map<String, dynamic>);
      } else {
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  /// PUT /api/transactions/:id — Updates an existing transaction.
  static Future<TransactionModel> updateTransaction(
      String id, TransactionModel tx) async {
    return _safeCall(() async {
      final token = await getToken();
      if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

      final response = await http.put(
        Uri.parse('$baseUrl/transactions/$id'),
        headers: _headers(token),
        body: jsonEncode(tx.toApiJson()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return TransactionModel.fromJson(
            data['transaction'] as Map<String, dynamic>);
      } else {
        if (response.statusCode == 401) await deleteToken();
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  /// DELETE /api/transactions/:id — Deletes a transaction.
  static Future<void> deleteTransaction(String id) async {
    return _safeCall(() async {
      final token = await getToken();
      if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

      final response = await http.delete(
        Uri.parse('$baseUrl/transactions/$id'),
        headers: _headers(token),
      );

      if (response.statusCode != 200) {
        if (response.statusCode == 401) await deleteToken();
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  // ---------------------------------------------------------------------------
  // 3. Categories
  // ---------------------------------------------------------------------------

  /// GET /api/categories — Returns predefined income and expense categories.
  /// No auth required.
  static Future<CategoryData> getCategories() async {
    return _safeCall(() async {
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return CategoryData.fromJson(data);
      } else {
        throw Exception(parseErrorMessage(response));
      }
    });
  }

  // ---------------------------------------------------------------------------
  // 4. Reports
  // ---------------------------------------------------------------------------

  /// GET /api/reports/summary — Returns monthly summary and category breakdown.
  static Future<Map<String, dynamic>> getReportsSummary({String? month}) async {
    return _safeCall(() async {
      final token = await getToken();
      if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

      final queryParams = <String, String>{};
      if (month != null && month.isNotEmpty) queryParams['month'] = month;

      final uri = Uri.parse('$baseUrl/reports/summary')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(uri, headers: _headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final summaryJson = data['summary'] as Map<String, dynamic>? ?? {};
        final breakdownList =
            data['categoryBreakdown'] as List<dynamic>? ?? [];

        return {
          'month': data['month']?.toString() ?? month ?? 'all',
          'summary': TransactionSummary.fromJson(summaryJson),
          'categoryBreakdown': breakdownList
              .map((e) => e as Map<String, dynamic>)
              .toList(),
        };
      } else {
        if (response.statusCode == 401) await deleteToken();
        throw Exception(parseErrorMessage(response));
      }
    });
  }
}
