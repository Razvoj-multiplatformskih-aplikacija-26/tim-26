import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_sessions.dart';
import 'data/fake_shopping_list_repository.dart';
import 'data/local/local_database.dart';
import 'data/local_first_sessions.dart';
import 'data/local_first_shopping_lists.dart';

/// Odakle stizu podaci. Ekrani i Bloc-ovi vide samo portove iz use_cases.
final class AppDependencies {
  const AppDependencies({
    required this.lists,
    required this.sessions,
    required this.addresses,
    this.database,
    this.fake,
  });

  factory AppDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
  }) {
    final api = ApiClient(baseUri: baseUri, tokens: tokens);
    final database = LocalDatabase(
      driftDatabase(
        name: 'cartmap',
        native: const DriftNativeOptions(
          databaseDirectory: getApplicationSupportDirectory,
        ),
      ),
    );
    return AppDependencies(
      lists: HttpShoppingListRepository(api),
      sessions: LocalFirstSessions(
        remote: HttpSessionRepository(api),
        database: database,
      ),
      addresses: HttpAddressSearch(api),
      database: database,
    );
  }

  factory AppDependencies.fake() {
    final fake = FakeShoppingListRepository();
    return AppDependencies(
      lists: fake,
      sessions: FakeSessionRepository(demoUser),
      addresses: const FakeAddressSearch(),
      fake: fake,
    );
  }

  final ShoppingListRepository lists;
  final SessionRepository sessions;
  final AddressSearch addresses;
  final LocalDatabase? database;

  ShoppingListFeed openListFeed(UserId user) => switch (database) {
    final database? => LocalFirstShoppingLists(
      repository: lists,
      database: database,
      user: user,
    ),
    null => OnlineShoppingListFeed(lists),
  };

  /// Postoji samo u laznom rezimu, za demo opcije (greska, prazan prikaz).
  final FakeShoppingListRepository? fake;
}
