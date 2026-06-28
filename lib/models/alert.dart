class Alert {
  final int id;
  final String type; // FIRE, WATER_LEAK, TEMP_ANOMALY
  final String severity; // HIGH, MEDIUM, LOW
  final String message;
  final String? nodeId;
  final String? location;
  final DateTime timestamp;
  final bool resolved;

  Alert({
    required this.id,
    required this.type,
    required this.severity,
    required this.message,
    this.nodeId,
    this.location,
    required this.timestamp,
    required this.resolved,
  });

  factory Alert.fromJson(Map<String, dynamic> json) => Alert(
        id: json['id'] ?? 0,
        type: json['type'] ?? '',
        severity: json['severity'] ?? 'LOW',
        message: json['message'] ?? '',
        nodeId: json['nodeId'],
        location: json['location'],
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
        resolved: json['resolved'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'severity': severity,
        'message': message,
        'nodeId': nodeId,
        'location': location,
        'timestamp': timestamp.toIso8601String(),
        'resolved': resolved,
      };

  @override
  String toString() =>
      'Alert(id: $id, type: $type, severity: $severity, resolved: $resolved)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Alert && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
