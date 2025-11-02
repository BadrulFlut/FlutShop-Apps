import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _allUsers = []; // Store all users from API
  UserModel? _userDetail;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  String? _errorMessage;

  int _currentPage = 1;
  int _limit = 10;
  int _total = 0;
  bool _hasMore = true;

  String _searchQuery = '';
  String? _selectedStatus;
  String? _sortField;
  String? _sortOrder;

  List<UserModel> get users => _filterAndSortUsers();
  UserModel? get userDetail => _userDetail;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  String? get selectedStatus => _selectedStatus;
  String? get sortField => _sortField;
  String? get sortOrder => _sortOrder;

  int get activeFilterCount {
    int count = 0;
    if (_selectedStatus != null) count++;
    if (_searchQuery.isNotEmpty) count++;
    if (_sortField != null) count++;
    return count;
  }

  bool shouldLoadMore(double currentPosition, double maxScrollExtent) {
    if (!hasMore || isLoadingMore) return false;
    return currentPosition >= maxScrollExtent * 0.8 && maxScrollExtent > 0;
  }

  List<UserModel> _filterAndSortUsers() {
    List<UserModel> filtered = List.from(_allUsers);

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((user) {
        return user.name.toLowerCase().contains(query) ||
            user.email.toLowerCase().contains(query) ||
            user.phone.toString().contains(query);
      }).toList();
    }

    if (_selectedStatus != null) {
      if (_selectedStatus == 'active') {
        filtered = filtered.where((user) => user.isActive).toList();
      } else if (_selectedStatus == 'inactive') {
        filtered = filtered.where((user) => !user.isActive).toList();
      }
    }

    // Sort
    if (_sortField != null && _sortOrder != null) {
      filtered.sort((a, b) {
        int comparison = 0;
        switch (_sortField) {
          case 'name':
            comparison = a.name.compareTo(b.name);
            break;
          case 'email':
            comparison = a.email.compareTo(b.email);
            break;
          case 'created_at':
            comparison = a.createdAt.compareTo(b.createdAt);
            break;
          default:
            return 0;
        }
        return _sortOrder == 'asc' ? comparison : -comparison;
      });
    }

    return filtered;
  }

  Future<void> getUsersWithFilters({
    int page = 1,
    int limit = 10,
    String? search,
    String? status,
    String? sortField,
    String? sortOrder,
  }) async {
    _setLoading(true);
    _clearError();

    // Store filter/sort preferences (for UI state)
    if (search != null) _searchQuery = search;
    if (status != null) _selectedStatus = status;
    if (sortField != null) _sortField = sortField;
    if (sortOrder != null) _sortOrder = sortOrder;

    try {
      // Fetch all users without filter/sort (backend doesn't support)
      final response = await _userService.getUsers(
        page: page,
        limit: limit,
        search: null, // Backend doesn't support search
        status: null, // Backend doesn't support status filter
        sort: null, // Backend doesn't support sort
      );

      if (response.success && response.data != null) {
        if (page == 1) {
          _allUsers = response.data!.data;
        } else {
          _allUsers.addAll(response.data!.data);
        }
        _total = response.data!.metadata.total;
        _hasMore = _allUsers.length < _total;
        _currentPage = page;
        _limit = limit;
        _clearError();
        notifyListeners();
      } else {
        _setError(response.message);
        _allUsers = [];
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _allUsers = [];
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMoreUsersWithFilters() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;

      // Fetch more users without filter/sort (backend doesn't support)
      final response = await _userService.getUsers(
        page: nextPage,
        limit: _limit,
        search: null,
        status: null,
        sort: null,
      );

      if (response.success && response.data != null) {
        final newUsers = response.data!.data;
        _allUsers.addAll(newUsers);
        _total = response.data!.metadata.total;
        _hasMore = _allUsers.length < _total;
        _currentPage = nextPage;
        _clearError();
        notifyListeners();
      } else {
        _setError(response.message);
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refreshUsersWithFilters() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      // Fetch all users without filter/sort (backend doesn't support)
      final response = await _userService.getUsers(
        page: 1,
        limit: _limit,
        search: null,
        status: null,
        sort: null,
      );

      if (response.success && response.data != null) {
        _allUsers = response.data!.data;
        _total = response.data!.metadata.total;
        _hasMore = _allUsers.length < _total;
        _currentPage = 1;
        _clearError();
        notifyListeners();
      } else {
        _setError(response.message);
        _allUsers = [];
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _allUsers = [];
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> getUserById(String id) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.getUserById(id);

      if (response.success && response.data != null) {
        _userDetail = response.data!;
        _clearError();
      } else {
        _setError(response.message);
        _userDetail = null;
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _userDetail = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateUser({
    required String id,
    required String name,
    required int phone,
    required String email,
    required bool isActive,
    int? age,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.updateUser(
        id: id,
        name: name,
        phone: phone,
        email: email,
        isActive: isActive,
        age: age,
      );

      if (response.success && response.data != null) {
        final updatedUser = response.data!;
        final index = _allUsers.indexWhere((u) => u.id == id);
        if (index != -1) {
          _allUsers[index] = updatedUser;
        }
        if (_userDetail?.id == id) {
          _userDetail = updatedUser;
        }
        _clearError();
        notifyListeners();
        return;
      }

      _setError(response.message);
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners(); // Trigger rebuild to show filtered results
  }

  void setStatus(String? status) {
    _selectedStatus = status;
    notifyListeners(); // Trigger rebuild to show filtered results
  }

  void setSort(String? field, String? order) {
    _sortField = field;
    _sortOrder = order;
    if (_sortField == null) {
      _sortOrder = null;
    } else {
      _sortOrder = _sortOrder ?? 'asc';
    }
    notifyListeners(); // Trigger rebuild to show sorted results
  }

  void setSortOrder(String order) {
    _sortOrder = order;
    notifyListeners(); // Trigger rebuild to show sorted results
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedStatus = null;
    _sortField = null;
    _sortOrder = null;
    notifyListeners(); // Trigger rebuild to show all results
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
}
