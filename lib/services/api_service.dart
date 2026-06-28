import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:app_sentinel/services/storage_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class AuthenticationException extends ApiException {
  const AuthenticationException(super.message, {super.statusCode});
}

class ApiService {
  final StorageService _storageService;
  final http.Client _client;
  final Duration _timeout;

  ApiService(
    this._storageService, {
    http.Client? client,
    this._timeout = const Duration(seconds: 30),
  })  : _client = client ?? http.Client();

  Future<http.Response> get(String path) => _send('GET', path);

  Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('POST', path, body: body);

  Future<http.Response> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PUT', path, body: body);

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = await _buildUri(path);
    final token = await _storageService.getToken();
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    Future<http.Response> request;
    switch (method) {
      case 'GET':
        request = _client.get(uri, headers: headers);
      case 'POST':
        request = _client.post(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'PUT':
        request = _client.put(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      default:
        throw ApiException('Unsupported HTTP method: $method');
    }

    return request.timeout(_timeout);
  }

  Future<Uri> _buildUri(String path) async {
    final baseUrl = await _storageService.getBaseUrl();
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  dynamic parseResponse(http.Response response) {
    final body = response.body.trim();
    final dynamic decoded = body.isEmpty ? <String, dynamic>{} : jsonDecode(body);

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw AuthenticationException(
        _extractMessage(decoded, fallback: 'Your session has expired.'),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractMessage(decoded, fallback: 'The server returned an error.'),
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }

  String _extractMessage(dynamic decoded, {required String fallback}) {
    if (decoded is Map<String, dynamic>) {
      final value = decoded['message'] ?? decoded['error'];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }
}
