import 'package:flutter/foundation.dart';

import 'package:app_sentinel/models/zone.dart';

class ZoneProvider extends ChangeNotifier {
  ZoneProvider() {
    _loadDefaultZones();
  }

  Zone? _selectedZone;
  List<Zone> _zoneHierarchy = [];
  List<Zone> _allZones = [];
  bool _isLoading = false;
  String? _errorMessage;

  Zone? get selectedZone => _selectedZone;
  List<Zone> get zoneHierarchy => _zoneHierarchy;
  List<Zone> get allZones => _allZones;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void selectZone(Zone zone) {
    _selectedZone = zone;
    notifyListeners();
  }

  Future<void> loadZoneHierarchy() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      _zoneHierarchy = _buildDefaultHierarchy();
      _allZones = _flattenZones(_zoneHierarchy);
      if (_selectedZone == null && _allZones.isNotEmpty) {
        _selectedZone = _allZones.first;
      }
    } catch (_) {
      _errorMessage = 'Unable to load zones right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Zone> getChildZones(String? parentZoneId) {
    if (parentZoneId == null) {
      return _zoneHierarchy;
    }
    return _allZones.where((zone) => zone.parentZoneId == parentZoneId).toList();
  }

  List<Zone> _buildDefaultHierarchy() {
    final buildingA = Zone(
      id: 'zone-building-a',
      name: 'Building A',
      description: 'Main office building',
      type: 'BUILDING',
      childZoneIds: ['zone-floor-1', 'zone-floor-2'],
      nodeIds: ['node-101', 'node-102'],
      nodeCount: 2,
      occupancyCount: 3,
      children: [
        Zone(
          id: 'zone-floor-1',
          name: 'Floor 1',
          description: 'North wing',
          type: 'FLOOR',
          parentZoneId: 'zone-building-a',
          childZoneIds: ['zone-room-101', 'zone-room-102', 'zone-room-103'],
          nodeIds: ['node-101'],
          nodeCount: 1,
          occupancyCount: 2,
          children: [
            Zone(
              id: 'zone-room-101',
              name: 'Room 101',
              description: 'Conference room',
              type: 'ROOM',
              parentZoneId: 'zone-floor-1',
              childZoneIds: [],
              nodeIds: ['node-101'],
              nodeCount: 1,
              occupancyCount: 2,
            ),
            Zone(
              id: 'zone-room-102',
              name: 'Room 102',
              description: 'Server room',
              type: 'ROOM',
              parentZoneId: 'zone-floor-1',
              childZoneIds: [],
              nodeIds: ['node-102'],
              nodeCount: 1,
              occupancyCount: 0,
            ),
            Zone(
              id: 'zone-room-103',
              name: 'Room 103',
              description: 'Lobby',
              type: 'ROOM',
              parentZoneId: 'zone-floor-1',
              childZoneIds: [],
              nodeIds: [],
              nodeCount: 0,
              occupancyCount: 1,
            ),
          ],
        ),
        Zone(
          id: 'zone-floor-2',
          name: 'Floor 2',
          description: 'South wing',
          type: 'FLOOR',
          parentZoneId: 'zone-building-a',
          childZoneIds: ['zone-room-201', 'zone-room-202'],
          nodeIds: ['node-103'],
          nodeCount: 1,
          occupancyCount: 1,
          children: [
            Zone(
              id: 'zone-room-201',
              name: 'Room 201',
              description: 'Operations',
              type: 'ROOM',
              parentZoneId: 'zone-floor-2',
              childZoneIds: [],
              nodeIds: ['node-103'],
              nodeCount: 1,
              occupancyCount: 1,
            ),
            Zone(
              id: 'zone-room-202',
              name: 'Room 202',
              description: 'Lab',
              type: 'ROOM',
              parentZoneId: 'zone-floor-2',
              childZoneIds: [],
              nodeIds: [],
              nodeCount: 0,
              occupancyCount: 0,
            ),
          ],
        ),
      ],
    );

    final buildingB = Zone(
      id: 'zone-building-b',
      name: 'Building B',
      description: 'Warehouse annex',
      type: 'BUILDING',
      childZoneIds: ['zone-floor-b1'],
      nodeIds: [],
      nodeCount: 0,
      occupancyCount: 0,
      children: [
        Zone(
          id: 'zone-floor-b1',
          name: 'Floor 1',
          description: 'Logistics',
          type: 'FLOOR',
          parentZoneId: 'zone-building-b',
          childZoneIds: ['zone-room-b101'],
          nodeIds: [],
          nodeCount: 0,
          occupancyCount: 0,
          children: [
            Zone(
              id: 'zone-room-b101',
              name: 'Room B101',
              description: 'Storage room',
              type: 'ROOM',
              parentZoneId: 'zone-floor-b1',
              childZoneIds: [],
              nodeIds: [],
              nodeCount: 0,
              occupancyCount: 0,
            ),
          ],
        ),
      ],
    );

    return [buildingA, buildingB];
  }

  List<Zone> _flattenZones(List<Zone> zones) {
    final flattened = <Zone>[];
    for (final zone in zones) {
      flattened.add(zone);
      if (zone.children.isNotEmpty) {
        flattened.addAll(_flattenZones(zone.children));
      }
    }
    return flattened;
  }

  void _loadDefaultZones() {
    loadZoneHierarchy();
  }
}
