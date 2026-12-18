import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';

import '../texts.dart';

class FreshnessBar extends StatelessWidget {
  const FreshnessBar({super.key, required this.refreshedAt, this.failure});

  final DateTime refreshedAt;
  final Notice? failure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failed = failure != null;
    return Container(
      width: double.infinity,
      color: failed ? theme.colorScheme.surfaceContainerHighest : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          if (failed) ...const [
            Icon(Icons.cloud_off, size: 20),
            SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              freshnessMessage(refreshedAt, failure),
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
