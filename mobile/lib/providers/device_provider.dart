import 'package:flutter/foundation.dart';

import 'package:app_sentinel/models/device.dart';
import 'package:app_sentinel/services/api_service.dart';

class DeviceProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Device> _devices = [];
  bool _isLoading = false;
  String? _errorMessage;

  DeviceProvider({required this._apiService});

  List<Device> get devices => List.unmodifiable(_devices);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDevices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/devices');
      final data = _apiService.parseResponse(response);
      final list = _extractList(data);
      _devices = list
          .map((item) => Device.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      _errorMessage = 'Failed to load devices. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> setDevicePower(Device device, bool turnOn) async {
    try {
      await _apiService.post('/devices/${device.id}/${turnOn ? 'on' : 'off'}');
      final index = _devices.indexWhere((item) => item.id == device.id);
      if (index != -1) {
        _devices[index] = Device(
          id: device.id,
          name: device.name,
          type: device.type,
          status: turnOn ? 'ON' : 'OFF',
          location: device.location,
          lastChanged: DateTime.now(),
        );
      }
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to update device status.';
      notifyListeners();
      return false;
    }
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'] as List;
    if (data is Map && data['content'] is List) return data['content'] as List;
    return const [];
  }
}
