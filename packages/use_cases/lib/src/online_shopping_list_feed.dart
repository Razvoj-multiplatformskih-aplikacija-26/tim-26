import 'dart:async';

import 'package:domain/domain.dart';

import 'shopping_list_feed.dart';
import 'shopping_list_repository.dart';

final class OnlineShoppingListFeed implements ShoppingListFeed {
  OnlineShoppingListFeed(this._repository);

  final ShoppingListRepository _repository;
  final _changes = StreamController<ListsSnapshot>.broadcast();
  ListsSnapshot? _latest;

  @override
  Stream<ListsSnapshot> watch() => Stream.multi((listener) {
    if (_latest case final latest?) listener.add(latest);
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
  });

  @override
  Future<void> refresh() async {
    final lists = await _repository.getLists();
    final catalog = await _repository.getCatalog();
    _publish(
      ListsSnapshot(
        lists: lists,
        catalog: catalog,
        refreshedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> save(ShoppingList list) async {
    final latest = _latest;
    if (latest == null) return;

    final lists = [...latest.lists];
    final index = lists.indexWhere((candidate) => candidate.id == list.id);
    if (index == -1) {
      lists.add(list);
    } else {
      lists[index] = list;
    }
    _publish(
      ListsSnapshot(
        lists: lists,
        catalog: latest.catalog,
        refreshedAt: latest.refreshedAt,
      ),
    );
  }

  void _publish(ListsSnapshot snapshot) {
    _latest = snapshot;
    _changes.add(snapshot);
  }
}
