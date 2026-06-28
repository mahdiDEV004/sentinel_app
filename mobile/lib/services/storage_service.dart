import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const _tokenKey = 'sentinel_jwt_token';
  static const _baseUrlKey = 'sentinel_base_url';
  static const _defaultBaseUrl = String.fromEnvironment(
    'SENTINEL_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api',
  );

  final FlutterSecureStorage _storage;

  StorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) => _storage.write(
        key: _tokenKey,
        value: token,
      );

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  Future<String> getBaseUrl() async {
    final stored = await _storage.read(key: _baseUrlKey);
    if (stored == null || stored.trim().isEmpty) {
      return _defaultBaseUrl;
    }
    return stored.trim();
  }

  Future<void> saveBaseUrl(String baseUrl) => _storage.write(
        key: _baseUrlKey,
        value: baseUrl.trim(),
      );
}
