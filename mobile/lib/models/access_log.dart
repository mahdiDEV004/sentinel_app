class AccessLog {
  final int id;
  final String? employeeName;
  final int? employeeId;
  final String rfidUID;
  final String status; // GRANTED, DENIED
  final String? gateId;
  final DateTime timestamp;

  AccessLog({
    required this.id,
    this.employeeName,
    this.employeeId,
    required this.rfidUID,
    required this.status,
    this.gateId,
    required this.timestamp,
  });

  factory AccessLog.fromJson(Map<String, dynamic> json) => AccessLog(
        id: json['id'] ?? 0,
        employeeName: json['employeeName'] as String?,
        employeeId: json['employeeId'] as int?,
        rfidUID: json['rfidUID'] ?? '',
        status: json['status'] ?? 'DENIED',
        gateId: json['gateId'] as String?,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeName': employeeName,
        'employeeId': employeeId,
        'rfidUID': rfidUID,
        'status': status,
        'gateId': gateId,
        'timestamp': timestamp.toIso8601String(),
      };

  bool get isGranted => status == 'GRANTED';

  @override
  String toString() =>
      'AccessLog(id: $id, rfidUID: $rfidUID, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccessLog &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
