import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/models/device.dart';
import 'package:app_sentinel/providers/device_provider.dart';
import 'package:app_sentinel/theme/app_theme.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceProvider>().fetchDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Devices')),
      body: Consumer<DeviceProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            onRefresh: provider.fetchDevices,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (provider.errorMessage != null)
                  _DeviceMessage(message: provider.errorMessage!),
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.devices.isEmpty)
                  const _DeviceMessage(message: 'No devices found.')
                else
                  ...provider.devices.map((device) => _DeviceTile(device: device)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final Device device;

  const _DeviceTile({required this.device});

  Future<void> _toggle(BuildContext context, bool value) async {
    final critical = device.type.toUpperCase() == 'BUZZER' ||
        device.type.toUpperCase() == 'RELAY';
    var confirmed = true;

    if (critical) {
      confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Confirm device action'),
              content: Text(
                'Turn ${value ? 'on' : 'off'} ${device.name}?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirm'),
                ),
              ],
            ),
          ) ??
          false;
    }

    if (confirmed && context.mounted) {
      await context.read<DeviceProvider>().setDevicePower(device, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMM d, HH:mm');
    final isOn = device.isOn;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SentinelColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: (isOn ? SentinelColors.success : Colors.white24)
                .withAlpha(50),
            child: Icon(_iconFor(device.type), color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  [
                    device.type,
                    device.location ?? 'Unknown location',
                    if (device.lastChanged != null)
                      formatter.format(device.lastChanged!),
                  ].join(' • '),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white60,
                      ),
                ),
              ],
            ),
          ),
          Switch(value: isOn, onChanged: (value) => _toggle(context, value)),
        ],
      ),
    );
  }

  IconData _iconFor(String type) {
    return switch (type.toUpperCase()) {
      'SERVO' => Icons.meeting_room_outlined,
      'RELAY' => Icons.electrical_services_outlined,
      'BUZZER' => Icons.campaign_outlined,
      'LIGHT' => Icons.lightbulb_outline,
      _ => Icons.memory_outlined,
    };
  }
}

class _DeviceMessage extends StatelessWidget {
  final String message;

  const _DeviceMessage({required this.message});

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
