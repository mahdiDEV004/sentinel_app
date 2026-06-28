class Zone {
  Zone({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.parentZoneId,
    List<String>? childZoneIds,
    List<String>? nodeIds,
    DateTime? createdAt,
    this.children = const [],
    this.nodeCount = 0,
    this.occupancyCount = 0,
  })  : childZoneIds = childZoneIds ?? const <String>[],
        nodeIds = nodeIds ?? const <String>[],
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final String name;
  final String description;
  final String type;
  final String? parentZoneId;
  final List<String> childZoneIds;
  final List<String> nodeIds;
  final DateTime createdAt;
  final List<Zone> children;
  final int nodeCount;
  final int occupancyCount;

  factory Zone.fromJson(Map<String, dynamic> json) {
    final children = (json['children'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(Zone.fromJson)
            .toList() ??
        <Zone>[];

    return Zone(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed Zone',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? 'AREA',
      parentZoneId: json['parentZoneId']?.toString(),
      childZoneIds: (json['childZoneIds'] as List<dynamic>?)
              ?.map((value) => value.toString())
              .toList() ??
          <String>[],
      nodeIds: (json['nodeIds'] as List<dynamic>?)
              ?.map((value) => value.toString())
              .toList() ??
          <String>[],
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      children: children,
      nodeCount: int.tryParse(json['nodeCount']?.toString() ?? '') ?? children.fold<int>(0, (sum, child) => sum + child.nodeCount),
      occupancyCount: int.tryParse(json['occupancyCount']?.toString() ?? '') ?? 0,
    );
  }

  bool get isLeaf => childZoneIds.isEmpty && children.isEmpty;
}
