import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_life/demo.dart';
import 'package:new_life/local_database.dart';

void main() {
  test(
    'demo history covers 30 days with varied ratings and completion',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await seedDemoHistory(database, today: DateTime(2026, 12, 27));

      final days = await database.readDailyCapacityHistory();
      expect(days, hasLength(30));
      expect(days.first.day, '2026-12-27');
      expect(days.last.day, '2026-11-28');
      expect(days.any((day) => day.end > day.start), isTrue);
      expect(days.any((day) => day.end < day.start), isTrue);
      expect(days.map((day) => day.activity).toSet().length, greaterThan(10));

      final stats = await database.readActionStatistics();
      expect(stats.runs.map((run) => run.actionKey).toSet(), hasLength(5));
      expect(stats.runs.any((run) => run.completed), isTrue);
      expect(stats.runs.any((run) => !run.completed), isTrue);
      expect(stats.visits.map((visit) => visit.step).toSet(), hasLength(5));
      expect(
        stats.visits.any((visit) => visit.completed && visit.delta == null),
        isTrue,
      );
    },
  );
  test('demo database keeps changes and does not reseed on reopen', () async {
    final directory = await Directory.systemTemp.createTemp(
      'newlife_demo_test_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/demo/newlife_demo.sqlite');
    final today = DateTime(2026, 12, 27);
    final first = await openDemoDatabase(file, today: today);
    try {
      await first.updateCurrentCapacity('2026-12-27', 23);
    } finally {
      await first.close();
    }

    final reopened = await openDemoDatabase(file, today: DateTime(2027, 1, 1));
    addTearDown(reopened.close);
    expect(await reopened.readCapacityBalance('2026-12-27'), 23);
    expect(await reopened.readDay('2027-01-01'), isNull);
    expect(await reopened.readDailyCapacityHistory(), hasLength(30));
  });
}
