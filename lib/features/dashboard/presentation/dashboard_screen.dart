import 'package:flutter/material.dart';

import '../../../core/domain/field_ops_models.dart';
import '../../../core/state/field_ops_scope.dart';
import '../../../shared/screen_scroll_padding.dart';
import '../../../shared/section_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);
    final session = controller.session!;
    final activeMissions = controller.missions
        .where((mission) => mission.status != MissionStatus.completed)
        .length;

    return ListView(
      padding: screenScrollPadding(context),
      children: [
        Text(
          'Good day, ${session.operatorName}',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          session.farmName,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MetricTile(
              label: 'Open missions',
              value: '$activeMissions',
              icon: Icons.route,
            ),
            _MetricTile(
              label: 'Robot battery',
              value: '${controller.robotHealth.batteryPercent}%',
              icon: Icons.battery_charging_full,
            ),
            _MetricTile(
              label: 'Pending sync',
              value: '${controller.pendingSyncCount}',
              icon: Icons.cloud_upload_outlined,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Operations status',
          trailing: Chip(
            label: Text(controller.isOnline ? 'Online' : 'Offline'),
            avatar: Icon(
              controller.isOnline ? Icons.wifi : Icons.wifi_off,
              size: 18,
            ),
          ),
          child: Column(
            children: [
              _StatusRow(
                label: 'Robot',
                value: controller.robotHealth.isOnline
                    ? 'Connected'
                    : 'Disconnected',
              ),
              _StatusRow(
                label: 'Mode',
                value: controller.robotHealth.mode.label,
              ),
              _StatusRow(
                label: 'Last seen',
                value: _timeAgo(controller.robotHealth.lastSeenAt),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Recent missions',
          child: controller.missions.isEmpty
              ? const Text('No mission yet. Create the first UGV mission.')
              : Column(
                  children: controller.missions.take(3).map((mission) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(child: Icon(Icons.map)),
                      title: Text(mission.title),
                      subtitle: Text(
                        '${mission.fieldName} - ${mission.status.label}',
                      ),
                      trailing: Icon(
                        mission.isSynced
                            ? Icons.cloud_done
                            : Icons.cloud_upload_outlined,
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  String _timeAgo(DateTime dateTime) {
    final seconds = DateTime.now().difference(dateTime).inSeconds;
    if (seconds < 60) {
      return '$seconds sec ago';
    }
    return '${seconds ~/ 60} min ago';
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 14),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
