import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/api_exception.dart';
import '../services/auth_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;

  // --- Getters ---
  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;
  bool get isAdmin => _user?.isAdmin ?? false;

  // --- Auth Actions ---

  Future<void> checkAuthStatus() async {
    _setState(AuthState.loading);
    try {
      if (await _authService.isLoggedIn()) {
        _user = await _authService.getSavedUser();
        _setState(AuthState.authenticated);
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (_) {
      _setState(AuthState.unauthenticated);
    }
  }

  Future<bool> login(String email, String password) async {
    _setState(AuthState.loading);
    _errorMessage = null;

    try {
      final auth = await _authService.login(email, password);
      _user = auth.user;
      _setState(AuthState.authenticated);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setState(AuthState.error);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _setState(AuthState.unauthenticated);
  }
  // --- Helpers ---
  void _setState(AuthState s) {
    _state = s;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    _setState(AuthState.unauthenticated);
  }
}