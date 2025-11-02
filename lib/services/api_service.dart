import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../models/api_response.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late http.Client _client;
  String? _accessToken;

  void initialize() {
    _client = http.Client();
  }

  void setAccessToken(String token) {
    _accessToken = token;
  }

  void clearAccessToken() {
    _accessToken = null;
  }

  Map<String, String> get _headers {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }

    return headers;
  }

  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? queryParams,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      Uri uri = Uri.parse(endpoint);
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(Duration(milliseconds: EnvConfig.connectionTimeout));

      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      return ApiResponse.error('Tidak ada koneksi internet');
    } on HttpException {
      return ApiResponse.error('Error HTTP');
    } catch (e) {
      return ApiResponse.error('Terjadi kesalahan: ${e.toString()}');
    }
  }

  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse(endpoint),
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(milliseconds: EnvConfig.connectionTimeout));

      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      return ApiResponse.error('Tidak ada koneksi internet');
    } on HttpException {
      return ApiResponse.error('Error HTTP');
    } catch (e) {
      return ApiResponse.error('Terjadi kesalahan: ${e.toString()}');
    }
  }

  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _client
          .put(
            Uri.parse(endpoint),
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(milliseconds: EnvConfig.connectionTimeout));

      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      return ApiResponse.error('Tidak ada koneksi internet');
    } on HttpException {
      return ApiResponse.error('Error HTTP');
    } catch (e) {
      return ApiResponse.error('Terjadi kesalahan: ${e.toString()}');
    }
  }

  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _client
          .delete(Uri.parse(endpoint), headers: _headers)
          .timeout(Duration(milliseconds: EnvConfig.connectionTimeout));

      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      return ApiResponse.error('Tidak ada koneksi internet');
    } on HttpException {
      return ApiResponse.error('Error HTTP');
    } catch (e) {
      return ApiResponse.error('Terjadi kesalahan: ${e.toString()}');
    }
  }

  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic)? fromJson,
  ) {
    final statusCode = response.statusCode;
    final responseBody = response.body;

    try {
      final jsonData = jsonDecode(responseBody);

      if (statusCode >= 200 && statusCode < 300) {
        return ApiResponse.success(
          fromJson != null ? fromJson(jsonData['data'] ?? jsonData) : jsonData,
          message: jsonData['message'] ?? 'Success',
          statusCode: statusCode,
        );
      } else {
        return ApiResponse.error(
          jsonData['message'] ?? 'Terjadi kesalahan',
          statusCode: statusCode,
          errors: jsonData['errors'],
        );
      }
    } catch (e) {
      return ApiResponse.error(
        'Terjadi kesalahan parsing response',
        statusCode: statusCode,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
