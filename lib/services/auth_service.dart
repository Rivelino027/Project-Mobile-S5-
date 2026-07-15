import 'dart:convert';
import 'api_service.dart';

class AuthResult {
  final bool success;
  final String message;
  final String? token;
  final Map<String, dynamic>? user;

  AuthResult({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });
}

class AuthService {
  // Register new user
  static Future<AuthResult> register(
      String username, String email, String password) async {
    try {
      final response = await ApiService.post('/auth.php', {
        'action': 'register',
        'username': username,
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        // Save token and user data
        if (data['token'] != null) {
          await ApiService.saveToken(data['token']);
        }
        if (data['user'] != null) {
          await ApiService.saveUserData(data['user']);
        }

        return AuthResult(
          success: true,
          message: data['message'] ?? 'Register berhasil',
          token: data['token'],
          user: data['user'],
        );
      } else {
        return AuthResult(
          success: false,
          message: data['message'] ?? 'Gagal register',
        );
      }
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Login user
  static Future<AuthResult> login(String email, String password) async {
    try {
      final response = await ApiService.post('/auth.php', {
        'action': 'login',
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        // Save token and user data
        if (data['token'] != null) {
          await ApiService.saveToken(data['token']);
        }
        if (data['user'] != null) {
          await ApiService.saveUserData(data['user']);
        }

        return AuthResult(
          success: true,
          message: data['message'] ?? 'Login berhasil',
          token: data['token'],
          user: data['user'],
        );
      } else {
        return AuthResult(
          success: false,
          message: data['message'] ?? 'Gagal login',
        );
      }
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Get current user profile
  static Future<AuthResult> getProfile() async {
    try {
      final response = await ApiService.post('/auth.php', {
        'action': 'profile',
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return AuthResult(
          success: true,
          message: 'Profile loaded',
          user: data['user'],
        );
      } else {
        return AuthResult(
          success: false,
          message: data['message'] ?? 'Gagal memuat profile',
        );
      }
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Logout
  static Future<void> logout() async {
    await ApiService.removeToken();
  }

  // Check if logged in
  static Future<bool> isLoggedIn() async {
    return await ApiService.isLoggedIn();
  }

  // Get stored user data
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return await ApiService.getUserData();
  }
}
