import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/data/database/kumo_database.dart';

KumoDatabase createInMemoryDatabase({DateTime Function()? clock}) {
  final database = KumoDatabase(
    NativeDatabase.memory(
      setup: (rawDb) {
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    ),
    clock,
  );
  addTearDown(database.close);
  return database;
}
