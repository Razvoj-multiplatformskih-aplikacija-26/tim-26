import 'dart:async';

import 'package:domain/domain.dart';

import 'shopping_list_feed.dart';
import 'shopping_list_repository.dart';

final class OnlineShoppingListFeed
    implements ShoppingListFeed, ShoppingListRepository {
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
    final lists = await getLists();
    final catalog = await getCatalog();
    _publish(
      ListsSnapshot(
        lists: lists,
        catalog: catalog,
        refreshedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> acknowledge(String operationKey) async {}

  @override
  Future<void> close() => _changes.close();

  @override
  Future<List<ShoppingList>> getLists() => _repository.getLists();

  @override
  Future<Catalog> getCatalog() => _repository.getCatalog();

  @override
  Future<Result<ShoppingList>> newList(String name) async =>
      _keep(await _repository.newList(name));

  @override
  Future<Result<ShoppingList>> moveTo(
    ShoppingListId listId,
    ShoppingListStatus status,
  ) async => _keep(await _repository.moveTo(listId, status));

  @override
  Future<Result<ShoppingList>> addProduct(
    ShoppingListId listId,
    ProductId productId,
    int quantity,
  ) async => _keep(await _repository.addProduct(listId, productId, quantity));

  @override
  Future<Result<ShoppingList>> markBought(
    ShoppingListId listId,
    ProductId productId,
    bool bought,
  ) async => _keep(await _repository.markBought(listId, productId, bought));

  @override
  Future<Result<PriceEntry>> sendPriceReport({
    required ProductId productId,
    required StoreId storeId,
    required int price,
  }) => _repository.sendPriceReport(
    productId: productId,
    storeId: storeId,
    price: price,
  );

  Result<ShoppingList> _keep(Result<ShoppingList> result) {
    final latest = _latest;
    if (result case Success(value: final list) when latest != null) {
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
    return result;
  }

  void _publish(ListsSnapshot snapshot) {
    if (_changes.isClosed) return;
    _latest = snapshot;
    _changes.add(snapshot);
  }
}
