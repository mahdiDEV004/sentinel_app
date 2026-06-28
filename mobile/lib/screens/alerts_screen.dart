import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/models/alert.dart' as sentinel;
import 'package:app_sentinel/providers/alert_provider.dart';
import 'package:app_sentinel/theme/app_theme.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlertProvider>().fetchAlerts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: Consumer<AlertProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            onRefresh: provider.fetchAlerts,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                SwitchListTile(
                  value: provider.showActiveOnly,
                  onChanged: provider.setShowActiveOnly,
                  title: const Text('Active only'),
                  contentPadding: EdgeInsets.zero,
                ),
                if (provider.errorMessage != null)
                  _MessagePanel(message: provider.errorMessage!),
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.alerts.isEmpty)
                  const _MessagePanel(message: 'No alerts to show.')
                else
                  ...provider.alerts.map(
                    (alert) => _AlertTile(alert: alert),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final sentinel.Alert alert;

  const _AlertTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final color = switch (alert.severity.toUpperCase()) {
      'HIGH' => SentinelColors.alertHigh,
      'MEDIUM' => SentinelColors.alertMedium,
      _ => SentinelColors.alertLow,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notification_important_outlined, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  alert.type.replaceAll('_', ' '),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _SeverityPill(label: alert.severity, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Text(alert.message),
          const SizedBox(height: 10),
          Text(
            [
              alert.location ?? alert.nodeId ?? 'Unknown location',
              DateFormat('MMM d, HH:mm').format(alert.timestamp),
            ].join(' • '),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white60,
                ),
          ),
          if (!alert.resolved) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () =>
                    context.read<AlertProvider>().resolveAlert(alert.id),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Resolve'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeverityPill extends StatelessWidget {
  final String label;
  final Color color;

  const _SeverityPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _MessagePanel extends StatelessWidget {
  final String message;

  const _MessagePanel({required this.message});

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
