import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';

class PaginationFooter extends ConsumerWidget {
  const PaginationFooter({required this.state, super.key});

  final RecommendationListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.nextPageToken == null) {
      return const _ListEndFooter();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.loadMoreError != null) ...[
          Text(
            'Could not load more',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          Center(
            child: OutlinedButton.icon(
              onPressed: state.isLoadingMore
                  ? null
                  : () {
                      ref
                          .read(recommendationListProvider.notifier)
                          .loadNextPage();
                    },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ),
        ] else if (state.isLoadingMore) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Text(
                'Loading more items',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}

class _ListEndFooter extends StatelessWidget {
  const _ListEndFooter();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
      child: Text(
        'No more items',
        textAlign: TextAlign.center,
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
    );
  }
}
