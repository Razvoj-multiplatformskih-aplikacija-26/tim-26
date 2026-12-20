import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:use_cases/use_cases.dart';

import '../texts.dart';

class RejectedOperations extends StatelessWidget {
  const RejectedOperations({
    super.key,
    required this.rejections,
    required this.lists,
    required this.catalog,
  });

  final List<RejectedOperation> rejections;
  final List<ShoppingList> lists;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final rejection in rejections)
          Container(
            color: colors.errorContainer,
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: colors.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    rejectionMessage(rejection, lists, catalog),
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<ShoppingListsBloc>().add(
                    RejectionAcknowledged(rejection.key),
                  ),
                  child: const Text('U redu'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
