import 'package:drift/drift.dart';

QueryExecutor openKumoDatabaseConnection({String fileName = 'kumo.sqlite'}) {
  return LazyDatabase(
    () async => throw UnsupportedError(
      'La base SQLite locale n’est pas disponible sur cette plateforme.',
    ),
  );
}

QueryExecutor openInMemoryKumoDatabaseConnection() {
  return LazyDatabase(
    () async => throw UnsupportedError(
      'La base SQLite en mémoire n’est pas disponible sur cette plateforme.',
    ),
  );
}
