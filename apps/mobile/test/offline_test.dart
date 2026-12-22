import 'dart:async';

import 'package:cartmap_mobile/data/demo_data.dart';
import 'package:cartmap_mobile/data/fake_shopping_list_repository.dart';
import 'package:cartmap_mobile/data/local/local_database.dart';
import 'package:cartmap_mobile/data/local_first_sessions.dart';
import 'package:cartmap_mobile/data/local_first_shopping_lists.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:use_cases/use_cases.dart';

const unreachable = RepositoryException(
  'offline',
  failure: RepositoryFailure.unreachable,
);

final shopper = User(id: currentUserId, name: 'Kupac', role: Role.shopper);
final otherShopper = User(
  id: UserId('u3'),
  name: 'Drugi kupac',
  role: Role.shopper,
);
final weekly = ShoppingListId('l1');
final bakery = ShoppingListId('l7');
final trip = ShoppingListId('l8');
final milk = ProductId('mleko');
final bread = ProductId('hleb');
final oil = ProductId('ulje');
final coffee = ProductId('kafa');

final class FakeServerSessions implements SessionRepository {
  bool reachable = true;
  User user = shopper;

  @override
  Future<User?> logIn({
    required String username,
    required String password,
  }) async => user;

  @override
  Future<User?> current() async {
    if (!reachable) throw unreachable;
    return user;
  }

  @override
  Future<void> logOut() async {
    if (!reachable) throw unreachable;
  }

  @override
  Stream<void> get expirations => const Stream.empty();
}

final class FakeServerChanges implements ListOperationSender {
  FakeServerChanges(this.server);

  final FakeShoppingListRepository server;
  bool reachable = true;
  bool losesAnswers = false;
  final sent = <String>[];
  final _applied = <String>{};

  @override
  Future<Result<ShoppingList>> send(
    ListOperation operation, {
    required String idempotencyKey,
  }) async {
    if (!reachable) throw unreachable;
    sent.add(idempotencyKey);
    final Result<ShoppingList> result;
    if (_applied.contains(idempotencyKey)) {
      result = Success(await serverList(server, operation.listId));
    } else {
      result = switch (operation) {
        AddProduct(:final listId, :final productId, :final quantity) =>
          await server.addProduct(listId, productId, quantity),
        MarkBought(:final listId, :final productId, :final bought) =>
          await server.markBought(listId, productId, bought),
      };
      if (result is Success) _applied.add(idempotencyKey);
    }
    if (losesAnswers) throw unreachable;
    return result;
  }
}

Future<ShoppingList> serverList(
  FakeShoppingListRepository server,
  ShoppingListId id,
) async => (await server.getLists()).firstWhere((list) => list.id == id);

ShoppingItem? itemOf(ShoppingList list, ProductId product) =>
    list.items.where((item) => item.product.id == product).firstOrNull;

