import '../config/env_config.dart';
import '../models/product_model.dart';
import '../models/api_response.dart';
import 'api_service.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  final ApiService _apiService = ApiService();

  Future<ApiResponse<ProductListResponse>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? category,
    bool? status,
    String? sort,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }

    if (status != null) {
      queryParams['status'] = status.toString();
    }

    if (sort != null && sort.isNotEmpty) {
      queryParams['sort'] = sort;
    }

    final response = await _apiService.get<Map<String, dynamic>>(
      EnvConfig.productsEndpoint,
      queryParams: queryParams,
    );

    if (response.success && response.data != null) {
      final data = ProductListResponse.fromJson(response.data!);
      return ApiResponse.success(data, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<ProductModel>> getProductById(String id) async {
    final response = await _apiService.get<Map<String, dynamic>>(
      EnvConfig.productEndpoint(id),
    );

    if (response.success && response.data != null) {
      final product = ProductModel.fromJson(response.data!);
      return ApiResponse.success(product, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<ProductModel>> createProduct({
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
    final body = <String, dynamic>{
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'stock': stock,
      'stock_unit': stockUnit,
      'is_active': isActive,
      'low_stock_threshold': lowStockThreshold,
      'low_stock_unit': lowStockUnit,
    };

    if (imageUrl != null && imageUrl.isNotEmpty) {
      body['image_url'] = imageUrl;
    }

    final response = await _apiService.post<Map<String, dynamic>>(
      EnvConfig.productsEndpoint,
      body: body,
    );

    if (response.success && response.data != null) {
      final product = ProductModel.fromJson(response.data!);
      return ApiResponse.success(product, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<ProductModel>> updateProduct(
    String id, {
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
    final body = <String, dynamic>{
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'stock': stock,
      'stock_unit': stockUnit,
      'is_active': isActive,
      'low_stock_threshold': lowStockThreshold,
      'low_stock_unit': lowStockUnit,
    };

    if (imageUrl != null && imageUrl.isNotEmpty) {
      body['image_url'] = imageUrl;
    }

    final response = await _apiService.put<Map<String, dynamic>>(
      EnvConfig.productEndpoint(id),
      body: body,
    );

    if (response.success && response.data != null) {
      final product = ProductModel.fromJson(response.data!);
      return ApiResponse.success(product, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<ProductModel>> updateProductStatus(
    String id, {
    required bool isActive,
  }) async {
    final response = await _apiService.put<Map<String, dynamic>>(
      EnvConfig.productEndpoint(id),
      body: {'is_active': isActive},
    );

    if (response.success && response.data != null) {
      final product = ProductModel.fromJson(response.data!);
      return ApiResponse.success(product, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<Map<String, dynamic>>> deleteProduct(String id) async {
    final response = await _apiService.delete<Map<String, dynamic>>(
      EnvConfig.productEndpoint(id),
    );

    if (response.success) {
      return ApiResponse.success(
        response.data ?? {},
        message: response.message,
      );
    }

    return ApiResponse.error(response.message);
  }
}
