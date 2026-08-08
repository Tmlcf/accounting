import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../models/transaction.dart';

class ApiService {
  static const String baseUrl = 'https://flutter-backend-iota.vercel.app/api';
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = 'jwt_token';

  // Token Management
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // Header Helper
  static Map<String, String> _headers([String? token]) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Parse Error Message Helper
  static String _parseErrorMessage(http.Response response) {
    if (response.statusCode == 401) {
      return 'ยืนยันตัวตนล้มเหลว: โปรดเข้าสู่ระบบใหม่อีกครั้ง';
    }
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['error'] != null) {
        return data['error'].toString();
      }
    } catch (_) {}
    return 'เกิดข้อผิดพลาดในการเชื่อมต่อเซิร์ฟเวอร์ (${response.statusCode})';
  }

  // Login
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers(),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final String token = data['token'] as String;
      await saveToken(token);
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } else {
      throw Exception(_parseErrorMessage(response));
    }
  }

  // Register
  static Future<UserModel> register({
    required String fname,
    required String lname,
    required String email,
    required String password,
  }) async {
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
      throw Exception(_parseErrorMessage(response));
    }
  }

  // Get Profile (Me)
  static Future<UserModel> getMe() async {
    final token = await getToken();
    if (token == null) {
      throw Exception('ไม่พบ Token สำหรับการยืนยันตัวตน โปรดเข้าสู่ระบบ');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } else {
      await deleteToken();
      throw Exception(_parseErrorMessage(response));
    }
  }

  // Logout
  static Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: _headers(token),
        );
      } catch (_) {}
    }
    await deleteToken();
  }

  // ---------------------------------------------------------------------------
  // Instance methods for Transaction List / Add pages integration
  // ---------------------------------------------------------------------------

  Future<List<TransactionModel>> getTransactions() async {
    final token = await getToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/transactions'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List listJson = data['transactions'] ?? [];
      return listJson.map((e) {
        final map = Map<String, dynamic>.from(e);
        if (map['title'] == null && map['description'] != null) {
          map['title'] = map['description'];
        }
        return TransactionModel.fromJson(map);
      }).toList();
    } else {
      throw Exception(_parseErrorMessage(response));
    }
  }

  Future<void> addTransaction(TransactionModel tx) async {
    final token = await getToken();
    if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

    final response = await http.post(
      Uri.parse('$baseUrl/transactions'),
      headers: _headers(token),
      body: jsonEncode({
        'type': tx.type == TransactionType.income ? 'income' : 'expense',
        'amount': tx.amount,
        'category': tx.category,
        'description': tx.title,
        'date': '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}',
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(_parseErrorMessage(response));
    }
  }

  Future<void> deleteTransaction(String id) async {
    final token = await getToken();
    if (token == null) throw Exception('ไม่ได้เข้าสู่ระบบ');

    final response = await http.delete(
      Uri.parse('$baseUrl/transactions/$id'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseErrorMessage(response));
    }
  }
}

// Mock implementation for development environment
class MockApiService extends ApiService {
  static final List<TransactionModel> _mockTransactions = [
    TransactionModel(
      id: '1',
      title: 'เงินเดือน',
      amount: 45000.0,
      type: TransactionType.income,
      date: DateTime.now().subtract(const Duration(days: 2)),
      category: 'เงินเดือน',
    ),
    TransactionModel(
      id: '2',
      title: 'ซื้อของชำ',
      amount: 1200.0,
      type: TransactionType.expense,
      date: DateTime.now().subtract(const Duration(days: 1)),
      category: 'ช้อปปิ้ง',
    ),
  ];

  @override
  Future<List<TransactionModel>> getTransactions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_mockTransactions);
  }

  @override
  Future<void> addTransaction(TransactionModel tx) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockTransactions.add(tx);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockTransactions.removeWhere((tx) => tx.id == id);
  }
}
