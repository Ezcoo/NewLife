import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/capacity_slider.dart';
import 'package:new_life/local_database.dart';
import 'package:new_life/main.dart';

void main() {
  testWidgets('a self-care option becomes eligible after the user saves it', (
    tester,
  ) async {
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() => database.saveCapacityVisibility(true));
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();

    final add = find.widgetWithText(OutlinedButton, 'Lisää vaihtoehto');
    final open = find.widgetWithText(FilledButton, 'Mitä voisin tehdä?');
    expect(add, findsNothing);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    expect(
      find.text('Päivän jaksamisarviota ei ole tallennettu.'),
      findsOneWidget,
    );
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('Harjaa hampaat'), findsOneWidget);
    expect(find.text('Käy suihkussa'), findsOneWidget);
    final shower = find.widgetWithText(SimpleDialogOption, 'Käy suihkussa');
    expect(
      find.descendant(of: shower, matching: find.byIcon(Icons.shower_outlined)),
      findsOneWidget,
    );
    await tester.tap(find.text('Juo lasillinen vettä'));
    await tester.pumpAndSettle();

    final save = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton && widget.tooltip == 'Tallenna vaihtoehto',
    );
    expect(tester.widget<IconButton>(save).onPressed, isNull);
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vähän').last);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Yksi vaihtoehto'), findsOneWidget);
    expect(find.text('Juo lasillinen vettä'), findsWidgets);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
    expect(find.text('Juo lasillinen vettä'), findsNothing);

    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.text('Juo lasillinen vettä'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'lists actions directly and counts points only for logged tasks',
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
      final title = find.text('Parannetaan vointiasi');
      expect(title, findsOneWidget);
      final centerX = tester.getCenter(find.byType(Scaffold)).dx;
      expect(tester.getCenter(title).dx, closeTo(centerX, .01));
      expect(
        tester
            .getCenter(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'))
            .dx,
        closeTo(centerX, .01),
      );

      final slider = tester.getRect(find.byType(Slider));
      await tester.tapAt(slider.centerRight - const Offset(2, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tallenna arvio'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
      await tester.pumpAndSettle();
      final heart = find.byWidgetPredicate(
        (widget) => widget is CapacityHeart && widget.size == 72,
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
        tester.getCenter(find.text('Jaksamista nyt: 100')).dy,
        lessThan(endpointY),
      );
      expect(find.textContaining('Käytetty'), findsNothing);
      final marker = find
          .descendant(of: budget, matching: find.byIcon(Icons.circle))
          .last;
      final initialMarkerX = tester.getCenter(marker).dx;
      expect(find.byType(Slider), findsNothing);
      final dropdown = find.byType(DropdownButton<String>);
      final entries = tester.widget<DropdownButton<String>>(dropdown).items!;
      expect(
        entries.map((entry) => entry.value),
        containsAll([
          'Syö ateria',
          'Käy vessassa',
          'Lepää hetki makuulla',
          'Pyydä apua yhteen asiaan',
        ]),
      );
      final dropdownField = find.byType(DropdownButtonFormField<String>);
      expect(tester.getCenter(dropdownField).dx, closeTo(centerX, .01));
      expect(
        tester.getSize(dropdown).width,
        lessThan(tester.getSize(find.byType(SingleChildScrollView)).width - 48),
      );
      Future<void> select(String option) async {
        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        if (option == 'Juo lasillinen vettä') {
          expect(
            find.byIcon(Icons.water_drop_outlined).hitTestable(),
            findsOneWidget,
          );
        }
        await tester.tap(find.text(option).hitTestable().last);
        await tester.pumpAndSettle();
      }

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
      expect(find.text('Jaksamista nyt: 100'), findsOneWidget);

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
      expect(find.text('Jaksamista nyt: 93'), findsOneWidget);
      expect(find.text('Jaksamista nyt: 93'), findsOneWidget);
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

      await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
      await tester.pumpAndSettle();
      expect(find.text('Jaksamista nyt: 93'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('lets the user add a phase, advance, and step back', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() => database.saveCapacityVisibility(true));
    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
    await tester.pumpAndSettle();

    Future<void> openShower() async {
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Käy suihkussa').hitTestable().last);
      await tester.pumpAndSettle();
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
    expect(find.text('Mieti aloittamista'), findsOneWidget);
    expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
    expect(tester.widgetList<Card>(find.byType(Card)), hasLength(1));
    await tapLabel('Lisää välivaihe');
    await tester.enterText(find.byType(TextField), 'Käy kylpyhuoneessa hetken');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tallenna välivaihe'));
    await tester.pumpAndSettle();
    expect(find.text('Vaihe 1 / 6'), findsOneWidget);

    await advance();
    expect(find.text('Kuvittele koko teko'), findsOneWidget);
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
    expect(find.text('Käy kylpyhuoneessa hetken'), findsOneWidget);
    await advance();
    expect(find.text('Kokeile koko tekoa'), findsOneWidget);
    expect(
      find.text('Käy suihkussa omaan tahtiisi. Voit pitää sen lyhyenä.'),
      findsOneWidget,
    );

    await tapLabel('Palaa aiempaan vaiheeseen');
    expect(find.text('Vaihe 5 / 6'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Käytetty'), findsNothing);
    await openShower();
    expect(find.text('Vaihe 5 / 6'), findsOneWidget);
    expect(find.text('Käy kylpyhuoneessa hetken'), findsOneWidget);
    await advance();
    await tapLabel('Olen valmis');
    await tapLabel('Palaa ilman pistekirjausta');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Odottavat arviot'), findsNothing);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets('the final step can restore capacity without another question', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = LocalDatabase(NativeDatabase.memory());
    await tester.runAsync(() => database.saveCapacityVisibility(true));
    await tester.runAsync(() async {
      final now = DateTime.now();
      final day = now.toIso8601String().split('T').first;
      await database.saveDay(day, capacity: 82, quiet: false);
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
        const ActionProgress(step: 4),
      );
    });

    await tester.pumpWidget(NewLifeApp(database: database));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mitä voisin tehdä?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Päivän lähtöarvio'), findsNothing);
    expect(find.textContaining('Käytetty'), findsNothing);
    expect(
      tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
      44,
    );
    expect(find.text('Jaksamista nyt: 44'), findsOneWidget);
    expect(find.text('Palautunut saldoon: 18'), findsOneWidget);

    expect(find.text('Arvioitava teko'), findsNothing);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juo lasillinen vettä').hitTestable().last);
    await tester.pumpAndSettle();
    expect(find.text('Vaihe 5 / 5'), findsOneWidget);
    await tester.tap(find.text('Olen valmis'));
    await tester.pumpAndSettle();
    final slider = find.byType(Slider);
    expect(tester.widget<Slider>(slider).max, 100);
    tester.widget<Slider>(slider).onChanged!(72);
    await tester.pumpAndSettle();
    final finish = find.widgetWithText(FilledButton, 'Merkitse tehdyksi');
    await tester.ensureVisible(finish);
    await tester.tap(finish);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    expect(find.text('Jaksamista nyt: 72'), findsOneWidget);
    expect(
      tester.widget<CapacityHeart>(find.byType(CapacityHeart)).capacity,
      72,
    );
    expect(find.text('Palautunut saldoon: 46'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
