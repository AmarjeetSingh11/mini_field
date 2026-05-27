import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_field/app/smart_field_ops_app.dart';

void main() {
  testWidgets('operator can login and create an offline mission', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartFieldOpsApp());

    expect(find.text('Smart Field Ops'), findsOneWidget);

    await tester.tap(find.text('Enter field console'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);

    await tester.tap(find.text('Missions'));
    await tester.pumpAndSettle();

    final saveMissionButton = find.widgetWithText(
      FilledButton,
      'Save offline mission',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.ensureVisible(saveMissionButton);
    await tester.tap(saveMissionButton);
    await tester.pumpAndSettle();

    expect(find.text('North block survey'), findsWidgets);
    expect(find.text('Field A-12 - 4 points'), findsOneWidget);
  });
}
