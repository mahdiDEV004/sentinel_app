import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/models/zone.dart';
import 'package:app_sentinel/providers/zone_provider.dart';
import 'package:app_sentinel/theme/app_theme.dart';

class ZoneSelectorScreen extends StatefulWidget {
  const ZoneSelectorScreen({super.key});

  @override
  State<ZoneSelectorScreen> createState() => _ZoneSelectorScreenState();
}

class _ZoneSelectorScreenState extends State<ZoneSelectorScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ZoneProvider>().loadZoneHierarchy();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Zone'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ZoneProvider>().loadZoneHierarchy(),
          ),
        ],
      ),
      body: Consumer<ZoneProvider>(
        builder: (context, provider, _) {
          final filteredZones = _filterZones(provider.zoneHierarchy, _query);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search zones',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: SentinelColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              if (provider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                )
              else if (provider.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(provider.errorMessage!),
                )
              else
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      if (provider.selectedZone != null)
                        _SelectedZoneBanner(zone: provider.selectedZone!),
                      const SizedBox(height: 12),
                      for (final zone in filteredZones) ...[
                        _ZoneTreeTile(zone: zone, depth: 0),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<Zone> _filterZones(List<Zone> zones, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return zones;

    return zones.where((zone) => zone.name.toLowerCase().contains(normalizedQuery)).toList();
  }
}

class _SelectedZoneBanner extends StatelessWidget {
  final Zone zone;

  const _SelectedZoneBanner({required this.zone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.cyanAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selected zone', style: Theme.of(context).textTheme.labelMedium),
                Text(zone.name, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneTreeTile extends StatelessWidget {
  final Zone zone;
  final int depth;

  const _ZoneTreeTile({required this.zone, required this.depth});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ZoneProvider>();
    final isSelected = provider.selectedZone?.id == zone.id;

    final leading = switch (zone.type) {
      'BUILDING' => Icons.business,
      'FLOOR' => Icons.layers,
      'ROOM' => Icons.meeting_room,
      _ => Icons.location_on,
    };

    return Column(
      children: [
        InkWell(
          onTap: () => provider.selectZone(zone),
          child: Container(
            padding: EdgeInsets.fromLTRB(12 + depth * 16.0, 12, 12, 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.cyan.withValues(alpha: 0.16) : SentinelColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? Colors.cyanAccent : Colors.white10),
            ),
            child: Row(
              children: [
                Icon(leading, color: isSelected ? Colors.cyanAccent : Colors.white70),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(zone.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (zone.description.isNotEmpty)
                        Text(zone.description, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (zone.nodeCount > 0)
                      Text('${zone.nodeCount} nodes', style: Theme.of(context).textTheme.bodySmall),
                    if (zone.occupancyCount > 0)
                      Text('${zone.occupancyCount} people', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final child in zone.children) ...[
          _ZoneTreeTile(zone: child, depth: depth + 1),
        ],
      ],
    );
  }
}
