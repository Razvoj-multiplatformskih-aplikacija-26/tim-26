import 'package:domain/domain.dart';

abstract interface class ListOperationSender {
  Future<Result<ShoppingList>> send(
    ListOperation operation, {
    required String idempotencyKey,
  });
}
