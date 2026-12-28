import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'capacity_points.dart';
import 'l10n/app_localizations_fi.dart';
import 'local_database.dart';
import 'main.dart' show NewLifeApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final today = DateTime.now();
  const fresh = bool.fromEnvironment('NEWLIFE_FRESH_DEMO');
  final database = fresh
      ? await openFreshDemoDatabase(today: today)
      : await _openInstalledDemo(today);
  runApp(NewLifeApp(database: database));
}

Future<LocalDatabase> _openInstalledDemo(DateTime today) async {
  final support = await getApplicationSupportDirectory();
  final file = File(
    path.join(support.path, 'new_life_demo', 'newlife_demo.sqlite'),
  );
  return openDemoDatabase(file, today: today);
}

Future<LocalDatabase> openFreshDemoDatabase({required DateTime today}) async {
  final database = LocalDatabase(NativeDatabase.memory());
  try {
    await seedDemoHistory(database, today: today);
    await seedDemoPreparations(database, today: today);
    return database;
  } catch (_) {
    await database.close();
    rethrow;
  }
}

Future<LocalDatabase> openDemoDatabase(
  File file, {
  required DateTime today,
}) async {
  final exists = await file.exists();
  await file.parent.create(recursive: true);
  final database = LocalDatabase(NativeDatabase(file));
  try {
    if (!exists) await seedDemoHistory(database, today: today);
    await seedDemoPreparations(database, today: today);
  } catch (_) {
    await database.close();
    rethrow;
  }
  return database;
}

Future<void> seedDemoPreparations(
  LocalDatabase database, {
  required DateTime today,
}) {
  const sampleMarker =
      0x4e4c444d; // Marks this example set in the demo file only.
  final strings = AppLocalizationsFi();
  return database.transaction(() async {
    final marker = await database
        .customSelect('PRAGMA application_id')
        .getSingle();
    if (marker.read<int>('application_id') == sampleMarker) return;

    if (await database.readPreparation('preset:trash') == null) {
      await database.savePreparation('preset:trash', 'preset:shower');
    }

    // Each capacity band has four meal attempts after a rest and four without.
    // Time slots are spaced apart so the preceding rest only matches its own meal.
    const capacities = [15, 40, 65, 90];
    for (var index = 0; index < 8; index++) {
      for (var band = 0; band < capacities.length; band++) {
        final mealTime = DateTime.utc(
          today.year,
          today.month,
          today.day - 10 + index,
          2 + band * 6,
        );
        final prepared = index.isEven;
        if (prepared) {
          final rest = await database.trackActionStep(
            actionKey: 'preset:rest',
            description: strings.selfCareRest,
            step: 0,
            startingCapacity: capacities[band],
            startedAt: mealTime.subtract(const Duration(minutes: 45)),
          );
          await database.finishTrackedAction(
            rest.run,
            shortcutDelta: 4,
            completedAt: mealTime.subtract(const Duration(minutes: 25)),
          );
        }
        final meal = await database.trackActionStep(
          actionKey: 'preset:meal',
          description: strings.selfCareMeal,
          step: 0,
          startingCapacity: capacities[band],
          startedAt: mealTime,
        );
        if (prepared || index == 7) {
          await database.finishTrackedAction(
            meal.run,
            shortcutDelta: prepared ? 7 : -6,
            completedAt: mealTime.add(const Duration(minutes: 20)),
          );
        }
      }
    }
    await database.customStatement('PRAGMA application_id = $sampleMarker');
  });
}

Future<void> seedDemoHistory(
  LocalDatabase database, {
  required DateTime today,
}) {
  final random = math.Random(30);
  final strings = AppLocalizationsFi();
  final actions = [
    (key: 'preset:water', title: strings.selfCareWater, effect: 2),
    (key: 'preset:shower', title: strings.selfCareShower, effect: -3),
    (key: 'preset:rest', title: strings.selfCareRest, effect: 4),
    (key: 'preset:meal', title: strings.selfCareMeal, effect: 1),
    (key: 'preset:freshAir', title: strings.selfCareFreshAir, effect: 0),
  ];

  return database.transaction(() async {
    for (var index = 0; index < 30; index++) {
      final date = DateTime(today.year, today.month, today.day - 29 + index);
      final day = date.toIso8601String().split('T').first;
      final wave = (15 * math.sin(index * .62)).round();
      var remaining = (38 + index + wave + random.nextInt(13)).clamp(
        0,
        maxCapacityPoints,
      );
      await database.saveDay(day, capacity: remaining, quiet: false);

      final attempts = 2 + random.nextInt(4);
      final dailyBias = 2 * math.sin(index * .46 + .8);
      for (var attempt = 0; attempt < attempts; attempt++) {
        final action = actions[(index + attempt) % actions.length];
        final tracked = await database.trackActionStep(
          actionKey: action.key,
          description: action.title,
          step: 0,
        );
        final completedSteps = random.nextInt(5) == 0
            ? 1 + random.nextInt(ActionProgress.stepCount - 1)
            : ActionProgress.stepCount;
        var visit = tracked.visit;
        for (var step = 0; step < ActionProgress.stepCount; step++) {
          if (step > 0) {
            visit = await database.trackStepVisit(tracked.run, step);
          }
          if (step == completedSteps) break;

          int? delta;
          if (random.nextInt(8) != 0) {
            final effect = step < 2 ? action.effect ~/ 2 : action.effect;
            final target =
                (remaining + effect + dailyBias.round() + random.nextInt(9) - 4)
                    .clamp(0, maxCapacityPoints);
            delta = target - remaining;
            await database.recordStepCapacity(
              day: day,
              description: action.title,
              startingCapacity: remaining,
              targetCapacity: target,
            );
            remaining = target;
          }
          await database.finishTrackedStep(visit, delta);
        }
        if (completedSteps == ActionProgress.stepCount) {
          await database.finishTrackedAction(tracked.run);
        }
      }
    }
  });
}
