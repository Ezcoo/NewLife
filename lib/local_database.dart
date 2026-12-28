import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'action_preparation.dart';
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

const defaultDarkMode = true;

class AppearancePreferences extends Table {
  IntColumn get id => integer().customConstraint('NOT NULL CHECK (id = 1)')();
  BoolColumn get darkMode => boolean()();
  BoolColumn get showCapacityPoints =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get nuppuIntroduced =>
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

class ActionRuns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get actionKey => text()();
  TextColumn get description => text()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get shortcutDelta => integer().nullable()();
  IntColumn get startedAtMillis => integer().nullable()();
  IntColumn get completedAtMillis => integer().nullable()();
  IntColumn get startingCapacity => integer().nullable()();
}

class ActionPreparations extends Table {
  TextColumn get actionKey => text()();
  TextColumn get preparationKey => text()();

  @override
  Set<Column> get primaryKey => {actionKey};
}

class ActionStepVisits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get runId => integer().references(ActionRuns, #id)();
  IntColumn get step => integer()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get delta => integer().nullable()();
}

typedef PreparationSuggestion = ({
  String key,
  bool startSmall,
  int withCompleted,
  int withAttempts,
  int withoutCompleted,
  int withoutAttempts,
});

typedef DailyCapacitySample = ({String day, int start, int end, int activity});

class ActionProgress {
  const ActionProgress({
    this.step = 0,
    this.legacyExtraSteps = const [],
    this.editedSteps = const {},
    this.inProgress = false,
  });

  final int step;
  final List<String> legacyExtraSteps;
  final Map<int, String> editedSteps;
  final bool inProgress;

  static const stepCount = 5;
  int get totalSteps => stepCount;
  bool get isFinal => step == totalSteps - 1;
}

