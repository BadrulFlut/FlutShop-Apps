import 'package:flutter/material.dart';

class AppProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  int _currentBottomNavIndex = 0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentBottomNavIndex => _currentBottomNavIndex;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setBottomNavIndex(int index) {
    _currentBottomNavIndex = index;
    notifyListeners();
  }

  void reset() {
    _isLoading = false;
    _errorMessage = null;
    _currentBottomNavIndex = 0;
    notifyListeners();
  }
}
