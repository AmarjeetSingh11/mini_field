import 'package:flutter/material.dart';

import '../../../core/domain/field_ops_models.dart';
import '../../../core/state/field_ops_scope.dart';
import '../../../shared/screen_scroll_padding.dart';
import '../../../shared/section_card.dart';

class MissionPlannerScreen extends StatefulWidget {
  const MissionPlannerScreen({super.key});

  @override
  State<MissionPlannerScreen> createState() => _MissionPlannerScreenState();
}

class _MissionPlannerScreenState extends State<MissionPlannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'North block survey');
  final _fieldController = TextEditingController(text: 'Field A-12');

  @override
  void dispose() {
    _titleController.dispose();
    _fieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);

    return ListView(
      padding: screenScrollPadding(context),
      children: [
        SectionCard(
          title: 'Create UGV mission',
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Mission title',
                    prefixIcon: Icon(Icons.route_outlined),
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fieldController,
                  decoration: const InputDecoration(
                    labelText: 'Field name',
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 16),
                _MapPlaceholder(
                  points: const [
                    GeoPoint(latitude: 30.7342, longitude: 76.7781),
                    GeoPoint(latitude: 30.7350, longitude: 76.7801),
                    GeoPoint(latitude: 30.7332, longitude: 76.7814),
                    GeoPoint(latitude: 30.7325, longitude: 76.7792),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _createMission,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('Save offline mission'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Mission queue',
          child: controller.missions.isEmpty
              ? const Text('No missions created yet.')
              : Column(
                  children: [
                    for (final mission in controller.missions) ...[
                      _MissionTile(mission: mission),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  void _createMission() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final mission = FieldOpsScope.read(context).createMission(
      title: _titleController.text,
      fieldName: _fieldController.text,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${mission.title} saved to offline queue')),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.points});

  final List<GeoPoint> points;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _FieldBoundaryPainter(colorScheme)),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  '${points.length} boundary points selected. Replace this '
                  'with flutter_map or Google Maps for production GPS drawing.',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldBoundaryPainter extends CustomPainter {
  const _FieldBoundaryPainter(this.colorScheme);

  final ColorScheme colorScheme;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = colorScheme.onPrimaryContainer.withValues(alpha: 0.18)
      ..strokeWidth = 1;

    for (var x = 0.0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final fieldPath = Path()
      ..moveTo(size.width * 0.24, size.height * 0.25)
      ..lineTo(size.width * 0.74, size.height * 0.18)
      ..lineTo(size.width * 0.82, size.height * 0.68)
      ..lineTo(size.width * 0.30, size.height * 0.78)
      ..close();

    canvas.drawPath(
      fieldPath,
      Paint()
        ..color = colorScheme.primary.withValues(alpha: 0.28)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      fieldPath,
      Paint()
        ..color = colorScheme.primary
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _FieldBoundaryPainter oldDelegate) {
    return oldDelegate.colorScheme != colorScheme;
  }
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({required this.mission});

  final Mission mission;

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.read(context);

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    mission.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Chip(label: Text(mission.status.label)),
              ],
            ),
            Text('${mission.fieldName} - ${mission.boundary.length} points'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: mission.status == MissionStatus.planned
                        ? () => controller.startMission(mission.id)
                        : null,
                    child: const Text('Start'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: mission.status == MissionStatus.active
                        ? () => controller.completeMission(mission.id)
                        : null,
                    child: const Text('Complete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
