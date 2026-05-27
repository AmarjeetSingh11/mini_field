import 'package:flutter/material.dart';

import '../../../core/domain/field_ops_models.dart';
import '../../../core/state/field_ops_scope.dart';
import '../../../shared/screen_scroll_padding.dart';
import '../../../shared/section_card.dart';

class RobotStatusScreen extends StatelessWidget {
  const RobotStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);
    final robot = controller.robotHealth;

    return ListView(
      padding: screenScrollPadding(context),
      children: [
        SectionCard(
          title: robot.robotId,
          trailing: Chip(
            label: Text(robot.isOnline ? 'Live' : 'Offline'),
            avatar: Icon(
              robot.isOnline ? Icons.sensors : Icons.sensors_off,
              size: 18,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BatteryBar(percent: robot.batteryPercent),
              const SizedBox(height: 18),
              _RobotDetail(label: 'Mode', value: robot.mode.label),
              _RobotDetail(
                label: 'Latitude',
                value: robot.position.latitude.toStringAsFixed(5),
              ),
              _RobotDetail(
                label: 'Longitude',
                value: robot.position.longitude.toStringAsFixed(5),
              ),
              _RobotDetail(
                label: 'Telemetry',
                value: controller.isOnline
                    ? 'Ready for WebSocket/MQTT stream'
                    : 'Cached locally',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Health checklist',
          child: Column(
            children: const [
              _ChecklistRow(
                label: 'Battery above mission threshold',
                healthy: true,
              ),
              _ChecklistRow(label: 'GPS lock available', healthy: true),
              _ChecklistRow(label: 'Emergency stop clear', healthy: true),
              _ChecklistRow(label: 'Payload sensor connected', healthy: false),
            ],
          ),
        ),
      ],
    );
  }
}

class _BatteryBar extends StatelessWidget {
  const _BatteryBar({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final color = percent < 25
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.battery_charging_full),
            const SizedBox(width: 8),
            Text(
              '$percent%',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 12,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
      ],
    );
  }
}

class _RobotDetail extends StatelessWidget {
  const _RobotDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.label, required this.healthy});

  final String label;
  final bool healthy;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        healthy ? Icons.check_circle : Icons.warning_amber,
        color: healthy
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.error,
      ),
      title: Text(label),
    );
  }
}
