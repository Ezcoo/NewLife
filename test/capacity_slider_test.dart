import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:new_life/capacity_slider.dart';
import 'package:new_life/l10n/app_localizations.dart';

void main() {
  testWidgets('sets and clears capacity across the full slider range', (
    tester,
  ) async {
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
    expect(find.text('Ei arvioitu'), findsOneWidget);

    final bounds = tester.getRect(slider);
    await tester.tapAt(bounds.centerLeft + const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(capacity, 0);

    await tester.dragFrom(
      bounds.centerLeft + const Offset(24, 0),
      Offset(bounds.width - 26, 0),
    );
    await tester.pumpAndSettle();
    expect(capacity, 100);
    expect(find.text('100 / 100'), findsOneWidget);

    await tester.tap(find.text('Tyhjennä arvio'));
    await tester.pumpAndSettle();
    expect(capacity, isNull);
    expect(find.text('Ei arvioitu'), findsOneWidget);
  });
}
