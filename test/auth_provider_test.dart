import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:app_sentinel/models/user.dart';
import 'package:app_sentinel/providers/auth_provider.dart';
import 'package:app_sentinel/services/api_service.dart';
import 'package:app_sentinel/services/storage_service.dart';

class FakeStorageService extends StorageService {
  String? _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> deleteToken() async {
    _token = null;
  }

  @override
  Future<String> getBaseUrl() async => 'http://localhost';
}

class ThrowingApiService extends ApiService {
  ThrowingApiService(super.storageService);

  @override
  Future<http.Response> post(String path, {Map<String, dynamic>? body}) async {
    throw const SocketException('offline');
  }
}

void main() {
  test('login accepts the demo credentials offline', () async {
    final storageService = FakeStorageService();
    final authProvider = AuthProvider(
      storageService: storageService,
      apiService: ThrowingApiService(storageService),
    );

    final success = await authProvider.login('test@gmail.com', '12345678');

    expect(success, isTrue);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.currentUser, isA<User>());
    expect(authProvider.currentUser?.email, 'test@gmail.com');
  });
}
