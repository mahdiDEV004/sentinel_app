
import 'package:flutter/foundation.dart';

import 'package:app_sentinel/models/alert.dart';
import 'package:app_sentinel/services/api_service.dart';

class AlertProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Alert> _alerts = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _unreadCount = 0;
  bool _showActiveOnly = false;

  AlertProvider({required this._apiService});

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<Alert> get alerts => _showActiveOnly ? activeAlerts : List.unmodifiable(_alerts);
  List<Alert> get activeAlerts =>
      _alerts.where((a) => !a.resolved).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _unreadCount;
  bool get showActiveOnly => _showActiveOnly;

  // ---------------------------------------------------------------------------
  // Filter toggle
  // ---------------------------------------------------------------------------

  void toggleActiveOnly() {
    _showActiveOnly = !_showActiveOnly;
    notifyListeners();
  }

  void setShowActiveOnly(bool value) {
    if (_showActiveOnly != value) {
      _showActiveOnly = value;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Fetch alerts
  // ---------------------------------------------------------------------------

  /// Fetches all alerts from the API.
  Future<void> fetchAlerts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/alerts');
      final data = _apiService.parseResponse(response);

      final List<dynamic> list;
      if (data is List) {
        list = data;
      } else if (data is Map && data.containsKey('data')) {
        list = data['data'] as List;
      } else {
        list = [];
      }

      _alerts = list
          .map((e) => Alert.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load alerts. Please try again.';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches only unresolved alerts.
  Future<void> fetchActiveAlerts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/alerts?resolved=false');
      final data = _apiService.parseResponse(response);

      final List<dynamic> list;
      if (data is List) {
        list = data;
      } else if (data is Map && data.containsKey('data')) {
        list = data['data'] as List;
      } else {
        list = [];
      }

      _alerts = list
          .map((e) => Alert.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load active alerts. Please try again.';
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Resolve alert
  // ---------------------------------------------------------------------------

  /// Marks the alert with the given [id] as resolved on the server and updates
  /// the local list accordingly.
  Future<bool> resolveAlert(int id) async {
    try {
      final response = await _apiService.put('/alerts/$id/resolve');
      _apiService.parseResponse(response);

      // Update local state.
      final index = _alerts.indexWhere((a) => a.id == id);
      if (index != -1) {
        final old = _alerts[index];
        _alerts[index] = Alert(
          id: old.id,
          type: old.type,
          severity: old.severity,
          message: old.message,
          nodeId: old.nodeId,
          location: old.location,
          timestamp: old.timestamp,
          resolved: true,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to resolve alert. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Unread badge management
  // ---------------------------------------------------------------------------

  /// Call when a push notification arrives to bump the badge counter.
  void incrementUnread() {
    _unreadCount++;
    notifyListeners();
  }

  /// Call when the alerts screen is opened to clear the badge.
  void resetUnread() {
    if (_unreadCount != 0) {
      _unreadCount = 0;
      notifyListeners();
    }
  }
}
