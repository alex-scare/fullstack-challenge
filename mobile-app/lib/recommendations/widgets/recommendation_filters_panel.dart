import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';

class RecommendationFiltersPanel extends HookConsumerWidget {
  const RecommendationFiltersPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<List<String>>>(recommendationCategoriesProvider, (
      previous,
      next,
    ) {
      next.whenData((categories) {
        final selectedCategory = ref
            .read(recommendationFiltersProvider)
            .category;
        if (selectedCategory != null &&
            !categories.contains(selectedCategory)) {
          ref.read(recommendationFiltersProvider.notifier).setCategory(null);
        }
      });
    });

    final colorScheme = Theme.of(context).colorScheme;
    final filters = ref.watch(recommendationFiltersProvider);
    final categories = ref.watch(recommendationCategoriesProvider);
    final filterController = ref.read(recommendationFiltersProvider.notifier);
    final nameController = useTextEditingController(text: filters.name);
    final minController = useTextEditingController(
      text: filters.recommendedQuantityMin?.toString() ?? '',
    );
    final maxController = useTextEditingController(
      text: filters.recommendedQuantityMax?.toString() ?? '',
    );

    useEffect(() {
      _syncController(nameController, filters.name);
      return null;
    }, [filters.name]);
    useEffect(() {
      _syncController(
        minController,
        filters.recommendedQuantityMin?.toString() ?? '',
      );
      return null;
    }, [filters.recommendedQuantityMin]);
    useEffect(() {
      _syncController(
        maxController,
        filters.recommendedQuantityMax?.toString() ?? '',
      );
      return null;
    }, [filters.recommendedQuantityMax]);

    final categoryOptions = categories.maybeWhen(
      data: (items) => items,
      orElse: () => const <String>[],
    );
    final selectedCategory = categoryOptions.contains(filters.category)
        ? filters.category
        : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              key: const ValueKey('recommendation-name-filter'),
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Item name',
                border: OutlineInputBorder(),
                isDense: true,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: filterController.setName,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: const ValueKey('recommendation-category-filter'),
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: categories.isLoading
                          ? 'Loading categories'
                          : 'Category',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All', overflow: TextOverflow.ellipsis),
                      ),
                      for (final category in categoryOptions)
                        DropdownMenuItem<String?>(
                          value: category,
                          child: Text(
                            category,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: categories.isLoading
                        ? null
                        : filterController.setCategory,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<bool?>(
                    key: const ValueKey('recommendation-bio-filter'),
                    initialValue: filters.isBio,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem<bool?>(
                        value: null,
                        child: Text('Any', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem<bool?>(
                        value: true,
                        child: Text(
                          'Bio only',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem<bool?>(
                        value: false,
                        child: Text('Non-bio', overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    onChanged: filterController.setIsBio,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('recommendation-quantity-min-filter'),
                    controller: minController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Min rec',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      filterController.setRecommendedQuantityMin(
                        _parseOptionalInt(value),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const ValueKey('recommendation-quantity-max-filter'),
                    controller: maxController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Max rec',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      filterController.setRecommendedQuantityMax(
                        _parseOptionalInt(value),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: 'Clear filters',
                  onPressed: filterController.clear,
                  icon: const Icon(Icons.filter_alt_off_outlined),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _syncController(TextEditingController controller, String value) {
  if (controller.text == value) {
    return;
  }

  controller.value = TextEditingValue(
    text: value,
    selection: TextSelection.collapsed(offset: value.length),
  );
}

int? _parseOptionalInt(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return int.tryParse(trimmed);
}
