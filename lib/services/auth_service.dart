import '../config/env_config.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';
import '../models/api_response.dart';
import '../repositories/auth_repository.dart';
import 'api_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiService _apiService = ApiService();
  final AuthRepository _authRepository = AuthRepository();

  Future<ApiResponse<AuthModel>> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post<Map<String, dynamic>>(
      EnvConfig.loginEndpoint,
      body: {'email': email, 'password': password},
    );

    if (response.success && response.data != null) {
      final authData = AuthModel.fromJson(response.data!);
      await _authRepository.saveToken(authData.accessToken);
      _apiService.setAccessToken(authData.accessToken);
      return ApiResponse.success(authData, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<UserModel>> register({
    required String email,
    required String password,
    required String name,
    required int age,
    required int phone,
    bool isActive = true,
  }) async {
    final response = await _apiService.post<Map<String, dynamic>>(
      EnvConfig.registerEndpoint,
      body: {
        'email': email,
        'password': password,
        'name': name,
        'age': age,
        'phone': phone,
        'is_active': isActive,
      },
    );

    if (response.success && response.data != null) {
      final userData = UserModel.fromJson(response.data!);
      return ApiResponse.success(userData, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<ApiResponse<UserModel>> getCurrentUser() async {
    final response = await _apiService.get<Map<String, dynamic>>(
      EnvConfig.profileEndpoint,
    );

    if (response.success && response.data != null) {
      final userData = UserModel.fromJson(response.data!);
      await _authRepository.saveUser(userData);
      return ApiResponse.success(userData, message: response.message);
    }

    return ApiResponse.error(response.message);
  }

  Future<void> logout() async {
    await _authRepository.clearAuth();
    _apiService.clearAccessToken();
  }

  Future<bool> isLoggedIn() async {
    return await _authRepository.isLoggedIn();
  }

  Future<String?> getStoredToken() async {
    return await _authRepository.getToken();
  }

  Future<UserModel?> getStoredUser() async {
    return await _authRepository.getUser();
  }

  void setTokenForApi(String token) {
    _apiService.setAccessToken(token);
  }
}
