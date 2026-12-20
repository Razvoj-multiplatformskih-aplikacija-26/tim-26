import 'catalog.dart';
import 'errors.dart';
import 'ids.dart';
import 'list_rules.dart';
import 'result.dart';
import 'shopping_list.dart';

sealed class ListOperation {
  const ListOperation({required this.listId, required this.productId});

  final ShoppingListId listId;
  final ProductId productId;
}

final class AddProduct extends ListOperation {
  const AddProduct({
    required super.listId,
    required super.productId,
    required this.quantity,
  });

  final int quantity;
}

final class MarkBought extends ListOperation {
  const MarkBought({
    required super.listId,
    required super.productId,
    required this.bought,
  });

  final bool bought;
}

Result<ShoppingList> applyOperation(
  ShoppingList list,
  ListOperation operation, {
  required List<Product> products,
  required UserId by,
}) {
  switch (operation) {
    case AddProduct(:final productId, :final quantity):
      final product = products
          .where((candidate) => candidate.id == productId)
          .firstOrNull;
      if (product == null) return const Failure(NotFound());
      return addItem(list: list, product: product, quantity: quantity, by: by);
    case MarkBought(:final productId, :final bought):
      return setBought(
        list: list,
        productId: productId,
        bought: bought,
        by: by,
      );
  }
}
