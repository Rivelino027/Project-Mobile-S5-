import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = true;
  Map<String, dynamic>? _user;
  int _cartCount = 0;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get user => _user;
  int get cartCount => _cartCount;

  AuthProvider() {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    _isLoggedIn = await AuthService.isLoggedIn();
    if (_isLoggedIn) {
      _user = await AuthService.getCurrentUser();
      await refreshCartCount();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<AuthResult> login(String email, String password) async {
    final result = await AuthService.login(email, password);
    if (result.success) {
      _isLoggedIn = true;
      _user = result.user;
      await refreshCartCount();
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> register(
      String username, String email, String password) async {
    final result = await AuthService.register(username, email, password);
    if (result.success) {
      _isLoggedIn = true;
      _user = result.user;
      await refreshCartCount();
      notifyListeners();
    }
    return result;
  }

  Future<void> logout() async {
    await AuthService.logout();
    _isLoggedIn = false;
    _user = null;
    _cartCount = 0;
    notifyListeners();
  }

  Future<void> refreshCartCount() async {
    if (_isLoggedIn) {
      _cartCount = await CartService.getCartCount();
      notifyListeners();
    }
  }

  void updateCartCount(int count) {
    _cartCount = count;
    notifyListeners();
  }
}
