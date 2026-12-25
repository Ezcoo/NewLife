import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_life/local_database.dart';
import 'package:new_life/suggestion.dart';

void main() {
  test(
    'learns from feedback and keeps daily choices, pauses and erasure local',
    () async {
      final directory = await Directory.systemTemp.createTemp('new_life_test');
      final file = File('${directory.path}/new_life.sqlite');
      var database = LocalDatabase(NativeDatabase(file));
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });

      const day = '2026-12-24';
      Future<String?> suggest(int? capacity) async => chooseSuggestion(
        activities: await database.readActivities(),
        reflections: await database.readReflections(),
        capacity: capacity,
      )?.description;

      await database.saveActivity(description: 'Take a quiet break', effort: 1);
      await database.saveActivity(description: 'Ask for help', effort: 2);
      final options = await database.readActivities();
      await database.saveDarkMode(true);
      await database.saveActionProgress(
        'preset:rest',
        const ActionProgress(step: 2, extraSteps: ['Himmennä valoja']),
      );
      expect(await suggest(0), isNull);
      expect(await suggest(null), 'Take a quiet break');

      await database.recordReflection(
        activityId: options.first.id,
        benefit: -1,
        effort: 1,
        startingDifficulty: null,
        day: day,
        capacity: 50,
      );
      await database.close();

      database = LocalDatabase(NativeDatabase(file));
      expect(await database.watchDarkMode().first, isTrue);
      final progress = await database.readActionProgress('preset:rest');
      expect(progress.step, 2);
      expect(progress.extraSteps, ['Himmennä valoja']);
      expect((await database.readActionProgress('preset:water')).step, 0);
      expect((await database.readDay(day))?.capacity, 50);
      expect((await database.readDay(day))?.quiet, isTrue);
      expect(await database.readDay('2026-12-25'), isNull);
      expect(await suggest(33), isNull);
      expect(await suggest(50), 'Ask for help');

      await database.recordReflection(
        activityId: options.last.id,
        benefit: 1,
        effort: 3,
        startingDifficulty: 1,
        day: day,
        capacity: 50,
      );
      expect(await suggest(50), isNull);
      expect(await suggest(75), 'Ask for help');
      final reflection = (await database.readReflections()).first;
      await database.reportDelayedDifficulty(reflection.id, options.last.id);
      expect(await suggest(75), isNull);
      expect((await database.readReflections()).first.feltWorseLater, isTrue);

      await database.eraseLocalData();
      await database.close();
      database = LocalDatabase(NativeDatabase(file));
      expect(await database.watchDarkMode().first, isFalse);
      final erasedProgress = await database.readActionProgress('preset:rest');
      expect(erasedProgress.step, 0);
      expect(erasedProgress.extraSteps, isEmpty);
      expect(await database.readActivities(), isEmpty);
      expect(await database.readReflections(), isEmpty);
      expect(await database.readDay(day), isNull);
    },
  );

  test(
    'migrates daily capacity without changing pauses or unset entries',
    () async {
      final database = LocalDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE daily_choices (
          day TEXT PRIMARY KEY NOT NULL,
          capacity INTEGER,
          quiet INTEGER NOT NULL DEFAULT 0
        );
        INSERT INTO daily_choices VALUES ('none', 0, 0), ('little', 1, 0),
          ('some', 2, 1), ('more', 3, 0), ('unset', NULL, 0);
        PRAGMA user_version = 2;
      ''');
          },
        ),
      );
      addTearDown(database.close);
      expect((await database.readDay('none'))?.capacity, 0);
      expect((await database.readDay('little'))?.capacity, 25);
      final some = await database.readDay('some');
      expect(some?.capacity, 50);
      expect(some?.quiet, isTrue);
      expect((await database.readDay('more'))?.capacity, 75);
      expect((await database.readDay('unset'))?.capacity, isNull);
    },
  );

  test(
    'upgrades the starter database and waits for an effort rating',
    () async {
      final database = LocalDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE next_steps (id INTEGER PRIMARY KEY, description TEXT NOT NULL);
        INSERT INTO next_steps VALUES (1, 'Make tea');
        PRAGMA user_version = 1;
      ''');
          },
        ),
      );
      addTearDown(database.close);
      final activity = (await database.readActivities()).single;
      expect(activity.description, 'Make tea');
      expect(activity.expectedEffort, isNull);
      expect(
        chooseSuggestion(activities: [activity], reflections: [], capacity: 3),
        isNull,
      );
    },
  );
  test('keeps task spending per day and enforces the saved capacity', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const day = '2026-12-24';
    Future<void> spend(int points) => database.spendPoints(
      day: day,
      description: 'Juo lasillinen vettä',
      points: points,
    );

    await expectLater(spend(1), throwsStateError);
    await database.saveDay(day, capacity: 20, quiet: false);
    await spend(13);
    await expectLater(spend(8), throwsStateError);
    await spend(7);
    expect(await database.readSpentPoints(day), 20);
    expect(await database.readSpentPoints('2026-12-25'), 0);

    await database.saveDay(day, capacity: null, quiet: false);
    expect(await database.readSpentPoints(day), 20);
    await database.eraseLocalData();
    expect(await database.readSpentPoints(day), 0);
  });
}
