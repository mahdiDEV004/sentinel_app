import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const _tokenKey = 'sentinel_jwt_token';
  static const _baseUrlKey = 'sentinel_base_url';

  final FlutterSecureStorage _storage;

  StorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) => _storage.write(
        key: _tokenKey,
        value: token,
      );

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  String _getDefaultBaseUrl() {
    const envBaseUrl = String.fromEnvironment('SENTINEL_API_BASE_URL', defaultValue: '');
    if (envBaseUrl.trim().isNotEmpty) {
      return envBaseUrl.trim();
    }

    if (kIsWeb) {
      return 'http://localhost:8080/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }

    return 'http://127.0.0.1:8080/api';
  }

  Future<String> getBaseUrl() async {
    final stored = await _storage.read(key: _baseUrlKey);
    if (stored == null || stored.trim().isEmpty) {
      return _getDefaultBaseUrl();
    }
    return stored.trim();
  }

  Future<void> saveBaseUrl(String baseUrl) => _storage.write(
        key: _baseUrlKey,
        value: baseUrl.trim(),
      );
}
