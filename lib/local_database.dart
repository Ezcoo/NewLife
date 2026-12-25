import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

part 'local_database.g.dart';

class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get description => text()();
  IntColumn get expectedEffort => integer().nullable()();
  BoolColumn get paused => boolean().withDefault(const Constant(false))();
}

class Reflections extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get activityId => integer().references(Activities, #id)();
  IntColumn get benefit => integer().nullable()();
  IntColumn get effort => integer().nullable()();
  IntColumn get startingDifficulty => integer().nullable()();
  BoolColumn get feltWorseLater =>
      boolean().withDefault(const Constant(false))();
}

class DailyChoices extends Table {
  TextColumn get day => text()();
  IntColumn get capacity => integer().nullable()();
  BoolColumn get quiet => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {day};
}

class AppearancePreferences extends Table {
  IntColumn get id => integer().customConstraint('NOT NULL CHECK (id = 1)')();
  BoolColumn get darkMode => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

class SpendingEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  TextColumn get description => text()();
  IntColumn get points => integer()();
}

class ActionPhasePlans extends Table {
  TextColumn get actionKey => text()();
  IntColumn get currentStep => integer()();
  TextColumn get extraStepsJson => text()();

  @override
  Set<Column> get primaryKey => {actionKey};
}

class ActionProgress {
  const ActionProgress({this.step = 0, this.extraSteps = const []});

  final int step;
  final List<String> extraSteps;

  int get totalSteps => 5 + extraSteps.length;
  bool get isFinal => step == totalSteps - 1;
}

@DriftDatabase(
  tables: [
    Activities,
    Reflections,
    DailyChoices,
    AppearancePreferences,
    SpendingEntries,
    ActionPhasePlans,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  LocalDatabase.open()
    : this(
        LazyDatabase(() async {
          final support = await getApplicationSupportDirectory();
          final directory = await Directory(path.join(support.path, 'new_life'))
              .create(recursive: true);
          if (Platform.isIOS || Platform.isMacOS) {
            await const MethodChannel('new_life/local_storage')
                .invokeMethod<void>('excludeFromBackup', directory.path);
          }
          return NativeDatabase.createInBackground(
            File(path.join(directory.path, 'new_life.sqlite')),
            setup: (database) => database.execute('PRAGMA secure_delete = ON'),
          );
        }),
      );

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(activities);
        await migrator.createTable(reflections);
        await migrator.createTable(dailyChoices);
        await customStatement(
          'INSERT INTO activities (description) SELECT description FROM next_steps',
        );
        await customStatement('DROP TABLE next_steps');
      }
      if (from == 2) {
        await customStatement(
          'UPDATE daily_choices SET capacity = capacity * 25 '
          'WHERE capacity BETWEEN 0 AND 3',
        );
      }
      if (from < 4) {
        await migrator.createTable(appearancePreferences);
      }
      if (from < 5) {
        await migrator.createTable(spendingEntries);
      }
      if (from < 6) {
        await migrator.createTable(actionPhasePlans);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<DailyChoice?> readDay(String day) => (select(
    dailyChoices,
  )..where((row) => row.day.equals(day))).getSingleOrNull();

  Future<void> saveDay(
    String day, {
    required int? capacity,
    required bool quiet,
  }) async {
    await into(dailyChoices).insertOnConflictUpdate(
      DailyChoicesCompanion.insert(
        day: day,
        capacity: Value(capacity),
        quiet: Value(quiet),
      ),
    );
  }

  Future<void> saveActivity({
    int? id,
    required String description,
    required int effort,
  }) async {
    if (id == null) {
      await into(activities).insert(
        ActivitiesCompanion.insert(
          description: description,
          expectedEffort: Value(effort),
        ),
      );
    } else {
      await (update(activities)..where((row) => row.id.equals(id))).write(
        ActivitiesCompanion(
          description: Value(description),
          expectedEffort: Value(effort),
        ),
      );
    }
  }

  Future<void> setPaused(int id, bool paused) async {
    await (update(activities)..where((row) => row.id.equals(id))).write(
      ActivitiesCompanion(paused: Value(paused)),
    );
  }

  Future<void> recordReflection({
    required int activityId,
    required int? benefit,
    required int? effort,
    required int? startingDifficulty,
    required String day,
    required int? capacity,
  }) async {
    await transaction(() async {
      await into(reflections).insert(
        ReflectionsCompanion.insert(
          activityId: activityId,
          benefit: Value(benefit),
          effort: Value(effort),
          startingDifficulty: Value(startingDifficulty),
        ),
      );
      await saveDay(day, capacity: capacity, quiet: true);
    });
  }

  Future<void> reportDelayedDifficulty(int reflectionId, int activityId) async {
    await transaction(() async {
      await (update(reflections)..where((row) => row.id.equals(reflectionId)))
          .write(const ReflectionsCompanion(feltWorseLater: Value(true)));
      await setPaused(activityId, true);
    });
  }

  Future<List<Activity>> readActivities() =>
      (select(activities)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

  Future<List<Reflection>> readReflections() => (select(
    reflections,
  )..orderBy([(row) => OrderingTerm.desc(row.id)])).get();

  Stream<bool> watchDarkMode() =>
      select(appearancePreferences)
          .watchSingleOrNull()
          .map((preference) => preference?.darkMode ?? false);

  Future<void> saveDarkMode(bool darkMode) async {
    await into(appearancePreferences).insertOnConflictUpdate(
      AppearancePreferencesCompanion.insert(
        id: const Value(1),
        darkMode: darkMode,
      ),
    );
  }

  Future<int> readSpentPoints(String day) async {
    final total = spendingEntries.points.sum();
    final query = selectOnly(spendingEntries)
      ..addColumns([total])
      ..where(spendingEntries.day.equals(day));
    return (await query.getSingle()).read(total) ?? 0;
  }

  Future<void> spendPoints({
    required String day,
    required String description,
    required int points,
  }) async {
    await transaction(() async {
      final capacity = (await readDay(day))?.capacity;
      final spent = await readSpentPoints(day);
      if (capacity == null ||
          points < 0 ||
          points > (capacity - spent).clamp(0, 100)) {
        throw StateError(
          'The task cost is outside the available daily budget.',
        );
      }
      await into(spendingEntries).insert(
        SpendingEntriesCompanion.insert(
          day: day,
          description: description,
          points: points,
        ),
      );
    });
  }

  Future<ActionProgress> readActionProgress(String key) async {
    final row = await (select(
      actionPhasePlans,
    )..where((plan) => plan.actionKey.equals(key))).getSingleOrNull();
    if (row == null) return const ActionProgress();
    return ActionProgress(
      step: row.currentStep,
      extraSteps: List<String>.from(jsonDecode(row.extraStepsJson) as List),
    );
  }

  Future<void> saveActionProgress(String key, ActionProgress progress) async {
    if (progress.step < 0 || progress.step >= progress.totalSteps) {
      throw RangeError.range(progress.step, 0, progress.totalSteps - 1, 'step');
    }
    await into(actionPhasePlans).insertOnConflictUpdate(
      ActionPhasePlansCompanion.insert(
        actionKey: key,
        currentStep: progress.step,
        extraStepsJson: jsonEncode(progress.extraSteps),
      ),
    );
  }

  Future<void> eraseLocalData() async {
    await transaction(() async {
      await delete(reflections).go();
      await delete(activities).go();
      await delete(dailyChoices).go();
      await delete(spendingEntries).go();
      await delete(actionPhasePlans).go();
      await delete(appearancePreferences).go();
    });
  }
}
