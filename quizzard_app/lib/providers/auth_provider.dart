import 'package:flutter/material.dart';
import 'package:quizzard_app/services/api_service.dart';
import 'package:quizzard_app/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get user        => _user;
  bool                  get isLoggedIn  => _isLoggedIn;
  bool                  get isLoading   => _isLoading;
  String?               get errorMessage => _errorMessage;
  String?               get role        => _user?['role'];

  // ─── Initialize ────────────────────────────────────────────
  // Called on app launch to check if a token already exists

  Future<void> initialize() async {
    final token = await ApiService.getToken();
    if (token != null) {
      _isLoggedIn = true;
    }
    notifyListeners();
  }

  // ─── Login ─────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await AuthService.login(email: email, password: password);

    _isLoading = false;

    if (result['success']) {
      _user      = result['user'];
      _isLoggedIn = true;
      await ApiService.saveToken(result['token']);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'] ?? 'Login failed.';
      notifyListeners();
      return false;
    }
  }

  // ─── Register ──────────────────────────────────────────────

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await AuthService.register(
      name:                 name,
      email:                email,
      password:             password,
      passwordConfirmation: passwordConfirmation,
      role:                 role,
    );

    _isLoading = false;

    if (result['success']) {
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'] ?? 'Registration failed.';
      notifyListeners();
      return false;
    }
  }

  // ─── Logout ────────────────────────────────────────────────

  Future<void> logout() async {
    await AuthService.logout();
    await ApiService.deleteToken();
    _user       = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  // ─── Set User ──────────────────────────────────────────────

  void setUser(Map<String, dynamic> user) {
    _user = user;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}