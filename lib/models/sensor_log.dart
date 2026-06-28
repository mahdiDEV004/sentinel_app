class SensorLog {
  final int id;
  final int? sensorId;
  final String? sensorName;
  final String? location;
  final double? temperature;
  final double? humidity;
  final bool flame;
  final bool waterLeak;
  final String? status; // ACTIVE, INACTIVE
  final DateTime timestamp;

  SensorLog({
    required this.id,
    this.sensorId,
    this.sensorName,
    this.location,
    this.temperature,
    this.humidity,
    required this.flame,
    required this.waterLeak,
    this.status,
    required this.timestamp,
  });

  factory SensorLog.fromJson(Map<String, dynamic> json) => SensorLog(
        id: json['id'] ?? 0,
        sensorId: json['sensorId'] as int?,
        sensorName: json['sensorName'] as String?,
        location: json['location'] as String?,
        temperature: (json['temperature'] as num?)?.toDouble(),
        humidity: (json['humidity'] as num?)?.toDouble(),
        flame: json['flame'] ?? false,
        waterLeak: json['waterLeak'] ?? false,
        status: json['status'] as String?,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'sensorId': sensorId,
        'sensorName': sensorName,
        'location': location,
        'temperature': temperature,
        'humidity': humidity,
        'flame': flame,
        'waterLeak': waterLeak,
        'status': status,
        'timestamp': timestamp.toIso8601String(),
      };

  @override
  String toString() =>
      'SensorLog(id: $id, sensorName: $sensorName, temp: $temperature, humidity: $humidity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensorLog &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
