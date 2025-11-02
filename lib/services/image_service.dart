import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/env_config.dart';
import '../models/api_response.dart';
import '../repositories/auth_repository.dart';

class ImageService {
  static final ImageService _instance = ImageService._internal();
  factory ImageService() => _instance;
  ImageService._internal();

  final AuthRepository _authRepository = AuthRepository();

  Future<ApiResponse<String>> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse(EnvConfig.uploadImageEndpoint);
      final request = http.MultipartRequest('POST', uri);

      final token = await _authRepository.getToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = 'application/json';

      final fileStream = http.ByteStream(imageFile.openRead());
      final fileLength = await imageFile.length();
      final multipartFile = http.MultipartFile(
        'image',
        fileStream,
        fileLength,
        filename: imageFile.path.split('/').last,
      );
      request.files.add(multipartFile);

      final streamedResponse = await request.send().timeout(
        Duration(milliseconds: EnvConfig.connectionTimeout),
      );

      final response = await http.Response.fromStream(streamedResponse);
      final responseBody = response.body;

      try {
        final jsonData = jsonDecode(responseBody);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final imageUrl = jsonData['image_url'] as String? ?? '';
          return ApiResponse.success(
            imageUrl,
            message: jsonData['message'] ?? 'Gambar berhasil diupload',
          );
        } else {
          return ApiResponse.error(
            jsonData['message'] ?? 'Gagal mengupload gambar',
            statusCode: response.statusCode,
          );
        }
      } catch (e) {
        return ApiResponse.error(
          'Terjadi kesalahan parsing response',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error('Terjadi kesalahan: ${e.toString()}');
    }
  }
}
