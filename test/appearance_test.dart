import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/capacity_slider.dart';
import 'package:new_life/local_database.dart';
import 'package:new_life/main.dart';

void main() {
  testWidgets('toggles the dark grey theme from the app bar', (tester) async {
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
  testWidgets('starts with the heart only and can show the capacity readout', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => database.saveDay(
        DateTime.now().toIso8601String().split('T').first,
        capacity: 52,
        quiet: false,
      ),
    );
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mitä voisin tehdä?'));
    await tester.tap(find.text('Mitä voisin tehdä?'));
    await tester.pumpAndSettle();
    expect(find.byType(CapacityBudgetIndicator), findsNothing);
    expect(find.text('Jaksamista nyt: 52'), findsNothing);
    expect(
      tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
      52,
    );

    Future<void> togglePoints() async {
      final tooltip = MaterialLocalizations.of(
        tester.element(find.byType(AppBar)),
      ).showMenuTooltip;
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate((widget) => widget is CheckedPopupMenuItem),
      );
      await tester.pumpAndSettle();
    }

    await togglePoints();
    expect(find.text('Jaksamista nyt: 52'), findsOneWidget);
    await togglePoints();
    expect(find.byType(CapacityBudgetIndicator), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
