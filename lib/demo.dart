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
  final support = await getApplicationSupportDirectory();
  final file = File(
    path.join(support.path, 'new_life_demo', 'newlife_demo.sqlite'),
  );
  final database = await openDemoDatabase(file, today: DateTime.now());
  runApp(NewLifeApp(database: database));
}

Future<LocalDatabase> openDemoDatabase(
  File file, {
  required DateTime today,
}) async {
  final exists = await file.exists();
  await file.parent.create(recursive: true);
  final database = LocalDatabase(NativeDatabase(file));
  if (!exists) {
    try {
      await seedDemoHistory(database, today: today);
    } catch (_) {
      await database.close();
      rethrow;
    }
  }
  return database;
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
