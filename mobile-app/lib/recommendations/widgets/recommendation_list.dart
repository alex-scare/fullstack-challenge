import 'package:flutter_hooks/flutter_hooks.dart'
    show useEffect, useScrollController;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';
import 'pagination_footer.dart';
import 'recommendation_empty_state.dart';
import 'recommendation_tile.dart';

class RecommendationListView extends HookConsumerWidget {
  const RecommendationListView({required this.state, super.key});

  final RecommendationListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollController = useScrollController();

    useEffect(
      () {
        var disposed = false;

        void loadNextPageIfNeeded() {
          if (disposed ||
              !scrollController.hasClients ||
              state.nextPageToken == null ||
              state.isLoadingMore ||
              state.loadMoreError != null) {
            return;
          }

          final position = scrollController.position;
          final remainingScroll = position.maxScrollExtent - position.pixels;
          if (remainingScroll <= 320) {
            ref.read(recommendationListProvider.notifier).loadNextPage();
          }
        }

        scrollController.addListener(loadNextPageIfNeeded);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          loadNextPageIfNeeded();
        });

        return () {
          disposed = true;
          scrollController.removeListener(loadNextPageIfNeeded);
        };
      },
      [
        scrollController,
        state.items.length,
        state.isLoadingMore,
        state.loadMoreError,
        state.nextPageToken,
      ],
    );

    if (state.items.isEmpty) {
      return const RecommendationEmptyState();
    }

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      itemBuilder: (context, index) {
        if (index == state.items.length) {
          return PaginationFooter(state: state);
        }
        return RecommendationTile(row: state.items[index]);
      },
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemCount: state.items.length + 1,
    );
  }
}