int? recordedActionChange(ActionRun run, Iterable<ActionStepVisit> visits) {
  var change = run.shortcutDelta;
  for (final visit in visits) {
    if (visit.delta case final delta?) change = (change ?? 0) + delta;
  }
  return change;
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
    ActionRuns,
    ActionStepVisits,
    ActionPreparations,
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
  int get schemaVersion => 16;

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
        await migrator.alterTable(
          TableMigration(
            appearancePreferences,
            newColumns: [appearancePreferences.nuppuIntroduced],
          ),
        );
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
      if (from < 14) {
        await migrator.createTable(actionRuns);
        await migrator.createTable(actionStepVisits);
      }
      if (from == 14) {
        await migrator.addColumn(actionRuns, actionRuns.startedAtMillis);
        await migrator.addColumn(actionRuns, actionRuns.completedAtMillis);
        await migrator.addColumn(actionRuns, actionRuns.startingCapacity);
      }
      if (from < 15) await migrator.createTable(actionPreparations);
      if (from >= 4 && from < 16 && from != 10) {
        await migrator.addColumn(
          appearancePreferences,
          appearancePreferences.nuppuIntroduced,
        );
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

  Stream<bool> watchDarkMode() => watchAppearance().map(
    (preference) => preference?.darkMode ?? defaultDarkMode,
  );

  Future<void> saveCapacityVisibility(bool show) async {
    await transaction(() async {
      final changed = await update(
        appearancePreferences,
      ).write(AppearancePreferencesCompanion(showCapacityPoints: Value(show)));
      if (changed == 0) {
        await into(appearancePreferences).insert(
          AppearancePreferencesCompanion.insert(
            id: const Value(1),
            darkMode: defaultDarkMode,
            showCapacityPoints: Value(show),
          ),
        );
      }
    });
  }

  Future<bool> hasIntroducedNuppu() async =>
      (await select(
        appearancePreferences,
      ).getSingleOrNull())?.nuppuIntroduced ??
      false;

  Future<void> markNuppuIntroduced() => transaction(() async {
    final changed = await update(
      appearancePreferences,
    ).write(const AppearancePreferencesCompanion(nuppuIntroduced: Value(true)));
    if (changed == 0) {
      await into(appearancePreferences).insert(
        AppearancePreferencesCompanion.insert(
          id: const Value(1),
          darkMode: defaultDarkMode,
          nuppuIntroduced: const Value(true),
        ),
      );
    }
  });

  Future<List<int>> readRecentCapacityBalances({int limit = 6}) =>
      transaction(() async {
        final days =
            await (select(dailyChoices)
                  ..where((row) => row.capacity.isNotNull())
                  ..orderBy([(row) => OrderingTerm.desc(row.day)])
                  ..limit(limit))
                .get();
        return [
          for (final day in days)
            day.balance ?? await _balanceFromHistory(day.day, day.capacity),
        ];
      });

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
    final savedSteps = jsonDecode(row.extraStepsJson);
    final lastStep = ActionProgress.stepCount - 1;
    final legacyExtras = List<String>.from(
      savedSteps is List
          ? savedSteps
          : (savedSteps['legacyExtraSteps'] ?? savedSteps['extraSteps'])
                as List,
    );
    final edits = <int, String>{
      if (savedSteps is Map)
        for (final entry in (savedSteps['editedSteps'] as Map).entries)
          int.parse(entry.key as String): entry.value as String,
    };
    if (savedSteps is Map && savedSteps.containsKey('extraSteps')) {
      // Preserve the text of retired steps and move the former final edit to step five.
      for (var i = 0; i < legacyExtras.length; i++) {
        legacyExtras[i] = edits.remove(lastStep + i) ?? legacyExtras[i];
      }
      final finalEdit = edits.remove(lastStep + legacyExtras.length);
      if (finalEdit != null) edits[lastStep] = finalEdit;
    }
    return ActionProgress(
      step: math.min(row.currentStep, lastStep),
      inProgress: row.inProgress ?? row.currentStep > 0,
      legacyExtraSteps: legacyExtras,
      editedSteps: edits,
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
        extraStepsJson: jsonEncode({
          'legacyExtraSteps': progress.legacyExtraSteps,
          'editedSteps': {
            for (final entry in progress.editedSteps.entries)
              entry.key.toString(): entry.value,
          },
        }),
        inProgress: Value(progress.inProgress),
      ),
    );
  }

  Future<String?> readPreparation(String actionKey) async =>
      (await (select(
            actionPreparations,
          )..where((row) => row.actionKey.equals(actionKey))).getSingleOrNull())
          ?.preparationKey;

  Future<Map<String, String>> readPreparations() async => {
    for (final row in await select(actionPreparations).get())
      row.actionKey: row.preparationKey,
  };

  Future<void> savePreparation(String actionKey, String? preparationKey) =>
      transaction(() async {
        if (preparationKey == null) {
          await (delete(
            actionPreparations,
          )..where((row) => row.actionKey.equals(actionKey))).go();
          return;
        }
        final links = await readPreparations();
        if (createsPreparationCycle(links, actionKey, preparationKey)) {
          throw ArgumentError.value(
            preparationKey,
            'preparationKey',
            'Action preparation cannot loop.',
          );
        }
        await into(actionPreparations).insertOnConflictUpdate(
          ActionPreparationsCompanion.insert(
            actionKey: actionKey,
            preparationKey: preparationKey,
          ),
        );
      });

  Future<PreparationSuggestion?> suggestPreparation({
    required String actionKey,
    required int capacity,
    required DateTime now,
    required Set<String> candidateKeys,
  }) async {
    if (candidateKeys.isEmpty) return null;
    final bandStart = math.min(capacity ~/ 25, 3) * 25;
    final bandEnd = bandStart == 75 ? maxCapacityPoints : bandStart + 24;
    final ago = now.subtract(const Duration(days: 60)).millisecondsSinceEpoch;
    final settledBefore = now
        .subtract(const Duration(days: 1))
        .millisecondsSinceEpoch;
    final nowMillis = now.millisecondsSinceEpoch;
    final attempts =
        await (select(actionRuns)
              ..where(
                (row) =>
                    row.actionKey.equals(actionKey) &
                    row.startedAtMillis.isBetweenValues(ago, nowMillis) &
                    row.startingCapacity.isBetweenValues(bandStart, bandEnd) &
                    (row.completed.equals(true) |
                        row.startedAtMillis.isSmallerThanValue(settledBefore)),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.startedAtMillis)]))
            .get();
    if (attempts.length < 6) return null;

    final window = preparationWindow.inMilliseconds;
    final earlierActions =
        await (select(actionRuns)
              ..where(
                (row) =>
                    row.actionKey.isIn(candidateKeys) &
                    row.completedAtMillis.isBetweenValues(
                      ago - window,
                      nowMillis,
                    ),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.completedAtMillis)]))
            .get();
    final outcomes = <String, (int attempts, int completed)>{};
    final pairs = <String, List<(ActionRun, ActionRun)>>{};
    var priorIndex = 0;
    var totalCompleted = 0;
    for (final attempt in attempts) {
      if (attempt.completed) totalCompleted++;
      final began = attempt.startedAtMillis!;
      while (priorIndex < earlierActions.length &&
          earlierActions[priorIndex].completedAtMillis! <= began) {
        priorIndex++;
      }
      if (priorIndex == 0) continue;
      final prior = earlierActions[priorIndex - 1];
      if (began - prior.completedAtMillis! > window) continue;
      if (attempt.completed) {
        (pairs[prior.actionKey] ??= []).add((prior, attempt));
      }
      final (count, finished) = outcomes[prior.actionKey] ?? (0, 0);
      outcomes[prior.actionKey] = (
        count + 1,
        finished + (attempt.completed ? 1 : 0),
      );
    }

    String? best;
    var minimumLift = .25;
    for (final entry in outcomes.entries) {
      final (count, finished) = entry.value;
      final without = attempts.length - count;
      if (count < 3 || without < 3) continue;
      final lift = finished / count - (totalCompleted - finished) / without;
      if (lift < minimumLift) continue;
      minimumLift = lift;
      best = entry.key;
    }
    if (best == null) return null;
    final recentPairs = (pairs[best] ?? []).reversed.take(7).toList();
    final startSmall = await _preparationNeedsSmallStep(recentPairs, capacity);
    final (count, finished) = outcomes[best]!;
    return (
      key: best,
      startSmall: startSmall,
      withCompleted: finished,
      withAttempts: count,
      withoutCompleted: totalCompleted - finished,
      withoutAttempts: attempts.length - count,
    );
  }

  Future<bool> _preparationNeedsSmallStep(
    List<(ActionRun, ActionRun)> pairs,
    int capacity,
  ) async {
    if (pairs.length < 2) return false;
    final runIds = {
      for (final (first, next) in pairs) ...[first.id, next.id],
    };
    final visits =
        await (select(actionStepVisits)
              ..where((row) => row.runId.isIn(runIds) & row.delta.isNotNull())
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    final ratings = <int, List<int>>{};
    for (final visit in visits) {
      (ratings[visit.runId] ??= []).add(visit.delta!);
    }

    var rated = 0;
    var totalCost = 0;
    var totalChange = 0;
    for (final (first, next) in pairs) {
      final firstRatings = [...?ratings[first.id], ?first.shortcutDelta];
      final nextRatings = [...?ratings[next.id], ?next.shortcutDelta];
      if (firstRatings.isEmpty || nextRatings.isEmpty) continue;
      var change = 0;
      var peakCost = 0;
      for (final delta in [...firstRatings, ...nextRatings]) {
        change += delta;
        peakCost = math.max(peakCost, -change);
      }
      rated++;
      totalCost += peakCost;
      totalChange += change;
    }
    if (rated < 2) return false;
    final averageCost = totalCost / rated;
    return averageCost > capacity ||
        (totalChange < 0 && averageCost >= capacity / 2);
  }

  Future<void> markStartedAfterPreparation(int run, DateTime startedAt) async {
    await (update(actionRuns)..where((row) => row.id.equals(run))).write(
      ActionRunsCompanion(
        startedAtMillis: Value(startedAt.millisecondsSinceEpoch),
      ),
    );
  }

  Future<({int run, int visit})> trackActionStep({
    required String actionKey,
    required String description,
    required int step,
    bool resume = false,
    int? runId,
    int? startingCapacity,
    DateTime? startedAt,
  }) async {
    return transaction(() async {
      final existing =
          runId ??
          (resume
              ? (await (select(actionRuns)
                          ..where(
                            (row) =>
                                row.actionKey.equals(actionKey) &
                                row.completed.equals(false),
                          )
                          ..orderBy([(row) => OrderingTerm.desc(row.id)])
                          ..limit(1))
                        .getSingleOrNull())
                    ?.id
              : null);
      final run =
          existing ??
          await into(actionRuns).insert(
            ActionRunsCompanion.insert(
              actionKey: actionKey,
              description: description,
              startingCapacity: Value(startingCapacity),
              startedAtMillis: Value(startedAt?.millisecondsSinceEpoch),
            ),
          );
      if (resume && runId == null && existing != null) {
        final lastVisit =
            await (select(actionStepVisits)
                  ..where((row) => row.runId.equals(run))
                  ..orderBy([(row) => OrderingTerm.desc(row.id)])
                  ..limit(1))
                .getSingleOrNull();
        if (lastVisit != null &&
            !lastVisit.completed &&
            lastVisit.step == step) {
          return (run: run, visit: lastVisit.id);
        }
      }
      return (run: run, visit: await trackStepVisit(run, step));
    });
  }

  Future<int> trackStepVisit(int run, int step) =>
      into(actionStepVisits)
          .insert(ActionStepVisitsCompanion.insert(runId: run, step: step));

  Future<void> finishTrackedStep(int visit, int? delta) async {
    await (update(
      actionStepVisits,
    )..where((row) => row.id.equals(visit))).write(
      ActionStepVisitsCompanion(
        completed: const Value(true),
        delta: Value(delta),
      ),
    );
  }

  Future<void> finishTrackedAction(
    int run, {
    int? shortcutDelta,
    DateTime? completedAt,
  }) async {
    await (update(actionRuns)..where((row) => row.id.equals(run))).write(
      ActionRunsCompanion(
        completed: const Value(true),
        shortcutDelta: Value(shortcutDelta),
        completedAtMillis: Value(completedAt?.millisecondsSinceEpoch),
      ),
    );
  }

  Future<({List<ActionRun> runs, List<ActionStepVisit> visits})>
  readActionStatistics() => transaction(
    () async => (
      runs: await (select(
        actionRuns,
      )..orderBy([(row) => OrderingTerm.asc(row.id)])).get(),
      visits: await (select(
        actionStepVisits,
      )..orderBy([(row) => OrderingTerm.asc(row.id)])).get(),
    ),
  );

  Future<List<DailyCapacitySample>>
  readDailyCapacityHistory() => transaction(() async {
    final days =
        await (select(dailyChoices)
              ..where((row) => row.capacity.isNotNull())
              ..orderBy([(row) => OrderingTerm.desc(row.day)]))
            .get();
    if (days.isEmpty) return [];
    final dates = selectOnly(dailyChoices)
      ..addColumns([dailyChoices.day])
      ..where(dailyChoices.capacity.isNotNull());

    final stepActivity = spendingEntries.points.abs().sum();
    final stepNet = spendingEntries.points.sum();
    final steps =
        await (selectOnly(spendingEntries)
              ..addColumns([spendingEntries.day, stepActivity, stepNet])
              ..where(spendingEntries.day.isInQuery(dates))
              ..groupBy([spendingEntries.day]))
            .get();
    final followUpActivity = actionFollowUps.points.abs().sum();
    final followUpNet = actionFollowUps.points.sum();
    final followUps =
        await (selectOnly(actionFollowUps)
              ..addColumns([actionFollowUps.day, followUpActivity, followUpNet])
              ..where(actionFollowUps.day.isInQuery(dates))
              ..groupBy([actionFollowUps.day]))
            .get();
    final activity = <String, int>{};
    final net = <String, int>{};
    for (final row in steps) {
      final day = row.read(spendingEntries.day)!;
      activity[day] = row.read(stepActivity) ?? 0;
      net[day] = -(row.read(stepNet) ?? 0);
    }
    for (final row in followUps) {
      final day = row.read(actionFollowUps.day)!;
      activity[day] = (activity[day] ?? 0) + (row.read(followUpActivity) ?? 0);
      net[day] = (net[day] ?? 0) + (row.read(followUpNet) ?? 0);
    }
    return [
      for (final day in days)
        (
          day: day.day,
          start: day.capacity!,
          end:
              day.balance ??
              (day.capacity! + (net[day.day] ?? 0)).clamp(0, maxCapacityPoints),
          activity: activity[day.day] ?? 0,
        ),
    ];
  });

  Future<void> eraseLocalData() async {
    await transaction(() async {
      await delete(actionStepVisits).go();
      await delete(actionRuns).go();
      await delete(actionPreparations).go();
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
