import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'capacity_points.dart';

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
  IntColumn get balance => integer().nullable()();
  BoolColumn get quiet => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {day};
}

class AppearancePreferences extends Table {
  IntColumn get id => integer().customConstraint('NOT NULL CHECK (id = 1)')();
  BoolColumn get darkMode => boolean()();
  BoolColumn get showCapacityPoints =>
      boolean().withDefault(const Constant(false))();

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
  BoolColumn get inProgress => boolean().nullable()();

  @override
  Set<Column> get primaryKey => {actionKey};
}

class ActionFollowUps extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  TextColumn get description => text()();
  IntColumn get expiresAtMillis => integer()();
  IntColumn get points => integer().nullable()();
  IntColumn get ratingPercent => integer().nullable()();
  IntColumn get reviewedCapacity => integer().nullable()();
}

class ActionProgress {
  const ActionProgress({
    this.step = 0,
    this.extraSteps = const [],
    this.inProgress = false,
  });

  final int step;
  final List<String> extraSteps;
  final bool inProgress;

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
    ActionFollowUps,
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
  int get schemaVersion => 13;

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
      if (from < 7) {
        await migrator.createTable(actionFollowUps);
      }
      if (from >= 2 && from < 8) {
        await migrator.addColumn(dailyChoices, dailyChoices.balance);
      }
      if (from >= 7 && from < 9) {
        await migrator.addColumn(
          actionFollowUps,
          actionFollowUps.ratingPercent,
        );
      }
      if (from >= 4 && from < 10) {
        await migrator.addColumn(
          appearancePreferences,
          appearancePreferences.showCapacityPoints,
        );
      }
      if (from == 10) {
        await migrator.alterTable(TableMigration(appearancePreferences));
      }
      if (from >= 7 && from < 12) {
        await migrator.addColumn(
          actionFollowUps,
          actionFollowUps.reviewedCapacity,
        );
      }
      if (from >= 6 && from < 13) {
        await migrator.addColumn(actionPhasePlans, actionPhasePlans.inProgress);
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
    if (capacity != null) {
      RangeError.checkValueInInterval(
        capacity,
        0,
        maxCapacityPoints,
        'capacity',
      );
    }
    await transaction(() async {
      final current = await readDay(day);
      final balance = current?.capacity != capacity
          ? Value(await _balanceFromHistory(day, capacity))
          : const Value<int?>.absent();
      await into(dailyChoices).insertOnConflictUpdate(
        DailyChoicesCompanion.insert(
          day: day,
          capacity: Value(capacity),
          balance: balance,
          quiet: Value(quiet),
        ),
      );
    });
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

  Stream<AppearancePreference?> watchAppearance() =>
      select(appearancePreferences).watchSingleOrNull();

  Stream<bool> watchDarkMode() =>
      watchAppearance().map((preference) => preference?.darkMode ?? false);

  Future<void> saveCapacityVisibility(bool show) async {
    await transaction(() async {
      final changed = await update(
        appearancePreferences,
      ).write(AppearancePreferencesCompanion(showCapacityPoints: Value(show)));
      if (changed == 0) {
        await into(appearancePreferences).insert(
          AppearancePreferencesCompanion.insert(
            id: const Value(1),
            darkMode: false,
            showCapacityPoints: Value(show),
          ),
        );
      }
    });
  }

  Future<void> saveDarkMode(bool darkMode) async {
    await into(appearancePreferences).insertOnConflictUpdate(
      AppearancePreferencesCompanion.insert(
        id: const Value(1),
        darkMode: darkMode,
      ),
    );
  }

  Future<int> readSpentPoints(String day) async =>
      math.min(maxCapacityPoints, await _readSpentTotal(day));

  Future<int> _readSpentTotal(String day) async =>
      await _readStepTotal(day, costs: true) -
      await _readFollowUpTotal(day, positive: false);

  Future<({int spent, int restored, bool hasRecordedAction})>
  readActionCapacityTotals(String day) async {
    final recorded =
        await (select(spendingEntries)
              ..where((row) => row.day.equals(day))
              ..limit(1))
            .getSingleOrNull();
    return (
      spent: await _readSpentTotal(day),
      restored: await _readRestoredTotal(day),
      hasRecordedAction: recorded != null,
    );
  }

  Future<void> recordActionWithoutCapacity(
    String day,
    String description,
  ) async {
    await into(spendingEntries).insert(
      SpendingEntriesCompanion.insert(
        day: day,
        description: description,
        points: 0,
      ),
    );
  }

  Future<int> _readStepTotal(String day, {bool? costs}) async {
    final total = spendingEntries.points.sum();
    final query = selectOnly(spendingEntries)
      ..addColumns([total])
      ..where(spendingEntries.day.equals(day));
    if (costs != null) {
      query.where(
        costs
            ? spendingEntries.points.isBiggerThanValue(0)
            : spendingEntries.points.isSmallerThanValue(0),
      );
    }
    return (await query.getSingle()).read(total) ?? 0;
  }

  Future<int> _balanceFromHistory(String day, int? capacity) async {
    final used = await _readStepTotal(day);
    final earned = await _readFollowUpTotal(day);
    return ((capacity ?? 0) + earned - used).clamp(0, maxCapacityPoints);
  }

  Future<int> readCapacityBalance(String day) async {
    final daily = await readDay(day);
    return daily?.balance ?? await _balanceFromHistory(day, daily?.capacity);
  }

  Future<void> _saveCapacityBalance(String day, int balance) async {
    await into(dailyChoices).insertOnConflictUpdate(
      DailyChoicesCompanion.insert(day: day, balance: Value(balance)),
    );
  }

  Future<void> updateCurrentCapacity(String day, int capacity) async {
    RangeError.checkValueInInterval(capacity, 0, maxCapacityPoints, 'capacity');
    await transaction(() async {
      if ((await readDay(day))?.capacity == null) {
        throw StateError('A capacity check-in is required before adjustment.');
      }
      await _saveCapacityBalance(day, capacity);
    });
  }

  Future<void> recordStepCapacity({
    required String day,
    required String description,
    required int startingCapacity,
    required int targetCapacity,
  }) async {
    RangeError.checkValueInInterval(
      targetCapacity,
      0,
      maxCapacityPoints,
      'targetCapacity',
    );
    await transaction(() async {
      if ((await readDay(day))?.capacity == null) {
        throw StateError('A capacity check-in is required before spending.');
      }
      final balance = await readCapacityBalance(day);
      if (balance != startingCapacity) {
        throw StateError(
          'The daily capacity changed while recording the task.',
        );
      }
      // Positive entries spend capacity; negative entries restore it.
      final points = balance - targetCapacity;
      await into(spendingEntries).insert(
        SpendingEntriesCompanion.insert(
          day: day,
          description: description,
          points: points,
        ),
      );
      await _saveCapacityBalance(day, targetCapacity);
    });
  }

  Future<int> readProducedPoints(String day) async =>
      math.min(maxCapacityPoints, await _readRestoredTotal(day));

  Future<int> _readRestoredTotal(String day) async =>
      await _readFollowUpTotal(day, positive: true) -
      await _readStepTotal(day, costs: false);

  Future<int> _readFollowUpTotal(String day, {bool? positive}) async {
    final total = actionFollowUps.points.sum();
    final query = selectOnly(actionFollowUps)
      ..addColumns([total])
      ..where(actionFollowUps.day.equals(day));
    if (positive != null) {
      query.where(
        positive
            ? actionFollowUps.points.isBiggerThanValue(0)
            : actionFollowUps.points.isSmallerThanValue(0),
      );
    }
    return (await query.getSingle()).read(total) ?? 0;
  }

  Future<ActionProgress> readActionProgress(String key) async {
    final row = await (select(
      actionPhasePlans,
    )..where((plan) => plan.actionKey.equals(key))).getSingleOrNull();
    if (row == null) return const ActionProgress();
    return ActionProgress(
      step: row.currentStep,
      inProgress: row.inProgress ?? row.currentStep > 0,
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
        inProgress: Value(progress.inProgress),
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
      await delete(actionFollowUps).go();
      await delete(appearancePreferences).go();
    });
  }
}
