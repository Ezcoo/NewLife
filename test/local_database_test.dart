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
      await database.saveCapacityVisibility(false);
      await database.saveActionProgress(
        'preset:rest',
        const ActionProgress(
          step: 2,
          legacyExtraSteps: ['Himmennä valoja'],
          inProgress: true,
        ),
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
      expect(
        (await database.watchAppearance().first)?.showCapacityPoints,
        isFalse,
      );
      final progress = await database.readActionProgress('preset:rest');
      expect(progress.step, 2);
      expect(progress.inProgress, isTrue);
      expect(progress.legacyExtraSteps, ['Himmennä valoja']);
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
      expect(erasedProgress.legacyExtraSteps, isEmpty);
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
    Future<void> spend(int start, int target) => database.recordStepCapacity(
      day: day,
      description: 'Juo lasillinen vettä',
      startingCapacity: start,
      targetCapacity: target,
    );

    await expectLater(spend(1, 0), throwsStateError);
    await database.saveDay(day, capacity: 20, quiet: false);
    await spend(20, 7);
    expect(await database.readCapacityBalance(day), 7);
    await expectLater(spend(7, 101), throwsRangeError);
    await spend(7, 0);
    expect(await database.readCapacityBalance(day), 0);
    expect(await database.readSpentPoints(day), 20);
    expect(await database.readSpentPoints('2026-12-25'), 0);

    await database.saveDay(day, capacity: null, quiet: false);
    expect(await database.readSpentPoints(day), 20);
    await database.eraseLocalData();
    expect(await database.readSpentPoints(day), 0);
  });
  test(
    'suggests a preparation only after repeated comparable outcomes',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final now = DateTime.utc(2026, 12, 28);
      Future<PreparationSuggestion?> suggest(int capacity) =>
          database.suggestPreparation(
            actionKey: 'preset:trash',
            capacity: capacity,
            now: now,
            candidateKeys: {'preset:shower'},
          );

      for (var index = 0; index < 6; index++) {
        final start = now.subtract(Duration(days: index + 2));
        if (index.isEven) {
          final shower = await database.trackActionStep(
            actionKey: 'preset:shower',
            description: 'Käy suihkussa',
            step: 0,
            startingCapacity: 60,
            startedAt: start.subtract(const Duration(hours: 1)),
          );
          await database.finishTrackedAction(
            shower.run,
            shortcutDelta: -50,
            completedAt: start.subtract(const Duration(minutes: 30)),
          );
        }
        final trash = await database.trackActionStep(
          actionKey: 'preset:trash',
          description: 'Vie roskat ulos',
          step: 0,
          startingCapacity: 60,
          startedAt: start,
        );
        if (index.isEven) {
          await database.finishTrackedAction(
            trash.run,
            shortcutDelta: -15,
            completedAt: start.add(const Duration(minutes: 10)),
          );
        }
        if (index < 5) expect(await suggest(60), isNull);
      }
      expect(await suggest(60), (
        key: 'preset:shower',
        startSmall: true,
        withCompleted: 3,
        withAttempts: 3,
        withoutCompleted: 0,
        withoutAttempts: 3,
      ));
      expect(await suggest(30), isNull);
      expect(await database.readPreparation('preset:trash'), isNull);
      await database.savePreparation('preset:trash', 'preset:shower');
      expect(await database.readPreparation('preset:trash'), 'preset:shower');
      await database.savePreparation('preset:shower', 'preset:rest');
      await expectLater(
        database.savePreparation('preset:rest', 'preset:trash'),
        throwsArgumentError,
      );
      expect(await database.readPreparation('preset:rest'), isNull);
      await database.eraseLocalData();
      expect(await database.readPreparation('preset:trash'), isNull);
    },
  );
  test('returns the full recorded daily capacity history', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    for (var index = 0; index < 45; index++) {
      final day = DateTime.utc(
        2026,
        1,
        index + 1,
      ).toIso8601String().split('T').first;
      await database.saveDay(day, capacity: 50 + index, quiet: false);
    }
    await database.updateCurrentCapacity('2026-01-01', 42);
    final days = await database.readDailyCapacityHistory();
    expect(days, hasLength(45));
    expect(days.first.day, '2026-02-14');
    expect(days.last, (day: '2026-01-01', start: 50, end: 42, activity: 0));
  });
  test('normalizes an older custom plan to five steps', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.customStatement(
      'INSERT INTO action_phase_plans (action_key, current_step, extra_steps_json, in_progress) VALUES (?, ?, ?, ?)',
      [
        'preset:rest',
        5,
        '{"extraSteps":["Himmennä valoja"],"editedSteps":{"0":"Istu hetkeksi","4":"Sammuta valot","5":"Lepää rauhassa"}}',
        1,
      ],
    );
    final progress = await database.readActionProgress('preset:rest');
    expect(progress.totalSteps, 5);
    expect(progress.step, 4);
    expect(progress.isFinal, isTrue);
    expect(progress.editedSteps, {0: 'Istu hetkeksi', 4: 'Lepää rauhassa'});
    expect(progress.legacyExtraSteps, ['Sammuta valot']);
    await database.saveActionProgress('preset:rest', progress);
    final reopened = await database.readActionProgress('preset:rest');
    expect(reopened.editedSteps, progress.editedSteps);
    expect(reopened.legacyExtraSteps, progress.legacyExtraSteps);
  });
  test('step ratings can spend or restore capacity without changing the saved check-in', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const day = '2026-12-24';
    await database.saveDay(day, capacity: 80, quiet: false);
    await database.recordStepCapacity(
      day: day,
      description: 'First step',
      startingCapacity: 80,
      targetCapacity: 60,
    );
    expect(await database.readCapacityBalance(day), 60);
    await database.recordStepCapacity(
      day: day,
      description: 'Second step',
      startingCapacity: 60,
      targetCapacity: 90,
    );
    expect(await database.readCapacityBalance(day), 90);
    expect(await database.readProducedPoints(day), 30);
    expect(await database.readSpentPoints(day), 20);
    expect(await database.readCapacityBalance('2026-12-25'), 0);
    expect((await database.readDay(day))?.capacity, 80);
  });
  test(
    'upgrades an appearance setting with points hidden by default',
    () async {
      final database = LocalDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE appearance_preferences (
          id INTEGER PRIMARY KEY,
          dark_mode INTEGER NOT NULL
        );
        INSERT INTO appearance_preferences VALUES (1, 1);
        CREATE TABLE action_follow_ups (
          id INTEGER PRIMARY KEY,
          day TEXT NOT NULL,
          description TEXT NOT NULL,
          expires_at_millis INTEGER NOT NULL,
          points INTEGER,
          rating_percent INTEGER
        );
        CREATE TABLE action_phase_plans (
          action_key TEXT PRIMARY KEY NOT NULL,
          current_step INTEGER NOT NULL,
          extra_steps_json TEXT NOT NULL
        );
        PRAGMA user_version = 9;
      ''');
          },
        ),
      );
      addTearDown(database.close);
      final original = await database.watchAppearance().first;
      expect(original?.darkMode, isTrue);
      expect(original?.showCapacityPoints, isFalse);

      await database.saveCapacityVisibility(true);
      await database.saveDarkMode(false);
      final updated = await database.watchAppearance().first;
      expect(updated?.darkMode, isFalse);
      expect(updated?.showCapacityPoints, isTrue);
    },
  );
  test(
    'preserves the prior saved visibility choice when changing the default',
    () async {
      final database = LocalDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE appearance_preferences (
          id INTEGER PRIMARY KEY,
          dark_mode INTEGER NOT NULL,
          show_capacity_points INTEGER NOT NULL DEFAULT 1
        );
        INSERT INTO appearance_preferences VALUES (1, 1, 1);
        CREATE TABLE action_follow_ups (
          id INTEGER PRIMARY KEY,
          day TEXT NOT NULL,
          description TEXT NOT NULL,
          expires_at_millis INTEGER NOT NULL,
          points INTEGER,
          rating_percent INTEGER
        );
        CREATE TABLE action_phase_plans (
          action_key TEXT PRIMARY KEY NOT NULL,
          current_step INTEGER NOT NULL,
          extra_steps_json TEXT NOT NULL
        );
        PRAGMA user_version = 10;
      ''');
          },
        ),
      );
      addTearDown(database.close);
      expect(
        (await database.watchAppearance().first)?.showCapacityPoints,
        isTrue,
      );
      await (database.delete(database.appearancePreferences)).go();
      await database.saveDarkMode(false);
      expect(
        (await database.watchAppearance().first)?.showCapacityPoints,
        isFalse,
      );
    },
  );
}
