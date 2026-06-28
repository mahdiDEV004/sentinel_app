
import 'package:flutter/foundation.dart';

import 'package:app_sentinel/models/user.dart';
import 'package:app_sentinel/services/storage_service.dart';
import 'package:app_sentinel/services/api_service.dart';

const String demoEmail = 'test@gmail.com';
const String demoPassword = '12345678';

class AuthProvider extends ChangeNotifier {
  final StorageService _storageService;
  final ApiService _apiService;

  User? _currentUser;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  AuthProvider({
    required this._storageService,
    required this._apiService,
  });

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  /// Authenticates the user with [email] and [password].
  ///
  /// On success the JWT token is persisted and [currentUser] is populated.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (email.trim().toLowerCase() == demoEmail && password == demoPassword) {
        await _storageService.saveToken('demo-token');
        _currentUser = User(
          id: 1,
          name: 'Demo Admin',
          email: demoEmail,
          role: 'Admin',
          department: 'Security Operations',
          status: 'ACTIVE',
        );
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      final response = await _apiService.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      final data = _apiService.parseResponse(response);

      final String token = data['token'] as String;
      await _storageService.saveToken(token);

      final Map<String, dynamic> userJson =
          data.containsKey('user')
              ? Map<String, dynamic>.from(data['user'] as Map)
              : data;

      _currentUser = User.fromJson(userJson);
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      _isAuthenticated = false;
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Auto-login
  // ---------------------------------------------------------------------------

  /// Attempts to restore a previous session by validating the stored token.
  Future<bool> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _storageService.getToken();
      if (token == null || token.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (token == 'demo-token') {
        _currentUser = User(
          id: 1,
          name: 'Demo Admin',
          email: demoEmail,
          role: 'Admin',
          department: 'Security Operations',
          status: 'ACTIVE',
        );
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // Validate token by calling the "me" endpoint.
      final response = await _apiService.get('/auth/me');
      final data = _apiService.parseResponse(response);

      final Map<String, dynamic> userJson =
          data.containsKey('user')
              ? Map<String, dynamic>.from(data['user'] as Map)
              : data;

      _currentUser = User.fromJson(userJson);
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Token invalid or network error – clear everything.
      await _storageService.deleteToken();
      _currentUser = null;
      _isAuthenticated = false;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Logout
  // ---------------------------------------------------------------------------

  /// Signs the user out by clearing persisted credentials and resetting state.
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _storageService.deleteToken();
    } catch (_) {
      // Best-effort – we still want to clear local state.
    }

    _currentUser = null;
    _isAuthenticated = false;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Clears any existing error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Converts an exception into a user-friendly message.
  String _friendlyError(Object error) {
    final msg = error.toString();
    if (msg.contains('AuthenticationException')) {
      return 'Invalid email or password.';
    }
    if (msg.contains('SocketException') || msg.contains('ClientException')) {
      return 'Unable to reach the server. Please check your connection.';
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
