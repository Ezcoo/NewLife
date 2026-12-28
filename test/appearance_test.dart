import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/capacity_slider.dart';
import 'package:new_life/l10n/app_localizations.dart';
import 'package:new_life/local_database.dart';
import 'package:new_life/main.dart';
import 'package:new_life/mascot.dart';
import 'package:new_life/nuppu_welcome.dart';

import 'nuppu_test_support.dart';

void main() {
  testWidgets('defaults to dark and shares the theme toggle with Nuppu', (
    tester,
  ) async {
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();

    final darkToggle = find.byTooltip('Vaihda tummaan tilaan');
    final lightToggle = find.byTooltip('Vaihda vaaleaan tilaan');
    expect(find.byType(NuppuWelcomeView), findsOneWidget);
    expect(lightToggle, findsOneWidget);
    final darkColors = Theme.of(tester.element(lightToggle)).colorScheme;
    expect(darkColors.brightness, Brightness.dark);
    expect(darkColors.surface, const Color(0xff222222));

    await tester.tap(lightToggle);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(darkToggle)).brightness, Brightness.light);

    await continuePastNuppu(tester);
    expect(Theme.of(tester.element(darkToggle)).brightness, Brightness.light);
    await tester.tap(darkToggle);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(lightToggle)).brightness, Brightness.dark);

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
    await continuePastNuppu(tester);
    await tester.ensureVisible(find.text('Mitä voisin tehdä?'));
    await tester.tap(find.text('Mitä voisin tehdä?'));
    await tester.pumpAndSettle();
    expect(find.byType(CapacityBudgetIndicator), findsNothing);
    expect(find.text('Jaksaminen nyt: 52'), findsNothing);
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
    expect(find.text('Jaksaminen nyt: 52'), findsOneWidget);
    await togglePoints();
    expect(find.byType(CapacityBudgetIndicator), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'confirms changes to current capacity independently of the starting estimate',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final database = LocalDatabase(NativeDatabase.memory());
      final day = DateTime.now().toIso8601String().split('T').first;
      await tester.runAsync(
        () => database.saveDay(day, capacity: 52, quiet: false),
      );
      await tester.pumpWidget(NewLifeApp(database: database));
      await tester.pumpAndSettle();
      await continuePastNuppu(tester);

      Future<void> selectCapacity(double value) async {
        final adjust = find.widgetWithText(
          OutlinedButton,
          'Vointini on muuttunut',
        );
        expect(
          find.ancestor(of: adjust, matching: find.byType(Card)),
          findsOneWidget,
        );
        await tester.ensureVisible(adjust);
        await tester.tap(adjust);
        await tester.pumpAndSettle();
        final slider = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Slider),
        );
        tester.widget<Slider>(slider).onChanged!(value);
        await tester.pumpAndSettle();
      }

      expect(find.text('Päiväsi'), findsOneWidget);
      expect(
        find.text('Voit aloittaa pienestä, jos siltä tuntuu.'),
        findsOneWidget,
      );

      await selectCapacity(30);
      await tester.tap(find.text('Peruuta'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        52,
      );

      await selectCapacity(70);
      await tester.tap(find.text('Vahvista muutos'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        70,
      );
      expect(
        find.text(
          'On hyvä huomata, kun olo kohenee. Saat silti edetä rauhassa.',
        ),
        findsOneWidget,
      );
      await tester.runAsync(() async {
        expect((await database.readDay(day))?.capacity, 52);
        expect(await database.readCapacityBalance(day), 70);
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('Nuppu reveals welcome text while Continue remains available', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NuppuWelcomeView(
          welcome: Future.value(const NuppuWelcome(isIntroduction: true)),
          busy: false,
          onContinue: (_) {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 192));

    final firstBubble = find.byType(MascotSpeechBubble).first;
    final typing = tester.widget<Text>(
      find.descendant(of: firstBubble, matching: find.byType(Text)),
    );
    expect(typing.style?.fontSize, 18);
    expect(typing.style?.fontWeight, FontWeight.w600);
    final spans = (typing.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(spans.first.text, isNotEmpty);
    expect(spans.last.text, isNotEmpty);
    expect(spans.last.style?.color, Colors.transparent);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Jatka'))
          .onPressed,
      isNotNull,
    );

    await tester.pumpAndSettle();
    expect(find.textContaining('Hei, olen Nuppu!'), findsOneWidget);
    expect(
      find.textContaining('Tietosi pysyvät tällä laitteella.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Nuppu introduces the app once for a new user', (tester) async {
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hei, olen Nuppu!'), findsOneWidget);
    final mascot = find.byType(AnimatedNuppuMascot);
    expect(tester.getSize(mascot).width, 168);
    expect(
      tester.getBottomLeft(mascot).dy,
      lessThan(tester.getTopLeft(find.byType(MascotSpeechBubble).first).dy),
    );
    expect(
      find.textContaining('Tietosi pysyvät tällä laitteella.'),
      findsOneWidget,
    );

    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(const Duration(seconds: 8));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await tester.tap(mascot);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();

    expect(find.text('Päiväsi'), findsNothing);
    await continuePastNuppu(tester);
    expect(find.text('Päiväsi'), findsOneWidget);
    final dailySpeech = tester.widget<Text>(
      find.text('Voit aloittaa pienestä, jos siltä tuntuu.'),
    );
    expect(dailySpeech.style?.fontSize, 16);
    expect(dailySpeech.style?.fontWeight, FontWeight.w600);
    expect(find.textContaining('Hei, olen Nuppu!'), findsNothing);
    await tester.runAsync(() async {
      expect(await database.hasIntroducedNuppu(), isTrue);
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Nuppu welcomes a returning user with supported highlights', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      final now = DateTime.now();
      for (var index = 0; index < 4; index++) {
        final date = DateTime(now.year, now.month, now.day - 3 + index);
        await database.saveDay(
          date.toIso8601String().split('T').first,
          capacity: 35 + index * 10,
          quiet: false,
        );
      }
      for (final (key, title, change) in [
        ('preset:water', 'Juo lasillinen vettä', 8),
        ('preset:water', 'Juo lasillinen vettä', 12),
        ('preset:shower', 'Käy suihkussa', 35),
      ]) {
        final attempt = await database.trackActionStep(
          actionKey: key,
          description: title,
          step: 0,
        );
        await database.finishTrackedAction(attempt.run, shortcutDelta: change);
      }
    });
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Mukava nähdä taas! Teko ”Juo lasillinen vettä”'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Viime kirjauksissa jaksamista on ollut aiempaa enemmän.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Hei, olen Nuppu!'), findsNothing);

    await tester.pump(const Duration(seconds: 8));
    await tester.tap(find.byType(AnimatedNuppuMascot), warnIfMissed: false);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Päiväsi'), findsNothing);
    await continuePastNuppu(tester);
    expect(find.textContaining('Mukava nähdä taas!'), findsNothing);
    expect(find.text('Päiväsi'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
