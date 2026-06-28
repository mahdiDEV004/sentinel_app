
import 'package:flutter/foundation.dart';

import 'package:app_sentinel/models/sensor_log.dart';
import 'package:app_sentinel/services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _apiService;

  int _activeAlertCount = 0;
  SensorLog? _latestSensorData;
  int _employeesInFacility = 0;
  bool _isOnline = false;
  bool _isLoading = false;
  String? _errorMessage;

  DashboardProvider({required this._apiService});

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  int get activeAlertCount => _activeAlertCount;
  SensorLog? get latestSensorData => _latestSensorData;
  int get employeesInFacility => _employeesInFacility;
  bool get isOnline => _isOnline;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ---------------------------------------------------------------------------
  // Fetch dashboard data
  // ---------------------------------------------------------------------------

  /// Fetches all dashboard metrics in parallel.
  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.get('/alerts?resolved=false'),
        _apiService.get('/sensors/latest'),
        _apiService.get('/access/logs'),
      ]);

      // --- Active alert count ---
      final alertData = _apiService.parseResponse(results[0]);
      if (alertData is List) {
        _activeAlertCount = alertData.length;
      } else if (alertData is Map && alertData.containsKey('data')) {
        _activeAlertCount = (alertData['data'] as List).length;
      } else if (alertData is Map && alertData.containsKey('count')) {
        _activeAlertCount = alertData['count'] as int;
      } else {
        _activeAlertCount = 0;
      }

      // --- Latest sensor data ---
      final sensorData = _apiService.parseResponse(results[1]);
      if (sensorData is Map<String, dynamic>) {
        final Map<String, dynamic> sensorJson =
            sensorData.containsKey('data')
                ? Map<String, dynamic>.from(sensorData['data'] as Map)
                : sensorData;
        _latestSensorData = SensorLog.fromJson(sensorJson);
      } else if (sensorData is List && sensorData.isNotEmpty) {
        _latestSensorData = SensorLog.fromJson(
          Map<String, dynamic>.from(sensorData.first as Map),
        );
      }

      // --- Employees in facility (unique today) ---
      final accessData = _apiService.parseResponse(results[2]);
      final List<dynamic> accessList;
      if (accessData is List) {
        accessList = accessData;
      } else if (accessData is Map && accessData.containsKey('data')) {
        accessList = accessData['data'] as List;
      } else {
        accessList = [];
      }

      // Count unique employee IDs from today's "GRANTED" entries.
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final uniqueEmployees = <String>{};

      for (final entry in accessList) {
        final map = Map<String, dynamic>.from(entry as Map);
        final status = (map['status'] ?? '').toString().toUpperCase();
        if (status == 'GRANTED' || status == 'ENTRY') {
          final timestamp = DateTime.tryParse(map['timestamp']?.toString() ?? '');
          if (timestamp != null && timestamp.isAfter(todayStart)) {
            final empId = (map['employeeId'] ?? map['employee_id'] ?? '').toString();
            if (empId.isNotEmpty) {
              uniqueEmployees.add(empId);
            }
          }
        }
      }
      _employeesInFacility = uniqueEmployees.length;

      _isOnline = true;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isOnline = false;
      _errorMessage = 'Failed to load dashboard data. Please try again.';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Convenience alias for [fetchDashboardData].
  Future<void> refresh() => fetchDashboardData();
}
