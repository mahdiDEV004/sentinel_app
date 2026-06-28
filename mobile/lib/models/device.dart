class Device {
  final int id;
  final String name;
  final String type; // SERVO, RELAY, BUZZER, LIGHT
  final String status; // ON, OFF
  final String? location;
  final DateTime? lastChanged;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.location,
    this.lastChanged,
  });

  factory Device.fromJson(Map<String, dynamic> json) => Device(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        type: json['type'] ?? '',
        status: json['status'] ?? 'OFF',
        location: json['location'] as String?,
        lastChanged: json['lastChanged'] != null
            ? DateTime.parse(json['lastChanged'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'status': status,
        'location': location,
        'lastChanged': lastChanged?.toIso8601String(),
      };

  bool get isOn => status == 'ON';

  @override
  String toString() =>
      'Device(id: $id, name: $name, type: $type, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
