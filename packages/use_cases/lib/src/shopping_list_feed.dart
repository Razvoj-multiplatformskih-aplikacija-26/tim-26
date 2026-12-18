import 'package:domain/domain.dart';

abstract interface class ShoppingListFeed {
  Stream<ListsSnapshot> watch();

  Future<void> refresh();

  Future<void> save(ShoppingList list);
}

final class ListsSnapshot {
  const ListsSnapshot({
    required this.lists,
    required this.catalog,
    required this.refreshedAt,
  });

  final List<ShoppingList> lists;
  final Catalog catalog;
  final DateTime refreshedAt;
}
