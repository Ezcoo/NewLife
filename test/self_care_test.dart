import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/capacity_trend_plot.dart';
import 'package:new_life/action_statistics.dart';
import 'package:new_life/capacity_slider.dart';
import 'package:new_life/demo.dart'
    show openFreshDemoDatabase, seedDemoPreparations;
import 'package:new_life/l10n/app_localizations.dart';
import 'package:new_life/local_database.dart';
import 'package:new_life/main.dart';

import 'nuppu_test_support.dart';

void main() {
  testWidgets('shows only built-in categories and can return from a category', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await database.saveActivity(description: 'Kuuntele musiikkia', effort: 1);
      await database.saveDay(_today(), capacity: 25, quiet: false);
    });
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    await continuePastNuppu(tester);
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
    await tester.pumpAndSettle();

    expect(find.text('Omat vaihtoehdot'), findsNothing);
    expect(find.text('Kokoa tekoketju'), findsNothing);
    final dropdown = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    final items = dropdown.items!;
    expect(items.map((item) => item.value), [
      'Ruoka ja juoma',
      'Hygienia ja pukeutuminen',
      'Lepo ja uni',
      'Ympäristö ja aistit',
      'Terveys ja tuki',
    ]);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ruoka ja juoma').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Juo lasillinen vettä'), findsOneWidget);
    expect(find.text('Harjaa hampaat'), findsNothing);
    expect(find.text('Tallennetut teot'), findsNothing);
    await tester.tap(find.text('Takaisin ryhmiin'));
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButton<String>), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'lists actions by category and counts points only for logged tasks',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final database = LocalDatabase(NativeDatabase.memory());
      await tester.runAsync(() => database.saveCapacityVisibility(true));
      await tester.pumpWidget(NewLifeApp(database: database));
      await tester.pumpAndSettle();
      await continuePastNuppu(tester);
      expect(find.text('Parannetaan vointiasi'), findsNothing);
      final centerX = tester.getCenter(find.byType(Scaffold)).dx;
      expect(
        tester
            .getCenter(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'))
            .dx,
        closeTo(centerX, .01),
      );

      final openActions = find.widgetWithText(
        FilledButton,
        'Mitä voisin tehdä?',
      );
      expect(tester.widget<FilledButton>(openActions).onPressed, isNull);
      final slider = tester.getRect(find.byType(Slider));
      await tester.tapAt(slider.centerRight - const Offset(2, 0));
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Tallenna');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(openActions).onPressed, isNull);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Tallenna'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(openActions).onPressed, isNotNull);

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
      await tester.pumpAndSettle();
      final heart = find.byWidgetPredicate(
        (widget) => widget is CapacityHeart && widget.size == 112,
      );
      final measurement = find.descendant(
        of: find.byType(CapacityPointSlider),
        matching: find.byType(CapacityHeart),
      );
      void expectBalanceHeart([int remaining = 100]) {
        expect(tester.widget<CapacityHeart>(heart).capacity, remaining);
        final icon = tester.widget<Icon>(
          find.descendant(of: heart, matching: find.byIcon(Icons.favorite)),
        );
        expect(
          icon.color,
          remaining == 100
              ? const Color(0xff3d9b61)
              : isNot(const Color(0xff3d9b61)),
        );
      }

      expectBalanceHeart();
      final budget = find.byType(CapacityBudgetIndicator);
      final initialBudget = tester.widget<CapacityBudgetIndicator>(budget);
      expect(initialBudget.remaining, 100);
      final endpointY = tester.getCenter(find.text('100')).dy;
      expect(
        tester.getCenter(find.text('Jaksaminen nyt: 100')).dy,
        lessThan(endpointY),
      );
      expect(find.textContaining('Käytetty'), findsNothing);
      final marker = find
          .descendant(of: budget, matching: find.byType(RadarPulse))
          .last;
      final initialMarkerX = tester.getCenter(marker).dx;
      expect(find.byType(Slider), findsNothing);
      final dropdown = find.byType(DropdownButton<String>);
      final entries = tester.widget<DropdownButton<String>>(dropdown).items!;
      expect(
        entries.map((entry) => entry.value),
        containsAll([
          'Ruoka ja juoma',
          'Hygienia ja pukeutuminen',
          'Lepo ja uni',
          'Terveys ja tuki',
        ]),
      );
      final dropdownField = find.byType(DropdownButtonFormField<String>);
      expect(tester.getCenter(dropdownField).dx, closeTo(centerX, .01));
      expect(
        tester.getSize(dropdown).width,
        lessThan(tester.getSize(find.byType(SingleChildScrollView)).width - 48),
      );
      Future<void> select(String option) => _selectAction(
        tester,
        option == 'Juo lasillinen vettä'
            ? 'Ruoka ja juoma'
            : 'Hygienia ja pukeutuminen',
        option,
      );

      Future<void> openSpending() async {
        final ready = find.widgetWithText(FilledButton, 'Olen valmis');
        expect(
          find.descendant(of: ready, matching: find.byIcon(Icons.check)),
          findsOneWidget,
        );
        await tester.ensureVisible(ready);
        await tester.tap(ready);
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }

      await select('Käy suihkussa');
      expectBalanceHeart();
      final costSlider = find.byType(Slider);
      expect(costSlider, findsNothing);
      expect(find.text('Vaihe 1 / 5'), findsOneWidget);
      await openSpending();
      expect(find.text('Vaihe 1 / 5'), findsNothing);
      await tester.ensureVisible(costSlider);
      final costBounds = tester.getRect(costSlider);
      await tester.tapAt(costBounds.centerLeft + const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(find.text('100 pistettä'), findsNothing);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('Valittu: 0'), findsOneWidget);
      expect(tester.widget<CapacityHeart>(measurement).capacity, 0);
      expectBalanceHeart();
      final heading = find
          .ancestor(of: find.text('Käy suihkussa'), matching: find.byType(Row))
          .first;
      expect(tester.getCenter(heading).dx, closeTo(centerX, .01));
      expect(
        find.descendant(
          of: heading,
          matching: find.byIcon(Icons.shower_outlined),
        ),
        findsOneWidget,
      );
      await back();
      expect(find.text('Vaihe 1 / 5'), findsOneWidget);
      await back();
      expect(find.text('Jaksaminen nyt: 100'), findsOneWidget);

      await select('Juo lasillinen vettä');
      expect(
        find.text('Kuvittele, että otat tyhjän lasin käteen.'),
        findsOneWidget,
      );
      await openSpending();
      final log = find.widgetWithText(FilledButton, 'Tallenna ja jatka');
      expect(
        find.descendant(of: log, matching: find.byIcon(Icons.save_outlined)),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(log).onPressed, isNull);
      tester.widget<Slider>(costSlider).onChanged!(93);
      await tester.pumpAndSettle();
      expect(find.text('7 pistettä'), findsNothing);
      expect(tester.widget<CapacityHeart>(measurement).capacity, 93);
      await tester.ensureVisible(log);
      await tester.tap(log);
      await tester.pumpAndSettle();
      expect(find.text('Vaihe 2 / 5'), findsOneWidget);
      expect(costSlider, findsNothing);
      await back();
      expect(find.text('Jaksaminen nyt: 93'), findsOneWidget);
      expect(find.text('Jaksaminen nyt: 93'), findsOneWidget);
      final updatedBudget = tester.widget<CapacityBudgetIndicator>(budget);
      expect(updatedBudget.remaining, 93);
      expect(tester.getCenter(marker).dx, lessThan(initialMarkerX));
      expectBalanceHeart(93);

      await select('Harjaa hampaat');
      expect(
        find.text('Kuvittele, että otat hammasharjan käteen.'),
        findsOneWidget,
      );
      expectBalanceHeart(93);
      await openSpending();
      final remainingSlider = tester.widget<Slider>(costSlider);
      expect(remainingSlider.max, 100);
      expect(remainingSlider.divisions, 100);
      await tester.ensureVisible(costSlider);
      final remainingBounds = tester.getRect(costSlider);
      await tester.tapAt(remainingBounds.centerLeft + const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(find.text('93 pistettä'), findsNothing);
      expect(tester.widget<CapacityHeart>(measurement).capacity, 0);
      await back();
      await back();
      await back();
      expect(find.byType(DropdownButton<String>), findsOneWidget);
      await back();
      expectBalanceHeart(93);
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
      expect(
        tester
            .widget<CapacityPointSlider>(find.byType(CapacityPointSlider))
            .currentMarker,
        93,
      );
      expect(find.text('Lähtökohta: 100'), findsOneWidget);
      expect(
        find.textContaining('Voit yhtä hyvin jättää sen väliin.'),
        findsOneWidget,
      );
      expect(
        find.text('Voit halutessasi levätä ja ottaa loppupäivän rauhassa.'),
        findsOneWidget,
      );
      expect(
        find.text('Pienikin teko itsesi hyväksi on arvokas.'),
        findsOneWidget,
      );
      expect(find.textContaining('Käytetty tänään'), findsNothing);
      expect(find.text('Poista paikalliset tiedot'), findsNothing);
      final menuTooltip = MaterialLocalizations.of(
        tester.element(find.byType(AppBar)),
      ).showMenuTooltip;
      await tester.tap(find.byTooltip(menuTooltip));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Poista paikalliset tiedot'));
      await tester.pumpAndSettle();
      expect(find.text('Poistetaanko paikalliset tiedot?'), findsOneWidget);
      await tester.tap(find.byTooltip('Peruuta'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
      await tester.pumpAndSettle();
      expect(find.text('Jaksaminen nyt: 93'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('lets the user edit a phase, advance, and step back', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() => database.saveCapacityVisibility(true));
    await tester.runAsync(
      () => database.saveDay(_today(), capacity: 25, quiet: false),
    );
    await tester.runAsync(
      () => database.saveActionProgress(
        'preset:shower',
        const ActionProgress(legacyExtraSteps: ['Käy kylpyhuoneessa hetken']),
      ),
    );
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    await continuePastNuppu(tester);
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
    await tester.pumpAndSettle();

    Future<void> openShower() async {
      await _selectAction(tester, 'Hygienia ja pukeutuminen', 'Käy suihkussa');
    }

    Future<void> tapLabel(String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Future<void> advance() async {
      await tapLabel('Olen valmis');
      expect(find.text('Jatka ilman pistekirjausta'), findsOneWidget);
      await tapLabel('Jatka ilman pistekirjausta');
    }

    await openShower();
    expect(find.text('Vaihe 1 / 5'), findsOneWidget);
    expect(find.text('Mieti aloittamista'), findsNothing);
    expect(find.text('Kuvittele, että otat pyyhkeen esille.'), findsOneWidget);
    expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
    expect(tester.widgetList<Card>(find.byType(Card)), hasLength(1));
    await tapLabel('Muokkaa tätä vaihetta');
    expect(find.text('Kuvittele, että otat pyyhkeen esille.'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Katso, missä pyyhe on.');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tallenna vaihe'));
    await tester.pumpAndSettle();
    expect(find.text('Vaihe 1 / 5'), findsOneWidget);
    expect(find.text('Aloita tehtävä uudestaan'), findsNothing);

    await advance();
    expect(find.text('Aloita tehtävä uudestaan'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openShower();
    expect(find.text('Vaihe 2 / 5'), findsOneWidget);
    expect(find.text('Olen valmis'), findsNothing);
    expect(find.byIcon(Icons.restart_alt), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    await tapLabel('Jatka aiemmin aloitettua tehtävää');
    expect(
      find.text('Kuvittele, että avaat hanan, peseydyt ja kuivaat itsesi.'),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openShower();
    await tapLabel('Aloita tehtävä uudestaan');
    expect(find.text('Katso, missä pyyhe on.'), findsOneWidget);
    expect(find.text('Vaihe 1 / 5'), findsOneWidget);
    expect(find.text('Aloita tehtävä uudestaan'), findsNothing);
    await advance();
    expect(find.text('Kuvittele koko teko'), findsNothing);
    expect(
      find.text('Kuvittele, että avaat hanan, peseydyt ja kuivaat itsesi.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await advance();
    expect(find.text('Laita pyyhe valmiiksi.'), findsOneWidget);
    await advance();
    expect(
      find.text('Laita pyyhe ja puhtaat vaihtovaatteet käden ulottuville.'),
      findsOneWidget,
    );
    await advance();
    expect(find.text('Käy kylpyhuoneessa hetken'), findsNothing);
    expect(find.text('Kokeile koko tekoa'), findsNothing);
    expect(
      find.text('Käy suihkussa omaan tahtiisi. Voit pitää sen lyhyenä.'),
      findsOneWidget,
    );

    await tapLabel('Palaa aiempaan vaiheeseen');
    expect(find.text('Vaihe 4 / 5'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Käytetty'), findsNothing);
    await openShower();
    await tapLabel('Jatka aiemmin aloitettua tehtävää');
    expect(find.text('Vaihe 4 / 5'), findsOneWidget);
    expect(
      find.text('Laita pyyhe ja puhtaat vaihtovaatteet käden ulottuville.'),
      findsOneWidget,
    );
    await advance();
    await tapLabel('Olen valmis');
    await tapLabel('Palaa ilman pistekirjausta');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Odottavat arviot'), findsNothing);
    expect(find.text('Takaisin ryhmiin'), findsOneWidget);
    for (var level = 0; level < 2; level++) {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
    expect(find.text('Päiväsi'), findsOneWidget);
    expect(
      find.text('Pienikin teko itsesi hyväksi on arvokas.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'the whole-task shortcut skips phases without moving the saved phase',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final database = LocalDatabase(NativeDatabase.memory());
      await tester.runAsync(() => database.saveCapacityVisibility(true));
      await tester.runAsync(() async {
        final now = DateTime.now();
        final day = now.toIso8601String().split('T').first;
        await database.saveDay(day, capacity: 82, quiet: false);
        final yesterday = DateTime(
          now.year,
          now.month,
          now.day - 1,
        ).toIso8601String().split('T').first;
        await database.saveDay(yesterday, capacity: 60, quiet: false);
        await database.updateCurrentCapacity(yesterday, 75);
        await database.customStatement(
          'INSERT INTO action_follow_ups (day, description, expires_at_millis, points) VALUES (?, ?, ?, ?)',
          [day, 'Aiempi teko', now.millisecondsSinceEpoch, 100],
        );
        await database.customStatement(
          'INSERT INTO action_follow_ups (day, description, expires_at_millis) VALUES (?, ?, ?)',
          [
            day,
            'Arvioitava teko',
            now.add(const Duration(hours: 12)).millisecondsSinceEpoch,
          ],
        );
        await database.customStatement(
          'UPDATE daily_choices SET balance = 100 WHERE day = ?',
          [day],
        );
        await database.recordStepCapacity(
          day: day,
          description: 'Tämän päivän teko',
          startingCapacity: 100,
          targetCapacity: 44,
        );
        await database.saveActionProgress(
          'preset:water',
          const ActionProgress(step: 2, inProgress: true),
        );
      });

      await tester.pumpWidget(NewLifeApp(database: database));
      await tester.pumpAndSettle();
      await continuePastNuppu(tester);
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Päivän lähtöarvio'), findsNothing);
      expect(find.textContaining('Käytetty'), findsNothing);
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        44,
      );
      expect(find.text('Jaksaminen nyt: 44'), findsOneWidget);
      expect(find.text('Palautunut saldoon: 18'), findsOneWidget);

      expect(find.text('Arvioitava teko'), findsNothing);
      await _selectAction(tester, 'Ruoka ja juoma', 'Juo lasillinen vettä');
      expect(find.text('Vaihe 3 / 5'), findsOneWidget);
      await tester.tap(find.text('Jatka aiemmin aloitettua tehtävää'));
      await tester.pumpAndSettle();
      final shortcut = find.widgetWithText(TextButton, 'Tein jo koko tehtävän');
      await tester.ensureVisible(shortcut);
      await tester.tap(shortcut);
      await tester.pumpAndSettle();
      expect(find.text('Vaihe 4 / 5'), findsNothing);
      final slider = find.byType(Slider);
      expect(tester.widget<Slider>(slider).max, 100);
      tester.widget<Slider>(slider).onChanged!(72);
      await tester.pumpAndSettle();
      final finish = find.widgetWithText(FilledButton, 'Merkitse tehdyksi');
      await tester.ensureVisible(finish);
      await tester.tap(finish);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Takaisin ryhmiin'), findsOneWidget);
      expect(find.text('Jaksaminen nyt: 72'), findsOneWidget);
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        72,
      );
      expect(find.text('Palautunut saldoon: 46'), findsOneWidget);

      for (var level = 0; level < 2; level++) {
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
        72,
      );
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
      expect(
        tester
            .widget<CapacityPointSlider>(find.byType(CapacityPointSlider))
            .currentMarker,
        72,
      );
      expect(find.text('Lähtökohta: 82'), findsOneWidget);
      expect(
        find.textContaining('Voit yhtä hyvin jättää sen väliin.'),
        findsNothing,
      );
      expect(
        find.text(
          'Hienosti tehty! Löysit tänään tilaa sekä tekemiselle että palautumiselle.',
        ),
        findsOneWidget,
      );
      final statistics = find.widgetWithText(OutlinedButton, 'Tilastot');
      await tester.ensureVisible(statistics);
      await tester.tap(statistics);
      await tester.pumpAndSettle();
      expect(find.text('Hyvinvointiteot').hitTestable(), findsOneWidget);
      final scrollable = find.byType(Scrollable).first;
      expect(find.text('Jaksaminen ajan mittaan'), findsOneWidget);
      expect(find.text('Päivän vaihtelut'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      for (final (title, icon, note) in [
        (
          'Muutos jaksamisessa päivän aikana',
          Icons.compare_arrows,
          'Koko tallennetulla jaksolla suunta on ollut laskeva.',
        ),
        (
          'Aktiivisuuden taso päivittäin',
          Icons.swap_vert,
          'Koko tallennetulla jaksolla suunta on ollut nouseva.',
        ),
        (
          'Jaksaminen päivän alussa',
          Icons.wb_sunny_outlined,
          'Koko tallennetulla jaksolla suunta on ollut nouseva.',
        ),
        (
          'Jaksaminen päivän lopussa',
          Icons.bedtime_outlined,
          'Koko tallennetulla jaksolla suunta on ollut laskeva.',
        ),
      ]) {
        final heading = find.text(title);
        await tester.scrollUntilVisible(
          heading.hitTestable(),
          100,
          scrollable: scrollable,
        );
        final chart = find.ancestor(of: heading, matching: find.byType(Card));
        expect(
          find.descendant(of: chart, matching: find.byIcon(icon)),
          findsOneWidget,
        );
        await tester.tap(heading);
        await tester.pumpAndSettle();
        expect(
          find.textContaining(RegExp(r"^(Keskimäärin|Viimeisin arvio):")),
          findsNothing,
        );
        expect(
          find.descendant(of: chart, matching: find.textContaining(note)),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(
                find.descendant(of: chart, matching: find.textContaining(note)),
              )
              .style
              ?.fontWeight,
          FontWeight.w600,
        );
        expect(
          find.descendant(
            of: chart,
            matching: find.text('Katkoviiva näyttää koko jakson suuntauksen.'),
          ),
          findsOneWidget,
        );
        await tester.tap(heading);
        await tester.pumpAndSettle();
      }
      final daily = find.text('Päivittäinen jaksaminen');
      await tester.scrollUntilVisible(
        daily.hitTestable(),
        100,
        scrollable: scrollable,
      );
      await tester.tap(daily);
      await tester.pumpAndSettle();
      expect(find.text('Päivän alussa: 82'), findsOneWidget);
      expect(find.text('Jaksaminen nyt: 72'), findsOneWidget);
      expect(find.text('Päivän alussa: 60'), findsOneWidget);
      expect(find.text('Päivän viimeisin arvio: 75'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsWidgets);
      await tester.tap(find.byTooltip('Näytä luvut'));
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await tester.scrollUntilVisible(
        daily.hitTestable(),
        100,
        scrollable: scrollable,
      );
      await tester.tap(daily);
      await tester.pumpAndSettle();
      final helpful = find.text('Jaksamista tukeneet teot');
      await tester.scrollUntilVisible(
        helpful.hitTestable(),
        -100,
        scrollable: scrollable,
      );
      await tester.tap(helpful);
      await tester.pumpAndSettle();
      final helpfulCard = find.ancestor(
        of: helpful,
        matching: find.byType(Card),
      );
      expect(
        find.descendant(
          of: helpfulCard,
          matching: find.text('Juo lasillinen vettä'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Jaksaminen koheni 1/1 arvioidulla kerralla.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: helpfulCard,
          matching: find.byIcon(Icons.water_drop_outlined),
        ),
        findsOneWidget,
      );
      final rankingNet = tester.widget<Text>(
        find.descendant(
          of: helpfulCard,
          matching: find.text('Keskimääräinen muutos +28,0 pistettä.'),
        ),
      );
      expect(
        rankingNet.style!.color!.g,
        greaterThan(rankingNet.style!.color!.r),
      );
      expect(
        find.textContaining('Tämä on havainto yhdeltä kerralta.'),
        findsOneWidget,
      );
      await tester.ensureVisible(helpful);
      await tester.tap(helpful);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Yhteiset viisi vaihetta'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Yhteiset viisi vaihetta'), findsOneWidget);
      expect(find.text('1. Mieti aloittamista'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Juo lasillinen vettä'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Juo lasillinen vettä'));
      await tester.tap(find.text('Juo lasillinen vettä'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Teon kokonaisvaikutus'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      final netChange = find.text('Keskimääräinen muutos +28,0 pistettä.');
      expect(netChange, findsOneWidget);
      final netColor = tester.widget<Text>(netChange).style!.color!;
      expect(netColor.g, greaterThan(netColor.r));
      await tester.runAsync(() async {
        final stats = await database.readActionStatistics();
        expect(stats.runs.single.completed, isTrue);
        expect(stats.runs.single.shortcutDelta, 28);
        expect(stats.visits.single.completed, isFalse);
      });
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      final open = find.widgetWithText(FilledButton, 'Mitä voisin tehdä?');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();

      await _selectAction(tester, 'Ruoka ja juoma', 'Juo lasillinen vettä');
      expect(find.text('Vaihe 3 / 5'), findsOneWidget);
      expect(find.text('Jatka aiemmin aloitettua tehtävää'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'nested preparations return to each action in order and remain optional',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final database = LocalDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await database.saveDay(_today(), capacity: 60, quiet: false);
      });
      await tester.pumpWidget(NewLifeApp(database: database));
      await tester.pumpAndSettle();
      await continuePastNuppu(tester);

      Future<void> tap(String label) async {
        final item = find.text(label);
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      await tap('Mitä voisin tehdä?');
      await _selectAction(tester, 'Ympäristö ja aistit', 'Vie roskat ulos');
      await tap('Mikä helpottaisi aloittamista?');
      final picker = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(DropdownButton<String>),
      );
      Future<void> addPreparation(String label) async {
        await tester.ensureVisible(picker);
        await tester.tap(picker);
        await tester.pumpAndSettle();
        final choice = find.text(label).hitTestable();
        await tester.scrollUntilVisible(
          choice,
          110,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(choice);
        await tester.pumpAndSettle();
      }

      await addPreparation('Käy suihkussa');
      expect(find.text('Käy suihkussa → Vie roskat ulos'), findsOneWidget);
      expect(
        find.text(
          'Valitse, mikä helpottaisi teon ”Käy suihkussa” aloittamista.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<DropdownButton<String>>(picker)
            .items!
            .map((item) => item.value),
        isNot(contains(anyOf('preset:trash', 'preset:shower'))),
      );
      await addPreparation('Pidä rauhallinen tauko');
      expect(
        find.text('Pidä rauhallinen tauko → Käy suihkussa → Vie roskat ulos'),
        findsOneWidget,
      );
      await tap('Tallenna ketju');
      await tap('Kokeile ensin');
      expect(find.text('Käy suihkussa'), findsOneWidget);
      await tap('Kokeile ensin');
      expect(find.text('Pidä rauhallinen tauko'), findsOneWidget);
      await tap('Tein jo koko tehtävän');
      await tap('Palaa ilman pistekirjausta');
      expect(find.text('Käy suihkussa'), findsOneWidget);
      await tap('Tein jo koko tehtävän');
      await tap('Palaa ilman pistekirjausta');
      expect(find.text('Vie roskat ulos'), findsOneWidget);
      expect(find.text('Vaihe 1 / 5'), findsOneWidget);
      expect(find.text('Kokeile ensin'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _selectAction(tester, 'Ympäristö ja aistit', 'Vie roskat ulos');
      await tap('Jatka ilman valmistelua');
      expect(find.text('Kokeile ensin'), findsNothing);
      await tap('Muokkaa valmistavaa tekoa');
      await tap('Nollaa ketju');
      expect(
        find.text('Pidä rauhallinen tauko → Käy suihkussa → Vie roskat ulos'),
        findsNothing,
      );
      await tap('Peruuta');
      await tester.runAsync(() async {
        expect(await database.readPreparation('preset:trash'), 'preset:shower');
      });
      await tap('Muokkaa valmistavaa tekoa');
      await tap('Nollaa ketju');
      await tap('Tallenna ketju');
      await tester.runAsync(() async {
        expect(await database.readPreparation('preset:trash'), isNull);
        expect(await database.readPreparation('preset:shower'), 'preset:rest');
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('statistics shows saved chains and possible links separately', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await database.saveDay(_today(), capacity: 60, quiet: false);
      await seedDemoPreparations(database, today: DateTime.now());
      await database.savePreparation('preset:shower', 'preset:rest');
    });
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    await continuePastNuppu(tester);
    final statistics = find.widgetWithText(OutlinedButton, 'Tilastot');
    await tester.ensureVisible(statistics);
    await tester.tap(statistics);
    await tester.pumpAndSettle();

    final heading = find.text('Erityisen hyvin toimivat kokonaisuudet');
    await tester.scrollUntilVisible(
      heading,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(heading);
    await tester.tap(heading);
    await tester.pumpAndSettle();

    final saved = find.text(
      'Pidä rauhallinen tauko → Käy suihkussa → Vie roskat ulos',
    );
    final possible = find.text('Pidä rauhallinen tauko → Syö ateria');
    expect(saved, findsNothing);
    expect(possible, findsNothing);
    expect(find.text('Tallennetut ketjut'), findsOneWidget);
    expect(find.text('Mahdolliset yhteydet'), findsOneWidget);
    final overview = find.text(
      'Tällaiset valinnat näyttävät parantavan oloasi erityisen paljon.',
    );
    expect(tester.widget<Text>(overview).style?.fontWeight, FontWeight.w600);
    expect(find.textContaining('4/4 kertaa, muuten 1/4 kertaa'), findsNothing);
    final card = find.ancestor(of: heading, matching: find.byType(Card));
    expect(
      find.descendant(of: card, matching: find.byType(Chip)),
      findsNWidgets(5),
    );

    await tester.tap(find.byTooltip('Näytä luvut'));
    await tester.pumpAndSettle();
    expect(saved, findsOneWidget);
    expect(possible, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byType(Chip)),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets('the speech bubble describes only the selected chart range', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ActionStatisticsPage(
          results: Future.value((
            runs: <ActionRun>[],
            visits: <ActionStepVisit>[],
          )),
          dailyHistory: Future.value([
            (day: '2026-12-28', start: 70, end: 70, activity: 0),
            (day: '2026-12-27', start: 75, end: 75, activity: 0),
            (day: '2026-11-29', start: 20, end: 20, activity: 0),
          ]),
          today: '2026-12-28',
          iconsByActionKey: const {},
          labelsByActionKey: const {},
          preparations: Future.value((
            saved: <String, String>{},
            possible: <String, PreparationSuggestion>{},
          )),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ChoiceChip preset(String label) =>
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));
    expect(preset('Koko historia').selected, isTrue);
    expect(preset('Viimeiset 7 päivää').selected, isFalse);
    expect(preset('Viimeiset 7 päivää').onSelected, isNotNull);
    expect(preset('Viime kuukausi').onSelected, isNotNull);
    expect(preset('Viimeiset 6 kk').onSelected, isNull);
    expect(preset('Viime vuosi').onSelected, isNull);
    final title = find.text('Jaksaminen päivän alussa');
    await tester.scrollUntilVisible(
      title.hitTestable(),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(title);
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'Koko tallennetulla jaksolla suunta on ollut nouseva. Jaksamisarviot olivat keskimäärin asteikon keskivaiheilla.',
      ),
      findsOneWidget,
    );
    final week = find.widgetWithText(ChoiceChip, 'Viimeiset 7 päivää');
    await tester.scrollUntilVisible(
      week.hitTestable(),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(week);

    await tester.pumpAndSettle();
    expect(preset('Viimeiset 7 päivää').selected, isTrue);
    final card = find.ancestor(of: title, matching: find.byType(Card));
    final plot = tester.widget<CapacityTrendPlot>(
      find.descendant(of: card, matching: find.byType(CapacityTrendPlot)),
    );
    expect(plot.samples.map((sample) => sample.value), [75, 70]);
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining(
          'Viimeisen seitsemän päivän aikana suunta on ollut laskeva. Jaksamisarviot olivat keskimäärin asteikon yläpäässä.',
        ),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'main-screen highlights summarize positive trends, actions and chains',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final database = await tester.runAsync(
        () => openFreshDemoDatabase(today: DateTime.now()),
      );
      await tester.pumpWidget(NewLifeApp(database: database!));
      await tester.pumpAndSettle();
      await continuePastNuppu(tester);

      expect(find.widgetWithText(OutlinedButton, 'Tilastot'), findsOneWidget);
      final highlights = find.widgetWithText(
        OutlinedButton,
        'Tilastopoiminnat',
      );
      await tester.ensureVisible(highlights);
      await tester.tap(highlights);
      await tester.pumpAndSettle();

      expect(find.text('Tilastopoiminnat'), findsOneWidget);
      expect(find.text('Myönteiset muutokset'), findsOneWidget);
      final plots = find.byType(CapacityTrendPlot);
      expect(plots, findsWidgets);
      expect(tester.widget<CapacityTrendPlot>(plots.first).trend, isNotNull);
      expect(find.textContaining('nousua.'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Jaksamista tukeneet teot'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      final action = find.textContaining(
        'aikana jaksaminen koheni keskimäärin',
      );
      expect(action, findsWidgets);
      final chain = find.text(
        'Pidä rauhallinen tauko → Syö ateria. Tämän ketjun aikana jaksaminen koheni keskimäärin selvästi (16 arviota).',
      );
      await tester.scrollUntilVisible(
        chain,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(chain, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}

Future<void> _selectAction(
  WidgetTester tester,
  String group,
  String action,
) async {
  final back = find.text('Takaisin ryhmiin');
  if (back.evaluate().isNotEmpty && find.text(group).evaluate().isEmpty) {
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pumpAndSettle();
  }
  final dropdown = find.byType(DropdownButton<String>);
  if (dropdown.evaluate().isNotEmpty) {
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(group).hitTestable());
    await tester.pumpAndSettle();
  }
  final item = find.widgetWithText(TextButton, action);
  await tester.ensureVisible(item);
  await tester.tap(item);
  await tester.pumpAndSettle();
}

String _today() => DateTime.now().toIso8601String().split('T').first;
