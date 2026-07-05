import 'package:challenge_api/api.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';
import 'format_recommendation_date.dart';

class RecommendationControls extends ConsumerWidget {
  const RecommendationControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<List<Store>>>(storesProvider, (previous, next) {
      next.whenData((stores) {
        final selectedStoreId = ref.read(selectedStoreIdProvider);
        if (selectedStoreId == null && stores.isNotEmpty) {
          ref
              .read(selectedStoreIdProvider.notifier)
              .select(stores.first.storeId);
        }
      });
    });

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stores = ref.watch(storesProvider);
    final selectedStoreId = ref.watch(selectedStoreIdProvider);
    final orderingDay = ref.watch(selectedOrderingDayProvider);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: stores.when(
                data: (items) {
                  if (items.isEmpty) {
                    return const Text('No stores');
                  }
                  return DropdownButtonFormField<String>(
                    initialValue: selectedStoreId,
                    decoration: const InputDecoration(
                      labelText: 'Store',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final store in items)
                        DropdownMenuItem(
                          value: store.storeId,
                          child: Text(store.storeId),
                        ),
                    ],
                    onChanged: (value) {
                      ref.read(selectedStoreIdProvider.notifier).select(value);
                    },
                  );
                },
                error: (error, stackTrace) => const Text('Stores unavailable'),
                loading: () => const LinearProgressIndicator(),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'Previous day',
              onPressed: () {
                ref.read(selectedOrderingDayProvider.notifier).previousDay();
              },
              icon: const Icon(Icons.chevron_left),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ordering day',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(formatRecommendationDate(orderingDay)),
              ],
            ),
            IconButton(
              tooltip: 'Next day',
              onPressed: () {
                ref.read(selectedOrderingDayProvider.notifier).nextDay();
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}
