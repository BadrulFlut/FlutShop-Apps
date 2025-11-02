import 'dart:convert';

class AuthModel {
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;
  final String tokenType;

  AuthModel({
    required this.accessToken,
    this.refreshToken,
    required this.expiresAt,
    this.tokenType = 'Bearer',
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final token = json['access_token'] as String? ?? '';
    DateTime expiresAt = DateTime.now().add(const Duration(hours: 24));

    if (token.isNotEmpty) {
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = parts[1];
          String normalized = payload.replaceAll('-', '+').replaceAll('_', '/');
          switch (normalized.length % 4) {
            case 1:
              normalized += '==';
              break;
            case 2:
              normalized += '=';
              break;
            case 3:
              normalized += '=';
              break;
          }
          final decoded = utf8.decode(base64Decode(normalized));
          final payloadMap = jsonDecode(decoded);
          if (payloadMap['exp'] != null) {
            expiresAt = DateTime.fromMillisecondsSinceEpoch(
              (payloadMap['exp'] as int) * 1000,
            );
          }
        }
      } catch (e) {
        expiresAt = DateTime.now().add(const Duration(hours: 24));
      }
    }

    return AuthModel(
      accessToken: token,
      refreshToken: json['refresh_token'],
      expiresAt: expiresAt,
      tokenType: json['token_type'] ?? 'bearer',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at': expiresAt.toIso8601String(),
      'token_type': tokenType,
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
