import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> continuePastNuppu(WidgetTester tester) async {
  final next = find.widgetWithText(FilledButton, 'Jatka');
  await tester.ensureVisible(next);
  await tester.tap(next);
  await tester.pumpAndSettle();
}
