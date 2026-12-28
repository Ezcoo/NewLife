import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/capacity_slider.dart';
import 'package:new_life/capacity_statistics.dart';
import 'package:new_life/capacity_trend_plot.dart';
import 'package:new_life/l10n/app_localizations.dart';

void main() {
  testWidgets('the chart renders its moving trend glow with motion enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CapacityTrendPlot(
            samples: [(day: 1, value: 40), (day: 2, value: 60)],
            series: CapacitySeries.start,
            trend: (start: 40, end: 60),
            firstLabel: '1',
            lastLabel: '2',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 2500));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('heart effects appear at both ends when motion is enabled', (
    tester,
  ) async {
    Future<void> showHeart(int capacity, {bool reducedMotion = false}) {
      return tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reducedMotion),
            child: Center(child: CapacityHeart(capacity: capacity)),
          ),
        ),
      );
    }

    final effect = find.descendant(
      of: find.byType(CapacityHeart),
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.foregroundPainter != null,
      ),
    );
    await showHeart(74);
    expect(effect, findsNothing);
    for (final capacity in [0, 24, 75, 100]) {
      await showHeart(capacity);
      await tester.pump(const Duration(milliseconds: 180));
      expect(effect, findsOneWidget);
    }
    for (final capacity in [0, 24, 75, 100]) {
      await showHeart(capacity, reducedMotion: true);
      expect(effect, findsNothing);
    }
  });

  testWidgets('requires confirmation and locks the saved starting capacity', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    int? capacity;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en', 'US'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => CapacitySlider(
              capacity: capacity,
              onChanged: (value) => update(() => capacity = value),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final slider = find.byType(Slider);
    final context = tester.element(slider);
    expect(Localizations.localeOf(context).languageCode, 'fi');
    expect(MaterialLocalizations.of(context).closeButtonTooltip, 'Sulje');
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(
      find.text('Kuinka paljon sinulla on voimavaroja tänään?'),
      findsOneWidget,
    );
    final save = find.widgetWithText(FilledButton, 'Tallenna');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    final bounds = tester.getRect(slider);
    await tester.tapAt(bounds.centerLeft + const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(capacity, isNull);
    expect(find.text('0'), findsNothing);
    expect(find.text('0 / 100'), findsNothing);
    expect(find.text('Aivan lopussa'), findsOneWidget);
    expect(find.text('Vähän voimavaroja'), findsOneWidget);
    expect(find.text('Paljon voimavaroja'), findsOneWidget);
    final heart = find.byIcon(Icons.favorite);
    expect(tester.widget<Icon>(heart).color, const Color(0xff641014));
    final pulse = find.ancestor(
      of: heart,
      matching: find.byType(ScaleTransition),
    );
    expect(pulse, findsNothing);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(capacity, isNull);
    expect(find.text('Tallennetaanko päivän lähtöarvio?'), findsOneWidget);
    await tester.tap(find.text('Peruuta'));
    await tester.pumpAndSettle();
    expect(capacity, isNull);

    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Tallenna'),
      ),
    );
    await tester.pumpAndSettle();
    expect(capacity, 0);
    expect(
      find.text('Kuinka paljon sinulla on voimavaroja nyt?'),
      findsOneWidget,
    );
    expect(save, findsNothing);
    expect(tester.widget<Slider>(slider).onChanged, isNull);
    expect(find.text('Lähtökohta'), findsOneWidget);
    expect(find.text('Jaksaminen nyt'), findsOneWidget);
    await tester.tapAt(bounds.centerRight - const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(capacity, 0);
  });
  testWidgets('shows two unequal heartbeats followed by a rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: CapacitySlider(capacity: 20)),
      ),
    );
    final heart = find.byIcon(Icons.favorite);
    expect(tester.widget<Icon>(heart).color, const Color(0xffd62929));
    final pulse = find.ancestor(
      of: heart,
      matching: find.byType(ScaleTransition),
    );
    expect(tester.widget<Icon>(heart).size, 112);
    expect(find.text('Tänään'), findsNothing);
    final title = tester.getCenter(
      find.text('Kuinka paljon sinulla on voimavaroja nyt?'),
    );
    final heartCenter = tester.getCenter(heart);
    expect(heartCenter.dx, closeTo(title.dx, .01));
    expect(heartCenter.dy, greaterThan(title.dy));
    final badgeCenter = tester.getCenter(find.byType(CapacityHeart));
    expect(heartCenter.dy - badgeCenter.dy, closeTo(4.48, .01));
    double scale() => tester.widget<ScaleTransition>(pulse).scale.value;

    expect(scale(), closeTo(1, .001));
    await tester.pump(const Duration(milliseconds: 120));
    final firstBeat = scale();
    expect(firstBeat, closeTo(1.06, .001));
    await tester.pump(const Duration(milliseconds: 120));
    expect(scale(), closeTo(1, .001));
    await tester.pump(const Duration(milliseconds: 180));
    expect(scale(), closeTo(1.03, .001));
    expect(scale(), lessThan(firstBeat));
    await tester.pump(const Duration(milliseconds: 180));
    expect(scale(), closeTo(1, .001));
    await tester.pump(const Duration(milliseconds: 500));
    expect(scale(), closeTo(1, .001));
  });
  testWidgets('morphs the heart face as the capacity slider moves', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CapacitySlider(capacity: null, onChanged: _ignoreCapacity),
        ),
      ),
    );
    final slider = tester.getRect(find.byType(Slider));
    await tester.tapAt(slider.centerLeft + const Offset(2, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final heart = find.byIcon(Icons.favorite);
    final heartStack = find
        .ancestor(of: heart, matching: find.byType(Stack))
        .first;
    final morph = find.descendant(
      of: heartStack,
      matching: find.byType(TweenAnimationBuilder<double>),
    );
    final face = find.descendant(
      of: heartStack,
      matching: find.byType(CustomPaint),
    );
    expect(tester.widget<TweenAnimationBuilder<double>>(morph).tween.end, 0);

    await tester.tapAt(slider.centerRight - const Offset(2, 0));
    await tester.pump();
    expect(tester.widget<TweenAnimationBuilder<double>>(morph).tween.end, 1);
    final start = tester.widget<CustomPaint>(face).painter!;
    await tester.pump(const Duration(milliseconds: 250));
    final halfway = tester.widget<CustomPaint>(face).painter!;
    expect(halfway.shouldRepaint(start), isTrue);
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      tester.widget<CustomPaint>(face).painter!.shouldRepaint(halfway),
      isTrue,
    );

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    expect(morph, findsNothing);
    expect(face, findsOneWidget);
  });
  testWidgets(
    'the budget marker pulses periodically and respects reduced motion',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: CapacityBudgetIndicator(remaining: 40)),
        ),
      );
      final marker = find.descendant(
        of: find.byType(RadarPulse).last,
        matching: find.byType(CustomPaint),
      );
      CustomPainter painter() => tester.widget<CustomPaint>(marker).painter!;
      final idle = painter();
      await tester.pump(radarPulseDuration);
      await tester.pump(const Duration(milliseconds: 300));
      expect(painter().shouldRepaint(idle), isTrue);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(painter().shouldRepaint(idle), isFalse);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      await tester.pump(radarPulseDuration);
      await tester.pump(const Duration(milliseconds: 300));
      expect(painter().shouldRepaint(idle), isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'marks 80 as neutral and displays a signed change only when enabled',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      Future<void> mount({required bool showPoints, int? value}) =>
          tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: CapacityPointSlider(
                  baseline: 80,
                  value: value,
                  maximum: 100,
                  label: 'Jaksaminen',
                  showPoints: showPoints,
                  onChanged: _ignoreCapacity,
                ),
              ),
            ),
          );
      await mount(showPoints: false);
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 80);
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        50,
      );
      expect(find.text('Lähtökohta'), findsOneWidget);
      expect(find.text('Lähtökohta: 80'), findsNothing);

      await mount(showPoints: false, value: 60);
      expect(find.text('−20'), findsNothing);
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        lessThan(50),
      );
      await mount(showPoints: true, value: 60);
      expect(find.text('Lähtökohta: 80'), findsOneWidget);
      expect(find.text('−20'), findsOneWidget);
    },
  );
  testWidgets(
    'stage slider uses the 0–100 track with its starting-point limit',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, update) => CapacityPointSlider(
                value: selected,
                maximum: 80,
                baseline: 80,
                label: 'Jaksaminen',
                showPoints: true,
                absoluteScale: true,
                onChanged: (value) => update(() => selected = value),
              ),
            ),
          ),
        ),
      );
      final slider = find.byType(Slider);
      expect(find.text('Lähtökohta: 80'), findsOneWidget);
      expect(find.text('Valittu: 80'), findsOneWidget);
      final heart = find.byType(CapacityHeart);
      expect(tester.widget<CapacityHeart>(heart).capacity, 80);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.favorite)).color,
        const Color(0xff68a758),
      );
      expect(find.text('100'), findsOneWidget);

      await tester.tapAt(tester.getCenter(slider));
      await tester.pumpAndSettle();
      expect(selected, 50);
      expect(find.text('Valittu: 50'), findsOneWidget);
      expect(tester.widget<CapacityHeart>(heart).capacity, 50);
      expect(find.text('−30'), findsNothing);

      await tester.tapAt(
        tester.getRect(slider).centerRight - const Offset(2, 0),
      );
      await tester.pumpAndSettle();
      expect(selected, 80);
    },
  );
}

void _ignoreCapacity(int? value) {}
