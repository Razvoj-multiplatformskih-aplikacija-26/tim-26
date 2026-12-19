import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstShoppingLists implements ShoppingListFeed {
  const LocalFirstShoppingLists({
    required this.repository,
    required this.database,
    required this.user,
  });

  final ShoppingListRepository repository;
  final LocalDatabase database;
  final UserId user;

  @override
  Stream<ListsSnapshot> watch() {
    final catalogs = database.storedCatalogs;
    final lists = database.storedLists;
    final query =
        database.select(catalogs).join([
            leftOuterJoin(lists, lists.userId.equalsExp(catalogs.userId)),
          ])
          ..where(catalogs.userId.equals(user.value))
          ..orderBy([OrderingTerm.asc(lists.rowId)]);
    return query.watch().where((rows) => rows.isNotEmpty).map((rows) {
      final catalog = rows.first.readTable(catalogs);
      return ListsSnapshot(
        lists: [
          for (final row in rows)
            if (row.readTableOrNull(lists) case final list?)
              ShoppingListDto.fromJson(_object(list.contract)).toDomain(),
        ],
        catalog: _catalogFromJson(_object(catalog.contract)),
        refreshedAt: catalog.refreshedAt,
      );
    });
  }

  @override
  Future<void> refresh() async {
    final lists = await repository.getLists();
    final catalog = await repository.getCatalog();
    await database.transaction(() async {
      if (!await _signedIn()) return;
      await database.delete(database.storedLists).go();
      await database.batch(
        (batch) => batch.insertAll(database.storedLists, [
          for (final list in lists) _row(list),
        ]),
      );
      await database
          .into(database.storedCatalogs)
          .insertOnConflictUpdate(
            StoredCatalogsCompanion.insert(
              userId: user.value,
              contract: jsonEncode(_catalogToJson(catalog)),
              refreshedAt: DateTime.now(),
            ),
          );
    });
  }

  @override
  Future<void> save(ShoppingList list) => database.transaction(() async {
    if (!await _signedIn()) return;
    await database
        .into(database.storedLists)
        .insertOnConflictUpdate(_row(list));
  });

  StoredListsCompanion _row(ShoppingList list) => StoredListsCompanion.insert(
    id: list.id.value,
    userId: user.value,
    contract: jsonEncode(list.toDto().toJson()),
  );

  Future<bool> _signedIn() async {
    final signedIn = await (database.select(
      database.signedInUsers,
    )..where((row) => row.id.equals(user.value))).getSingleOrNull();
    return signedIn != null;
  }

  static Map<String, Object?> _catalogToJson(Catalog catalog) => {
    'catalog': catalogToDto(catalog.products, catalog.stores).toJson(),
    'prices': [for (final price in catalog.prices) price.toDto().toJson()],
  };

  static Catalog _catalogFromJson(Map<String, Object?> json) => catalogFromDto(
    CatalogDto.fromJson(jsonObject(json['catalog'])),
    [for (final price in jsonObjects(json, 'prices')) PriceDto.fromJson(price)],
  );

  static Map<String, Object?> _object(String json) =>
      jsonObject(jsonDecode(json));
}
