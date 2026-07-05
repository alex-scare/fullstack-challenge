import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../api/api_providers.dart';
import '../data/recommendations_controller.dart';

class RecommendationsRefreshButton extends ConsumerWidget {
  const RecommendationsRefreshButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Refresh',
      onPressed: () {
        ref.invalidate(backendHealthProvider);
        ref.invalidate(storesProvider);
        ref.invalidate(recommendationListProvider);
      },
      icon: const Icon(Icons.refresh),
    );
  }
}
