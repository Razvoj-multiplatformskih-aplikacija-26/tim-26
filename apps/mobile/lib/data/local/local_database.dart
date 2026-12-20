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

class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get userId => text()();
  TextColumn get listId => text()();
  TextColumn get productId => text()();
  TextColumn get change => text()();
  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [StoredCatalogs, StoredLists, SignedInUsers, Outbox])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(outbox);
    },
  );

  Future<void> clearCache() => transaction(() async {
    await delete(storedCatalogs).go();
    await delete(storedLists).go();
    await delete(signedInUsers).go();
  });
}
