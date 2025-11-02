import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  ProductModel? _productDetail;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  String? _errorMessage;

  int _currentPage = 1;
  int _limit = 6;
  int _total = 0;
  bool _hasMore = true;

  String _searchQuery = '';
  String? _selectedCategory;
  String? _sortField;
  String? _sortOrder;

  List<ProductModel> get products => _products;
  ProductModel? get productDetail => _productDetail;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get sortField => _sortField;
  String? get sortOrder => _sortOrder;

  int get activeFilterCount {
    int count = 0;
    if (_sortField != null) count++;
    if (_searchQuery.isNotEmpty) count++;
    return count;
  }

  bool shouldLoadMore(double currentPosition, double maxScrollExtent) {
    if (!hasMore || isLoadingMore) return false;
    return currentPosition >= maxScrollExtent * 0.8 && maxScrollExtent > 0;
  }

  Future<void> initializeProducts() async {
    if (_isLoading) return;

    _setLoading(true);
    _clearError();

    try {
      _currentPage = 1;
      _limit = 6;
      _hasMore = true;

      final response = await _productService.getProducts(
        page: _currentPage,
        limit: _limit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      if (response.success && response.data != null) {
        _products = response.data!.data;
        _total = response.data!.metadata.total;
        _hasMore = _products.length < _total;
        _clearError();
      } else {
        _setError(response.message);
        _products = [];
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _products = [];
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final nextLimit = _limit + 10;

      final response = await _productService.getProducts(
        page: nextPage,
        limit: nextLimit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory,
        sort: _buildSortString(),
      );

      if (response.success && response.data != null) {
        final newProducts = response.data!.data;
        _products.addAll(newProducts);
        _total = response.data!.metadata.total;
        _hasMore = _products.length < _total;
        _currentPage = nextPage;
        _limit = nextLimit;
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

  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    await initializeProducts();
  }

  Future<void> refreshProducts() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      _currentPage = 1;
      _limit = 6;
      _hasMore = true;

      final response = await _productService.getProducts(
        page: _currentPage,
        limit: _limit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory,
        sort: _buildSortString(),
      );

      if (response.success && response.data != null) {
        _products = response.data!.data;
        _total = response.data!.metadata.total;
        _hasMore = _products.length < _total;
        _clearError();
      } else {
        _setError(response.message);
        _products = [];
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _products = [];
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> getProductsWithFilters({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? sortField,
    String? sortOrder,
  }) async {
    _setLoading(true);
    _clearError();

    if (search != null) _searchQuery = search;
    if (category != null) _selectedCategory = category;
    if (sortField != null) _sortField = sortField;
    if (sortOrder != null) _sortOrder = sortOrder;

    try {
      final response = await _productService.getProducts(
        page: page,
        limit: limit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory,
        sort: _buildSortString(),
      );

      if (response.success && response.data != null) {
        _products = response.data!.data;
        _total = response.data!.metadata.total;
        _hasMore = _products.length < _total;
        _currentPage = page;
        _limit = limit;
        _clearError();
      } else {
        _setError(response.message);
        _products = [];
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _products = [];
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMoreProductsWithFilters() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;

      final response = await _productService.getProducts(
        page: nextPage,
        limit: _limit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory,
        sort: _buildSortString(),
      );

      if (response.success && response.data != null) {
        final newProducts = response.data!.data;
        _products.addAll(newProducts);
        _total = response.data!.metadata.total;
        _hasMore = _products.length < _total;
        _currentPage = nextPage;
        _clearError();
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

  Future<void> refreshProductsWithFilters() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      final response = await _productService.getProducts(
        page: 1,
        limit: _limit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory,
        sort: _buildSortString(),
      );

      if (response.success && response.data != null) {
        _products = response.data!.data;
        _total = response.data!.metadata.total;
        _hasMore = _products.length < _total;
        _currentPage = 1;
        _clearError();
      } else {
        _setError(response.message);
        _products = [];
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _products = [];
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> getProductById(String id) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _productService.getProductById(id);

      if (response.success && response.data != null) {
        _productDetail = response.data;
        _clearError();
      } else {
        _setError(response.message);
        _productDetail = null;
      }
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
      _productDetail = null;
    } finally {
      _setLoading(false);
    }
  }

  void setSort(String? field, String? order) {
    _sortField = field;
    _sortOrder = order;
    if (_sortField == null) {
      _sortOrder = null;
    } else {
      _sortOrder = _sortOrder ?? 'asc';
    }
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOrder(String order) {
    _sortOrder = order;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _sortField = null;
    _sortOrder = null;
    notifyListeners();
  }

  String? _buildSortString() {
    if (_sortField == null || _sortOrder == null) return null;
    return '$_sortField:$_sortOrder';
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    required String category,
    required String description,
    required int price,
    required int stock,
    required String stockUnit,
    bool isActive = true,
    int lowStockThreshold = 0,
    String lowStockUnit = 'pcs',
    List<String>? imageUrl,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _productService.updateProduct(
        id,
        name: name,
        category: category,
        description: description,
        price: price,
        stock: stock,
        stockUnit: stockUnit,
        isActive: isActive,
        lowStockThreshold: lowStockThreshold,
        lowStockUnit: lowStockUnit,
        imageUrl: imageUrl,
      );

      if (response.success && response.data != null) {
        final updatedProduct = response.data!;
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = updatedProduct;
        }
        if (_productDetail?.id == id) {
          _productDetail = updatedProduct;
        }
        _clearError();
        return;
      }

      _setError(response.message);
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createProduct({
    required String name,
    required String category,
    required String description,
    required int price,
    required int stock,
    required String stockUnit,
    bool isActive = true,
    int lowStockThreshold = 0,
    String lowStockUnit = 'pcs',
    List<String>? imageUrl,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _productService.createProduct(
        name: name,
        category: category,
        description: description,
        price: price,
        stock: stock,
        stockUnit: stockUnit,
        isActive: isActive,
        lowStockThreshold: lowStockThreshold,
        lowStockUnit: lowStockUnit,
        imageUrl: imageUrl,
      );

      if (response.success && response.data != null) {
        _clearError();
        return;
      }

      _setError(response.message);
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProductStatus(String id, bool isActive) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _productService.updateProductStatus(
        id,
        isActive: isActive,
      );

      if (response.success && response.data != null) {
        final updatedProduct = response.data!;
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = updatedProduct;
        }
        if (_productDetail?.id == id) {
          _productDetail = updatedProduct;
        }
        _clearError();

        await getProductsWithFilters(
          page: _currentPage,
          limit: _limit,
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          category: _selectedCategory,
          sortField: _sortField,
          sortOrder: _sortOrder,
        );
        return;
      }

      _setError(response.message);
    } catch (e) {
      _setError('Terjadi kesalahan: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      _products.removeWhere((p) => p.id == id);
      notifyListeners();

      await _productService.deleteProduct(id);
    } catch (e) {
      await getProductsWithFilters(
        page: _currentPage,
        limit: _limit,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory,
        sortField: _sortField,
        sortOrder: _sortOrder,
      );
      _setError('Gagal menghapus produk: ${e.toString()}');
    }
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
