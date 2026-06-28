import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/models/sensor_log.dart';
import 'package:app_sentinel/providers/dashboard_provider.dart';
import 'package:app_sentinel/providers/zone_provider.dart';
import 'package:app_sentinel/screens/zone_selector_screen.dart';
import 'package:app_sentinel/theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sentinel'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => context.read<DashboardProvider>().refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboard, _) {
          return RefreshIndicator(
            onRefresh: dashboard.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (dashboard.errorMessage != null)
                  _InlineError(message: dashboard.errorMessage!),
                Consumer<ZoneProvider>(
                  builder: (context, zoneProvider, _) {
                    final selectedZone = zoneProvider.selectedZone;
                    return _ZoneSelectorBanner(
                      selectedZone: selectedZone,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ZoneSelectorScreen(),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _StatusBanner(isOnline: dashboard.isOnline),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 700;
                    return GridView.count(
                      crossAxisCount: isWide ? 4 : 2,
                      childAspectRatio: isWide ? 1.35 : 1.1,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        _MetricCard(
                          icon: Icons.warning_amber,
                          label: 'Active alerts',
                          value: '${dashboard.activeAlertCount}',
                          color: dashboard.activeAlertCount > 0
                              ? SentinelColors.alertHigh
                              : SentinelColors.success,
                        ),
                        _MetricCard(
                          icon: Icons.badge_outlined,
                          label: 'Employees in',
                          value: '${dashboard.employeesInFacility}',
                          color: Colors.lightBlueAccent,
                        ),
                        _MetricCard(
                          icon: Icons.thermostat,
                          label: 'Temperature',
                          value: _formatMetric(
                            dashboard.latestSensorData?.temperature,
                            'C',
                          ),
                          color: SentinelColors.alertMedium,
                        ),
                        _MetricCard(
                          icon: Icons.water_drop_outlined,
                          label: 'Humidity',
                          value: _formatMetric(
                            dashboard.latestSensorData?.humidity,
                            '%',
                          ),
                          color: Colors.cyanAccent,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                _LatestSensorCard(sensor: dashboard.latestSensorData),
                if (dashboard.isLoading) ...[
                  const SizedBox(height: 24),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatMetric(double? value, String unit) {
    if (value == null) return '--';
    return '${value.toStringAsFixed(1)}$unit';
  }
}

class _ZoneSelectorBanner extends StatelessWidget {
  final dynamic selectedZone;
  final VoidCallback onTap;

  const _ZoneSelectorBanner({required this.selectedZone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final label = selectedZone == null ? 'Select a zone' : selectedZone.name;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SentinelColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            const Icon(Icons.account_tree_outlined, color: Colors.cyanAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Active Zone', style: Theme.of(context).textTheme.labelMedium),
                  Text(label, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final bool isOnline;

  const _StatusBanner({required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? SentinelColors.online : SentinelColors.offline;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, color: color, size: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isOnline ? 'System online' : 'Waiting for system status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Icon(
            isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
          ),
        ],
      ),
    );
  }
}

class _LatestSensorCard extends StatelessWidget {
  final SensorLog? sensor;

  const _LatestSensorCard({required this.sensor});

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMM d, HH:mm');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Latest sensor reading',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (sensor == null)
            const Text('No sensor data available yet.')
          else ...[
            _ReadingRow(
              icon: Icons.place_outlined,
              label: sensor!.location ?? sensor!.sensorName ?? 'Facility node',
            ),
            _ReadingRow(
              icon: Icons.local_fire_department_outlined,
              label: sensor!.flame ? 'Flame detected' : 'No flame detected',
              color: sensor!.flame ? SentinelColors.alertHigh : SentinelColors.success,
            ),
            _ReadingRow(
              icon: Icons.water_damage_outlined,
              label: sensor!.waterLeak ? 'Water leak detected' : 'No water leak',
              color: sensor!.waterLeak ? SentinelColors.alertMedium : SentinelColors.success,
            ),
            _ReadingRow(
              icon: Icons.schedule,
              label: formatter.format(sensor!.timestamp),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _ReadingRow({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color ?? Colors.white70),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;

  const _InlineError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: SentinelColors.alertHigh.withAlpha(45),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: SentinelColors.alertHigh),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }
}
