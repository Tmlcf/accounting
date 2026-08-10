import '../models/user_model.dart';
import 'api_service.dart';

/// High-level wrapper around authentication-related API calls.
/// Delegates all HTTP work to [ApiService].
class AuthService {
  /// Log in with email and password.
  /// Saves the JWT token via [ApiService.saveToken] on success.
  static Future<UserModel> login({
    required String email,
    required String password,
  }) {
    return ApiService.login(email: email, password: password);
  }

  /// Register a new account.
  /// Saves the JWT token via [ApiService.saveToken] on success.
  static Future<UserModel> register({
    required String fname,
    required String lname,
    required String email,
    required String password,
  }) {
    return ApiService.register(
      fname: fname,
      lname: lname,
      email: email,
      password: password,
    );
  }

  /// Fetch the profile of the currently authenticated user.
  static Future<UserModel> getMe() {
    return ApiService.getMe();
  }

  /// Log out: revokes token on server and deletes the local token.
  static Future<void> logout() {
    return ApiService.logout();
  }

  /// Returns true if a token is stored locally (user may be logged in).
  static Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    return token != null && token.isNotEmpty;
  }
}
