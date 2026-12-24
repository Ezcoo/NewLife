import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/local_database.dart';
import 'package:new_life/main.dart';

void main() {
  testWidgets('toggles the dark grey theme from the app bar', (
    tester,
  ) async {
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();

    final darkToggle = find.byTooltip('Vaihda tummaan tilaan');
    expect(darkToggle, findsOneWidget);
    await tester.tap(darkToggle);
    await tester.pumpAndSettle();

    final lightToggle = find.byTooltip('Vaihda vaaleaan tilaan');
    expect(lightToggle, findsOneWidget);
    final darkColors = Theme.of(tester.element(lightToggle)).colorScheme;
    expect(darkColors.brightness, Brightness.dark);
    expect(darkColors.surface, const Color(0xff222222));

    await tester.tap(lightToggle);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(darkToggle)).brightness, Brightness.light);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
