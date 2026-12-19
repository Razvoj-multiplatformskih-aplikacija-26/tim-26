import 'package:drift/drift.dart';

part 'local_database.g.dart';

class StoredCatalogs extends Table {
  TextColumn get userId => text()();
  TextColumn get contract => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

class StoredLists extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [StoredCatalogs, StoredLists, SignedInUsers])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  Future<void> clearCache() => transaction(() async {
    await delete(storedCatalogs).go();
    await delete(storedLists).go();
    await delete(signedInUsers).go();
  });
}
