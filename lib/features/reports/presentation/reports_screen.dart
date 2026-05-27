import 'package:flutter/material.dart';

import '../../../core/domain/field_ops_models.dart';
import '../../../core/state/field_ops_scope.dart';
import '../../../shared/screen_scroll_padding.dart';
import '../../../shared/section_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _summaryController = TextEditingController(
    text: 'Completed autonomous coverage with no crop damage observed.',
  );
  final _areaController = TextEditingController(text: '4.2');
  String? _selectedMissionId;

  @override
  void dispose() {
    _summaryController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);
    final missions = controller.missions;
    final selectedMissionId = _resolveSelectedMissionId(missions);

    return ListView(
      padding: screenScrollPadding(context),
      children: [
        SectionCard(
          title: 'Save operation report',
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey(selectedMissionId),
                  initialValue: selectedMissionId,
                  decoration: const InputDecoration(
                    labelText: 'Mission',
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                  items: missions.map((mission) {
                    return DropdownMenuItem(
                      value: mission.id,
                      child: Text(mission.title),
                    );
                  }).toList(),
                  onChanged: missions.isEmpty
                      ? null
                      : (value) => setState(() => _selectedMissionId = value),
                  validator: (value) =>
                      value == null ? 'Create a mission first' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _areaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Area covered in acres',
                    prefixIcon: Icon(Icons.square_foot_outlined),
                  ),
                  validator: _validArea,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _summaryController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Work summary',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: missions.isEmpty ? null : _saveReport,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save report offline'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Reports',
          child: controller.reports.isEmpty
              ? const Text('No work reports saved yet.')
              : Column(
                  children: controller.reports.map((report) {
                    final mission = controller.missions.firstWhere(
                      (candidate) => candidate.id == report.missionId,
                      orElse: () => Mission(
                        id: report.missionId,
                        title: 'Unknown mission',
                        fieldName: 'Unknown field',
                        boundary: const [],
                        status: MissionStatus.completed,
                        createdAt: report.createdAt,
                        isSynced: report.isSynced,
                      ),
                    );

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.description_outlined),
                      ),
                      title: Text(mission.title),
                      subtitle: Text(
                        '${report.areaCoveredInAcres.toStringAsFixed(1)} acres - '
                        '${report.summary}',
                      ),
                      trailing: Icon(
                        report.isSynced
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

  String? _resolveSelectedMissionId(List<Mission> missions) {
    if (missions.isEmpty) {
      return null;
    }

    final hasCurrentSelection =
        _selectedMissionId != null &&
        missions.any((mission) => mission.id == _selectedMissionId);

    return hasCurrentSelection ? _selectedMissionId : missions.first.id;
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  String? _validArea(String? value) {
    final area = double.tryParse(value ?? '');
    if (area == null || area <= 0) {
      return 'Enter a valid area';
    }
    return null;
  }

  void _saveReport() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final missionId = _resolveSelectedMissionId(
      FieldOpsScope.read(context).missions,
    );
    if (missionId == null) {
      return;
    }

    final report = FieldOpsScope.read(context).saveReport(
      missionId: missionId,
      summary: _summaryController.text,
      areaCoveredInAcres: double.parse(_areaController.text),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Report ${report.id} queued for sync')),
    );
  }
}
