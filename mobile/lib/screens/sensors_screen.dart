import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/models/sensor_log.dart';
import 'package:app_sentinel/providers/sensor_provider.dart';
import 'package:app_sentinel/theme/app_theme.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SensorProvider>().fetchSensors();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensors')),
      body: Consumer<SensorProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            onRefresh: provider.fetchSensors,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (provider.errorMessage != null)
                  _EmptyPanel(message: provider.errorMessage!),
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.sensors.isEmpty)
                  const _EmptyPanel(message: 'No sensors found.')
                else
                  ...provider.sensors.map((sensor) => _SensorTile(sensor: sensor)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SensorTile extends StatelessWidget {
  final SensorLog sensor;

  const _SensorTile({required this.sensor});

  @override
  Widget build(BuildContext context) {
    final active = (sensor.status ?? 'ACTIVE').toUpperCase() == 'ACTIVE';

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: sensor.sensorId == null
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SensorDetailScreen(sensor: sensor),
                ),
              ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SentinelColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.sensors,
                  color: active
                      ? SentinelColors.sensorActive
                      : SentinelColors.sensorInactive,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    sensor.sensorName ?? 'Sensor ${sensor.sensorId ?? sensor.id}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  active ? 'ACTIVE' : 'INACTIVE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: active
                            ? SentinelColors.sensorActive
                            : SentinelColors.sensorInactive,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _ReadingChip(
                  icon: Icons.thermostat,
                  label: sensor.temperature == null
                      ? '-- C'
                      : '${sensor.temperature!.toStringAsFixed(1)} C',
                ),
                _ReadingChip(
                  icon: Icons.water_drop_outlined,
                  label: sensor.humidity == null
                      ? '--%'
                      : '${sensor.humidity!.toStringAsFixed(1)}%',
                ),
                _ReadingChip(
                  icon: Icons.local_fire_department_outlined,
                  label: sensor.flame ? 'Flame' : 'Clear',
                  color: sensor.flame ? SentinelColors.alertHigh : null,
                ),
                _ReadingChip(
                  icon: Icons.water_damage_outlined,
                  label: sensor.waterLeak ? 'Leak' : 'Dry',
                  color: sensor.waterLeak ? SentinelColors.alertMedium : null,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${sensor.location ?? 'Unknown location'} • ${DateFormat('MMM d, HH:mm').format(sensor.timestamp)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white60,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class SensorDetailScreen extends StatefulWidget {
  final SensorLog sensor;

  const SensorDetailScreen({super.key, required this.sensor});

  @override
  State<SensorDetailScreen> createState() => _SensorDetailScreenState();
}

class _SensorDetailScreenState extends State<SensorDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sensorId = widget.sensor.sensorId ?? widget.sensor.id;
      context.read<SensorProvider>().fetchSensorHistory(sensorId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sensorId = widget.sensor.sensorId ?? widget.sensor.id;
    final history = context.watch<SensorProvider>().historyFor(sensorId);

    return Scaffold(
      appBar: AppBar(title: Text(widget.sensor.sensorName ?? 'Sensor details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.sensor.location ?? 'Facility sensor',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Container(
            height: 260,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SentinelColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white10),
            ),
            child: history.length < 2
                ? const Center(child: Text('Not enough history for a chart.'))
                : LineChart(_chartData(history)),
          ),
        ],
      ),
    );
  }

  LineChartData _chartData(List<SensorLog> history) {
    final ordered = history.reversed.toList();
    final tempSpots = <FlSpot>[];
    final humiditySpots = <FlSpot>[];

    for (var i = 0; i < ordered.length; i++) {
      final item = ordered[i];
      if (item.temperature != null) {
        tempSpots.add(FlSpot(i.toDouble(), item.temperature!));
      }
      if (item.humidity != null) {
        humiditySpots.add(FlSpot(i.toDouble(), item.humidity!));
      }
    }

    return LineChartData(
      gridData: const FlGridData(show: true),
      titlesData: const FlTitlesData(
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: tempSpots,
          color: SentinelColors.alertMedium,
          barWidth: 3,
          dotData: const FlDotData(show: false),
        ),
        LineChartBarData(
          spots: humiditySpots,
          color: Colors.cyanAccent,
          barWidth: 3,
          dotData: const FlDotData(show: false),
        ),
      ],
    );
  }
}

class _ReadingChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _ReadingChip({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color ?? Colors.white70),
      label: Text(label),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final String message;

  const _EmptyPanel({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message),
    );
  }
}
