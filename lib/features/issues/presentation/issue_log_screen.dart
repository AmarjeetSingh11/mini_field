import 'package:flutter/material.dart';

import '../../../core/domain/field_ops_models.dart';
import '../../../core/state/field_ops_scope.dart';
import '../../../shared/screen_scroll_padding.dart';
import '../../../shared/section_card.dart';

class IssueLogScreen extends StatefulWidget {
  const IssueLogScreen({super.key});

  @override
  State<IssueLogScreen> createState() => _IssueLogScreenState();
}

class _IssueLogScreenState extends State<IssueLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'Sprayer nozzle clogged');
  final _descriptionController = TextEditingController(
    text: 'Observed reduced spray output near the north boundary.',
  );
  IssueSeverity _severity = IssueSeverity.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);

    return ListView(
      padding: screenScrollPadding(context),
      children: [
        SectionCard(
          title: 'Log field issue',
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Issue title',
                    prefixIcon: Icon(Icons.report_problem_outlined),
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<IssueSeverity>(
                  initialValue: _severity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    prefixIcon: Icon(Icons.priority_high),
                  ),
                  items: IssueSeverity.values.map((severity) {
                    return DropdownMenuItem(
                      value: severity,
                      child: Text(severity.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _severity = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 16),
                _PhotoCapturePlaceholder(
                  latitude: controller.robotHealth.position.latitude,
                  longitude: controller.robotHealth.position.longitude,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _logIssue,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Capture and queue issue'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Issue reports',
          child: controller.issues.isEmpty
              ? const Text('No issue reports logged yet.')
              : Column(
                  children: controller.issues.map((issue) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.photo_camera_back_outlined),
                      ),
                      title: Text(issue.title),
                      subtitle: Text(
                        '${issue.severity.label} - ${issue.description}',
                      ),
                      trailing: Icon(
                        issue.isSynced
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

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  void _logIssue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final issue = FieldOpsScope.read(context).logIssue(
      title: _titleController.text,
      description: _descriptionController.text,
      severity: _severity,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${issue.title} saved with local photo path')),
    );
  }
}

class _PhotoCapturePlaceholder extends StatelessWidget {
  const _PhotoCapturePlaceholder({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.add_a_photo_outlined,
            size: 40,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(height: 10),
          Text(
            'Photo will be stored locally first',
            style: TextStyle(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'GPS ${latitude.toStringAsFixed(5)}, '
            '${longitude.toStringAsFixed(5)}',
            style: TextStyle(color: colorScheme.onSecondaryContainer),
          ),
        ],
      ),
    );
  }
}
