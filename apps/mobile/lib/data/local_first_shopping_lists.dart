import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstShoppingLists
    implements ShoppingListFeed, ShoppingListRepository {
  LocalFirstShoppingLists({
    required this.repository,
    required this.sender,
    required this.database,
    required this.user,
    this.retryAfter = const Duration(seconds: 15),
  });

  final ShoppingListRepository repository;
  final ListOperationSender sender;
  final LocalDatabase database;
  final UserId user;
  final Duration retryAfter;

  Future<void> _lastCall = Future.value();
  Future<void>? _nextSend;
  Future<void>? _nextRefresh;
  Timer? _retry;
  bool _closed = false;

  @override
  Stream<ListsSnapshot> watch() => database
      .customSelect(
        'SELECT 1',
        readsFrom: {
          database.storedCatalogs,
          database.storedLists,
          database.outbox,
        },
      )
      .watch()
      .asyncMap((_) => _snapshot())
      .where((snapshot) => snapshot != null)
      .cast<ListsSnapshot>();

  @override
  Future<void> refresh() => _nextRefresh ??= _inOrder(() async {
    _nextRefresh = null;
    try {
      await _sendQueue();
    } on RepositoryException catch (error) {
      if (error.failure != RepositoryFailure.serverError) rethrow;
    }
    await _fetch();
  });

  Future<void> send() => _nextSend ??= _inOrder(() async {
    _nextSend = null;
    try {
      if (await _sendQueue()) await _fetch();
    } on RepositoryException {
      return;
    }
  });

  @override
  Future<void> acknowledge(String operationKey) async {
    await (database.delete(database.outbox)..where(
          (row) =>
              row.idempotencyKey.equals(operationKey) & row.problem.isNotNull(),
        ))
        .go();
  }

  @override
  Future<void> close() async {
    _closed = true;
    _retry?.cancel();
  }

  @override
  Future<List<ShoppingList>> getLists() => repository.getLists();

  @override
  Future<Catalog> getCatalog() => repository.getCatalog();

  @override
  Future<Result<ShoppingList>> newList(String name) async =>
      _keep(await repository.newList(name));

  @override
  Future<Result<ShoppingList>> moveTo(
    ShoppingListId listId,
    ShoppingListStatus status,
  ) => _inOrder(() async {
    if (await _sendQueue()) {
      await _fetch();
      throw const RepositoryException(
        'A waiting change was rejected',
        failure: RepositoryFailure.refused,
      );
    }
    return _keep(await repository.moveTo(listId, status));
  });

  @override
  Future<Result<ShoppingList>> addProduct(
    ShoppingListId listId,
    ProductId productId,
    int quantity,
  ) => _enqueue(
    AddProduct(listId: listId, productId: productId, quantity: quantity),
  );

  @override
  Future<Result<ShoppingList>> markBought(
    ShoppingListId listId,
    ProductId productId,
    bool bought,
  ) => _enqueue(
    MarkBought(listId: listId, productId: productId, bought: bought),
  );

  @override
  Future<Result<PriceEntry>> sendPriceReport({
    required ProductId productId,
    required StoreId storeId,
    required int price,
  }) => repository.sendPriceReport(
    productId: productId,
    storeId: storeId,
    price: price,
  );

  Future<Result<ShoppingList>> _enqueue(ListOperation operation) async {
    final result = await database.transaction(() async {
      final snapshot = await _snapshot();
      final list = snapshot?.lists
          .where((candidate) => candidate.id == operation.listId)
          .firstOrNull;
      if (snapshot == null || list == null || !await _signedIn()) {
        return const Failure<ShoppingList>(NotFound());
      }
      final changed = applyOperation(
        list,
        operation,
        products: snapshot.catalog.products,
        by: user,
      );
      if (changed is Success<ShoppingList>) {
        await database
            .into(database.outbox)
            .insert(
              OutboxCompanion.insert(
                idempotencyKey: _newKey(),
                userId: user.value,
                listId: operation.listId.value,
                productId: operation.productId.value,
                change: jsonEncode(_changeToJson(operation)),
              ),
            );
      }
      return changed;
    });
    if (result is Success<ShoppingList>) unawaited(send());
    return result;
  }

  Future<bool> _sendQueue() async {
    var rejected = false;
    try {
      while (!_closed) {
        final next = await _next();
        if (next == null) break;
        if (!await _sendOne(next)) rejected = true;
      }
    } finally {
      await _retryLater();
    }
    return rejected;
  }

  Future<bool> _sendOne(OutboxData next) async {
    try {
      final answer = await sender.send(
        _operation(next),
        idempotencyKey: next.idempotencyKey,
      );
      switch (answer) {
        case Success(value: final list):
          await database.transaction(() async {
            await (database.delete(
              database.outbox,
            )..where((row) => row.id.equals(next.id))).go();
            await _store(list);
          });
          return true;
        case Failure(:final error):
          await _reject(next, error.toProblem());
      }
    } on RepositoryException catch (error) {
      if (error.failure != RepositoryFailure.refused) rethrow;
      await _reject(
        next,
        ProblemDto(status: 400, code: 'refused', title: error.message),
      );
    }
    return false;
  }

  Future<void> _reject(OutboxData row, ProblemDto problem) async {
    await (database.update(database.outbox)
          ..where((candidate) => candidate.id.equals(row.id)))
        .write(OutboxCompanion(problem: Value(jsonEncode(problem.toJson()))));
  }

  Future<void> _retryLater() async {
    _retry?.cancel();
    if (_closed || await _next() == null) return;
    _retry = Timer(retryAfter, () => refresh().ignore());
  }

  Future<OutboxData?> _next() async {
    if (!await _signedIn()) return null;
    return (database.select(database.outbox)
          ..where((row) => row.userId.equals(user.value) & row.problem.isNull())
          ..orderBy([(row) => OrderingTerm.asc(row.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> _fetch() async {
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

  Future<ListsSnapshot?> _snapshot() => database.transaction(() async {
    final stored = await (database.select(
      database.storedCatalogs,
    )..where((row) => row.userId.equals(user.value))).getSingleOrNull();
    if (stored == null) return null;
    final catalog = _catalogFromJson(_object(stored.contract));
    final rows =
        await (database.select(database.storedLists)
              ..where((row) => row.userId.equals(user.value))
              ..orderBy([(row) => OrderingTerm.asc(row.rowId)]))
            .get();
    final queue =
        await (database.select(database.outbox)
              ..where((row) => row.userId.equals(user.value))
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    final pending = [
      for (final row in queue)
        if (row.problem == null) _operation(row),
    ];
    return ListsSnapshot(
      lists: [
        for (final row in rows)
          _withPending(
            ShoppingListDto.fromJson(_object(row.contract)).toDomain(),
            pending,
            catalog.products,
          ),
      ],
      catalog: catalog,
      refreshedAt: stored.refreshedAt,
      pending: pending,
      rejections: [
        for (final row in queue)
          if (row.problem case final problem?)
            RejectedOperation(
              key: row.idempotencyKey,
              operation: _operation(row),
              reason: ProblemDto.fromJson(_object(problem)).toDomainError(),
            ),
      ],
    );
  });

  ShoppingList _withPending(
    ShoppingList list,
    List<ListOperation> pending,
    List<Product> products,
  ) {
    var current = list;
    for (final operation in pending) {
      if (operation.listId != list.id) continue;
      final result = applyOperation(
        current,
        operation,
        products: products,
        by: user,
      );
      if (result case Success(:final value)) current = value;
    }
    return current;
  }

  Future<Result<ShoppingList>> _keep(Result<ShoppingList> result) async {
    if (result case Success(:final value)) {
      await database.transaction(() => _store(value));
    }
    return result;
  }

  Future<void> _store(ShoppingList list) async {
    if (!await _signedIn()) return;
    await database
        .into(database.storedLists)
        .insertOnConflictUpdate(_row(list));
  }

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

  Future<T> _inOrder<T>(Future<T> Function() call) {
    final result = _lastCall.then((_) => call());
    _lastCall = result.then((_) {}, onError: (_) {});
    return result;
  }

  static String _newKey() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  static Map<String, Object?> _changeToJson(ListOperation operation) =>
      switch (operation) {
        AddProduct(:final quantity) => {'add': quantity},
        MarkBought(:final bought) => {'bought': bought},
      };

  static ListOperation _operation(OutboxData row) {
    final listId = ShoppingListId(row.listId);
    final productId = ProductId(row.productId);
    return switch (_object(row.change)) {
      {'add': final int quantity} => AddProduct(
        listId: listId,
        productId: productId,
        quantity: quantity,
      ),
      {'bought': final bool bought} => MarkBought(
        listId: listId,
        productId: productId,
        bought: bought,
      ),
      _ => throw FormatException('Unknown change', row.change),
    };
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
