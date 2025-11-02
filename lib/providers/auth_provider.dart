import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/auth_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  AuthModel? _authData;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  AuthModel? get authData => _authData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null && _authData != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isSuperAdmin => _currentUser?.isSuperAdmin ?? false;
  bool get isUser => _currentUser?.isUser ?? false;
  bool get isAdminOrSuperAdmin => _currentUser?.isAdminOrSuperAdmin ?? false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _setLoading(true);

    try {
      final token = await _authService.getStoredToken();
      if (token != null && token.isNotEmpty) {
        _authData = AuthModel(
          accessToken: token,
          expiresAt: DateTime.now().add(const Duration(hours: 24)),
        );

        _authService.setTokenForApi(token);

        final userResponse = await _authService.getCurrentUser();
        if (userResponse.success && userResponse.data != null) {
          _currentUser = userResponse.data;
        } else {
          final storedUser = await _authService.getStoredUser();
          if (storedUser != null) {
            _currentUser = storedUser;
          }
        }
      }
    } catch (e) {
      _setError('Gagal menginisialisasi: ${e.toString()}');
    } finally {
      _isInitialized = true;
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      final loginResponse = await _authService.login(
        email: email,
        password: password,
      );

      if (!loginResponse.success || loginResponse.data == null) {
        _setError(loginResponse.message);
        return false;
      }

      _authData = loginResponse.data;

      final userResponse = await _authService.getCurrentUser();
      if (!userResponse.success || userResponse.data == null) {
        _setError('Gagal mengambil data profil');
        return false;
      }

      _currentUser = userResponse.data;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required int age,
    required int phone,
    bool isActive = true,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.register(
        email: email,
        password: password,
        name: name,
        age: age,
        phone: phone,
        isActive: isActive,
      );

      if (response.success) {
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);

    try {
      await _authService.logout();
      _currentUser = null;
      _authData = null;
      _clearError();
    } catch (e) {
      _setError('Gagal logout: ${e.toString()}');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    if (!isLoggedIn) return;

    _setLoading(true);

    try {
      final response = await _authService.getCurrentUser();
      if (response.success && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
      }
    } catch (e) {
      _setError('Gagal refresh user: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
