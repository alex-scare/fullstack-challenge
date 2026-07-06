import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';
import 'recommendation_error_state.dart';
import 'recommendation_list.dart';
import 'recommendation_loading_state.dart';

class RecommendationListSection extends ConsumerWidget {
  const RecommendationListSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendations = ref.watch(recommendationListProvider);

    return recommendations.when(
      data: (state) => Stack(
        children: [
          Positioned.fill(child: RecommendationListView(state: state)),
          if (state.isRefreshing)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: LinearProgressIndicator(minHeight: 2),
              ),
            ),
        ],
      ),
      error: (error, stackTrace) => RecommendationErrorState(
        title: 'Could not load recommendations',
        onRetry: () => ref.invalidate(recommendationListProvider),
      ),
      loading: () => const RecommendationLoadingState(),
    );
  }
}
