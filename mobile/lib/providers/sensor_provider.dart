import 'package:flutter/foundation.dart';

import 'package:app_sentinel/models/sensor_log.dart';
import 'package:app_sentinel/services/api_service.dart';

class SensorProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<SensorLog> _sensors = [];
  final Map<int, List<SensorLog>> _historyBySensor = {};
  bool _isLoading = false;
  String? _errorMessage;

  SensorProvider({required this._apiService});

  List<SensorLog> get sensors => List.unmodifiable(_sensors);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<SensorLog> historyFor(int sensorId) =>
      List.unmodifiable(_historyBySensor[sensorId] ?? const []);

  Future<void> fetchSensors() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/sensors');
      final data = _apiService.parseResponse(response);
      final list = _extractList(data);
      _sensors = list
          .map((item) => SensorLog.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      _errorMessage = 'Failed to load sensors. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchSensorHistory(int sensorId) async {
    try {
      final response = await _apiService.get('/sensors/$sensorId/logs');
      final data = _apiService.parseResponse(response);
      final list = _extractList(data);
      _historyBySensor[sensorId] = list
          .map((item) => SensorLog.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Failed to load sensor history.';
      notifyListeners();
    }
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'] as List;
    if (data is Map && data['content'] is List) return data['content'] as List;
    return const [];
  }
}
