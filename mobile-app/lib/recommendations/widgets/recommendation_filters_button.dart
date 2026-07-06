import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';
import 'recommendation_filters_panel.dart';

class RecommendationFiltersButton extends ConsumerWidget {
  const RecommendationFiltersButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(recommendationFiltersProvider);
    final activeFilterCount = _activeFilterCount(filters);

    return IconButton(
      key: const ValueKey('recommendation-filters-button'),
      tooltip: activeFilterCount == 0
          ? 'Filters'
          : '$activeFilterCount active filters',
      onPressed: () => _showFilters(context),
      icon: _FilterIcon(activeFilterCount: activeFilterCount),
    );
  }
}

class _FilterIcon extends StatelessWidget {
  const _FilterIcon({required this.activeFilterCount});

  final int activeFilterCount;

  @override
  Widget build(BuildContext context) {
    if (activeFilterCount == 0) {
      return const Icon(Icons.filter_list);
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.filter_list),
        Positioned(
          top: -8,
          right: -10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              child: Text(
                activeFilterCount.toString(),
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void _showFilters(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final viewInsets = MediaQuery.of(context).viewInsets;

      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: const _RecommendationFiltersSheet(),
      );
    },
  );
}

class _RecommendationFiltersSheet extends StatelessWidget {
  const _RecommendationFiltersSheet();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const SizedBox(width: 36, height: 4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text('Filters', style: textTheme.titleLarge)),
                IconButton(
                  tooltip: 'Close filters',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const RecommendationFiltersPanel(framed: false),
          ],
        ),
      ),
    );
  }
}

int _activeFilterCount(RecommendationFilterState filters) {
  var count = 0;
  if (filters.name.trim().isNotEmpty) {
    count += 1;
  }
  if (filters.category != null) {
    count += 1;
  }
  if (filters.isBio != null) {
    count += 1;
  }
  if (filters.recommendedQuantityMin != null) {
    count += 1;
  }
  if (filters.recommendedQuantityMax != null) {
    count += 1;
  }
  return count;
}
