import 'package:domain/domain.dart';

abstract interface class ShoppingListFeed {
  Stream<ListsSnapshot> watch();

  Future<void> refresh();

  Future<void> acknowledge(String operationKey);

  Future<void> close();
}

final class ListsSnapshot {
  const ListsSnapshot({
    required this.lists,
    required this.catalog,
    required this.refreshedAt,
    this.pending = const [],
    this.rejections = const [],
  });

  final List<ShoppingList> lists;
  final Catalog catalog;
  final DateTime refreshedAt;
  final List<ListOperation> pending;
  final List<RejectedOperation> rejections;
}

final class RejectedOperation {
  const RejectedOperation({
    required this.key,
    required this.operation,
    required this.reason,
  });

  final String key;
  final ListOperation operation;
  final DomainError? reason;
}
