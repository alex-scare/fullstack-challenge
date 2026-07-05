import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/recommendations_controller.dart';

class RecommendationFiltersPanel extends HookConsumerWidget {
  const RecommendationFiltersPanel({this.framed = true, super.key});

  final bool framed;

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
    final textFilterDebounce = useRef<Timer?>(null);
    final syncingTextFields = useRef(false);

    useEffect(() {
      syncingTextFields.value = true;
      _syncController(nameController, filters.name);
      syncingTextFields.value = false;
      return null;
    }, [filters.name]);
    useEffect(() {
      syncingTextFields.value = true;
      _syncController(
        minController,
        filters.recommendedQuantityMin?.toString() ?? '',
      );
      syncingTextFields.value = false;
      return null;
    }, [filters.recommendedQuantityMin]);
    useEffect(() {
      syncingTextFields.value = true;
      _syncController(
        maxController,
        filters.recommendedQuantityMax?.toString() ?? '',
      );
      syncingTextFields.value = false;
      return null;
    }, [filters.recommendedQuantityMax]);
    useEffect(() {
      void applyTextFilters() {
        filterController.setTextFilters(
          name: nameController.text,
          recommendedQuantityMin: _parseOptionalInt(minController.text),
          recommendedQuantityMax: _parseOptionalInt(maxController.text),
        );
      }

      void scheduleTextFilterUpdate() {
        if (syncingTextFields.value) {
          return;
        }

        textFilterDebounce.value?.cancel();
        textFilterDebounce.value = Timer(
          _filterDebounceDuration,
          applyTextFilters,
        );
      }

      nameController.addListener(scheduleTextFilterUpdate);
      minController.addListener(scheduleTextFilterUpdate);
      maxController.addListener(scheduleTextFilterUpdate);

      return () {
        nameController.removeListener(scheduleTextFilterUpdate);
        minController.removeListener(scheduleTextFilterUpdate);
        maxController.removeListener(scheduleTextFilterUpdate);
        textFilterDebounce.value?.cancel();
      };
    }, [filterController, nameController, minController, maxController]);

    final categoryOptions = categories.maybeWhen(
      data: (items) => items,
      orElse: () => const <String>[],
    );
    final selectedCategory = categoryOptions.contains(filters.category)
        ? filters.category
        : null;

    final content = Padding(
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
                        child: Text(category, overflow: TextOverflow.ellipsis),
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
                      child: Text('Bio only', overflow: TextOverflow.ellipsis),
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
    );

    if (!framed) {
      return content;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: content,
    );
  }
}

const _filterDebounceDuration = Duration(milliseconds: 350);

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
