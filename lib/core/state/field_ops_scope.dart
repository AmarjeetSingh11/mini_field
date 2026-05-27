import 'package:flutter/widgets.dart';

import 'field_ops_controller.dart';

class FieldOpsScope extends InheritedNotifier<FieldOpsController> {
  const FieldOpsScope({
    required FieldOpsController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static FieldOpsController watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FieldOpsScope>();
    assert(scope != null, 'FieldOpsScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  static FieldOpsController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<FieldOpsScope>();
    final scope = element?.widget as FieldOpsScope?;
    assert(scope != null, 'FieldOpsScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
