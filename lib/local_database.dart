import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

part 'local_database.g.dart';

class NextSteps extends Table {
  IntColumn get id => integer().customConstraint('NOT NULL CHECK (id = 1)')();
  TextColumn get description => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [NextSteps])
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
  int get schemaVersion => 1;

  Future<String?> readNextStep() async {
    final step = await select(nextSteps).getSingleOrNull();
    return step?.description;
  }

  Future<void> saveNextStep(String description) async {
    await into(nextSteps).insertOnConflictUpdate(
      NextStepsCompanion.insert(id: const Value(1), description: description),
    );
  }

  Future<void> eraseLocalData() async {
    await delete(nextSteps).go();
  }
}
