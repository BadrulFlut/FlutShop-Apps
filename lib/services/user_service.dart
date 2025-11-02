import '../config/env_config.dart';
import '../models/api_response.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class UserListResponse {
  final List<UserModel> data;
  final UserMetadata metadata;

  UserListResponse({required this.data, required this.metadata});

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    return UserListResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => UserModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      metadata: UserMetadata.fromJson(json['metadata'] ?? {}),
    );
  }
}

class UserMetadata {
  final int page;
  final int limit;
  final int total;
  final String? sort;

  UserMetadata({
    required this.page,
    required this.limit,
    required this.total,
    this.sort,
  });

  factory UserMetadata.fromJson(Map<String, dynamic> json) {
    return UserMetadata(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      sort: json['sort'],
    );
  }
}

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final ApiService _apiService = ApiService();

  Future<ApiResponse<UserListResponse>> getUsers({
    int page = 1,
    int limit = 10,
    String? search,
    String? status,
    String? sort,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }
    if (sort != null && sort.isNotEmpty) {
      queryParams['sort'] = sort;
    }

    final response = await _apiService.get<Map<String, dynamic>>(
      EnvConfig.usersEndpoint,
      queryParams: queryParams,
    );

    if (response.success && response.data != null) {
      final data = UserListResponse.fromJson(response.data!);
      return ApiResponse.success(data, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<UserModel>> getUserById(String id) async {
    final response = await _apiService.get<Map<String, dynamic>>(
      EnvConfig.userEndpoint(id),
    );

    if (response.success && response.data != null) {
      final user = UserModel.fromJson(response.data!);
      return ApiResponse.success(user, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<UserModel>> updateUser({
    required String id,
    required String name,
    required int phone,
    required String email,
    required bool isActive,
    int? age,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'phone': phone,
      'email': email,
      'is_active': isActive,
    };

    if (age != null) {
      body['age'] = age;
    }

    final response = await _apiService.put<Map<String, dynamic>>(
      EnvConfig.userEndpoint(id),
      body: body,
    );

    if (response.success && response.data != null) {
      final user = UserModel.fromJson(response.data!);
      return ApiResponse.success(user, message: response.message);
    }

    return ApiResponse.error(response.message);
  }
}