const version1 = [
  'CREATE TABLE "stored_catalogs" ("user_id" TEXT NOT NULL, '
      '"contract" TEXT NOT NULL, "refreshed_at" INTEGER NOT NULL, '
      'PRIMARY KEY ("user_id"))',
  'CREATE TABLE "stored_lists" ("id" TEXT NOT NULL, "user_id" TEXT NOT NULL, '
      '"contract" TEXT NOT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "signed_in_users" ("id" TEXT NOT NULL, '
      '"contract" TEXT NOT NULL, PRIMARY KEY ("id"))',
  'INSERT INTO "stored_lists" VALUES (\'l1\', \'u1\', \'{}\')',
];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LocalDatabase database;
  late FakeServerSessions sessionServer;
  late LocalFirstSessions sessions;
  late FakeShoppingListRepository server;
  late FakeServerChanges changes;
  late LocalFirstShoppingLists lists;

  LocalFirstShoppingLists listsFor(User user) => LocalFirstShoppingLists(
    repository: server,
    sender: changes,
    database: database,
    user: user.id,
  );

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    sessionServer = FakeServerSessions();
    sessions = LocalFirstSessions(remote: sessionServer, database: database);
    server = FakeShoppingListRepository(latency: Duration.zero);
    changes = FakeServerChanges(server);
    lists = listsFor(shopper);
    await sessions.logIn(username: 'kupac1', password: 'cartmap-demo');
    await lists.refresh();
  });

  tearDown(() async {
    await lists.close();
    await database.close();
  });

  Future<ListsSnapshot> stored() => lists.watch().first;

  Future<ShoppingList> storedList(ShoppingListId id) async =>
      (await stored()).lists.firstWhere((list) => list.id == id);

  Future<bool> nothingLeftOnThePhone() async =>
      (await database.select(database.storedCatalogs).get()).isEmpty &&
      (await database.select(database.storedLists).get()).isEmpty &&
      (await database.select(database.signedInUsers).get()).isEmpty;

  test(
    'the last lists stay readable when the server cannot be reached',
    () async {
      server.failNextRequest = true;
      await expectLater(lists.refresh(), throwsA(isA<RepositoryException>()));

      final snapshot = await stored();
      expect(snapshot.lists, hasLength(10));
      expect(snapshot.catalog.products, isNotEmpty);
    },
  );

  test('a shopper who was signed in opens the app without a network', () async {
    sessionServer.reachable = false;

    expect(await sessions.current(), shopper);
  });

  test('a change made without network shows at once, waits in the queue and reaches the server later', () async {
    changes.reachable = false;

    final result = await lists.markBought(bakery, bread, true);
    await lists.send();

    expect(result, isA<Success<ShoppingList>>());
    expect(itemOf(await storedList(bakery), bread)!.bought, isTrue);
    expect((await stored()).pending, hasLength(1));
    expect(itemOf(await serverList(server, bakery), bread)!.bought, isFalse);

    changes.reachable = true;
    await lists.refresh();

    expect((await stored()).pending, isEmpty);
    expect(itemOf(await serverList(server, bakery), bread)!.bought, isTrue);
  });

  test('the queue survives closing the app and sends with the key it got when the change was made', () async {
    changes.reachable = false;
    await lists.markBought(bakery, bread, true);
    await lists.send();
    final queued = (await database.select(database.outbox).get()).single;
    await lists.close();

    changes.reachable = true;
    lists = listsFor(shopper);
    await lists.refresh();

    expect(changes.sent, [queued.idempotencyKey]);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('an answer lost on the way is sent again with the same key and the quantity grows only once', () async {
    final before = itemOf(await serverList(server, weekly), milk)!.quantity;
    changes.losesAnswers = true;

    await lists.addProduct(weekly, milk, 4);
    await lists.send();
    expect((await stored()).pending, hasLength(1));

    changes.losesAnswers = false;
    await lists.refresh();

    expect(changes.sent, hasLength(2));
    expect(changes.sent.toSet(), hasLength(1));
    expect(
      itemOf(await serverList(server, weekly), milk)!.quantity,
      before + 4,
    );
    expect(itemOf(await storedList(weekly), milk)!.quantity, before + 4);
    expect((await stored()).pending, isEmpty);
  });

  test('what another member added while the shopper was offline is added up with the waiting change', () async {
    final before = itemOf(await serverList(server, bakery), bread)!.quantity;
    changes.reachable = false;
    await lists.addProduct(bakery, bread, 3);
    await lists.send();

    await server.addProduct(bakery, bread, 2);
    changes.reachable = true;
    await lists.refresh();

    expect(
      itemOf(await serverList(server, bakery), bread)!.quantity,
      before + 5,
    );
    expect(itemOf(await storedList(bakery), bread)!.quantity, before + 5);
  });

  test('a change the server refuses leaves the queue, takes the server state and stays as a notice', () async {
    changes.reachable = false;
    await lists.addProduct(bakery, oil, 1);
    await lists.send();
    expect(itemOf(await storedList(bakery), oil), isNotNull);

    await server.moveTo(bakery, ShoppingListStatus.completed);
    changes.reachable = true;
    await lists.refresh();

    final snapshot = await stored();
    expect(snapshot.pending, isEmpty);
    expect(snapshot.rejections.single.reason, isA<ListIsCompleted>());
    final list = await storedList(bakery);
    expect(list.status, ShoppingListStatus.completed);
    expect(itemOf(list, oil), isNull);

    await lists.acknowledge(snapshot.rejections.single.key);
    expect((await stored()).rejections, isEmpty);
  });

  test(
    'a list is completed only after the waiting changes reached the server',
    () async {
      changes.reachable = false;
      await lists.markBought(trip, coffee, true);
      await lists.send();
      await expectLater(
        lists.moveTo(trip, ShoppingListStatus.completed),
        throwsA(isA<RepositoryException>()),
      );

      changes.reachable = true;
      final result = await lists.moveTo(trip, ShoppingListStatus.completed);

      expect(result, isA<Success<ShoppingList>>());
      final list = await serverList(server, trip);
      expect(list.status, ShoppingListStatus.completed);
      expect(itemOf(list, coffee)!.bought, isTrue);
    },
  );

  test(
    'logging out leaves no lists on the phone, even without a network',
    () async {
      sessionServer.reachable = false;

      await expectLater(sessions.logOut(), throwsA(isA<RepositoryException>()));

      expect(await nothingLeftOnThePhone(), isTrue);
    },
  );

  test('changes wait for the shopper who made them and are never sent for another one', () async {
    changes.reachable = false;
    await lists.markBought(bakery, bread, true);
    await lists.send();
    await sessions.logOut();
    await lists.close();

    changes.reachable = true;
    sessionServer.user = otherShopper;
    await sessions.logIn(username: 'kupac3', password: 'cartmap-demo');
    lists = listsFor(otherShopper);
    await lists.refresh();

    expect(changes.sent, isEmpty);
    expect((await stored()).pending, isEmpty);
    expect(await database.select(database.outbox).get(), hasLength(1));

    await sessions.logOut();
    await lists.close();
    sessionServer.user = shopper;
    await sessions.logIn(username: 'kupac1', password: 'cartmap-demo');
    lists = listsFor(shopper);
    await lists.refresh();

    expect(changes.sent, hasLength(1));
    expect(itemOf(await serverList(server, bakery), bread)!.bought, isTrue);
  });

  test('a database from the first offline version opens with the queue added and the lists kept', () async {
    final old = LocalDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in version1) {
            raw.execute(statement);
          }
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(old.close);

    expect(await old.select(old.outbox).get(), isEmpty);
    expect(await old.select(old.storedLists).get(), hasLength(1));
  });
}
