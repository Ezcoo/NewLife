import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_life/local_database.dart';

void main() {
  test(
    'saves, replaces and erases the next step across database opens',
    () async {
      final directory = await Directory.systemTemp.createTemp('new_life_test');
      final file = File('${directory.path}/new_life.sqlite');
      var database = LocalDatabase(NativeDatabase(file));
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });

      expect(await database.readNextStep(), isNull);
      await database.saveNextStep('Take a short walk');
      await database.close();

      database = LocalDatabase(NativeDatabase(file));
      expect(await database.readNextStep(), 'Take a short walk');
      await database.saveNextStep('Make tea');
      expect(await database.readNextStep(), 'Make tea');
      await database.eraseLocalData();
      await database.close();

      database = LocalDatabase(NativeDatabase(file));
      expect(await database.readNextStep(), isNull);
    },
  );
}
