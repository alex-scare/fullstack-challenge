import 'package:challenge_api/api.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../api/api_retry.dart';
import '../../api/api_providers.dart';

part 'recommendations_controller.freezed.dart';
part 'recommendations_controller.g.dart';

@Riverpod(retry: noApiRetry)
Future<List<Store>> stores(Ref ref) async {
  final response = await ref.watch(storesApiProvider).listStores();
  return response?.stores ?? const [];
}

@Riverpod(retry: noApiRetry)
Future<List<String>> recommendationCategories(Ref ref) async {
  final storeId = ref.watch(selectedStoreIdProvider);
  final orderingDay = ref.watch(selectedOrderingDayProvider);

  if (storeId == null) {
    return const [];
  }

  final response = await ref
      .watch(recommendationsApiProvider)
      .listRecommendationCategories(storeId, orderingDay);
  return [
    for (final option in response?.categories ?? const <CategoryOption>[])
      option.category,
  ];
}

@Riverpod(keepAlive: true)
int recommendationPageLimit(Ref ref) => 50;

@freezed
abstract class RecommendationFilterState with _$RecommendationFilterState {
  const factory RecommendationFilterState({
    @Default('') String name,
    String? category,
    bool? isBio,
    int? recommendedQuantityMin,
    int? recommendedQuantityMax,
  }) = _RecommendationFilterState;
}

@freezed
abstract class RecommendationListState with _$RecommendationListState {
  const factory RecommendationListState({
    @Default(<RecommendationRow>[]) List<RecommendationRow> items,
    String? nextPageToken,
    @Default(false) bool isRefreshing,
    @Default(false) bool isLoadingMore,
    Object? loadMoreError,
  }) = _RecommendationListState;
}

@Riverpod(keepAlive: true)
class SelectedStoreId extends _$SelectedStoreId {
  @override
  String? build() => null;

  void select(String? storeId) {
    state = storeId;
  }
}

@Riverpod(keepAlive: true)
class SelectedOrderingDay extends _$SelectedOrderingDay {
  @override
  DateTime build() => DateTime.utc(2024, 1, 1);

  void previousDay() {
    state = state.subtract(const Duration(days: 1));
  }

  void nextDay() {
    state = state.add(const Duration(days: 1));
  }
}

@Riverpod(keepAlive: true)
class RecommendationFilters extends _$RecommendationFilters {
  @override
  RecommendationFilterState build() => const RecommendationFilterState();

  void setName(String value) {
    final next = state.copyWith(name: value);
    if (next != state) {
      state = next;
    }
  }

  void setTextFilters({
    required String name,
    required int? recommendedQuantityMin,
    required int? recommendedQuantityMax,
  }) {
    final next = state.copyWith(
      name: name,
      recommendedQuantityMin: recommendedQuantityMin,
      recommendedQuantityMax: recommendedQuantityMax,
    );
    if (next != state) {
      state = next;
    }
  }

  void setCategory(String? value) {
    final next = state.copyWith(category: value);
    if (next != state) {
      state = next;
    }
  }

  void setIsBio(bool? value) {
    final next = state.copyWith(isBio: value);
    if (next != state) {
      state = next;
    }
  }

  void setRecommendedQuantityMin(int? value) {
    final next = state.copyWith(recommendedQuantityMin: value);
    if (next != state) {
      state = next;
    }
  }

  void setRecommendedQuantityMax(int? value) {
    final next = state.copyWith(recommendedQuantityMax: value);
    if (next != state) {
      state = next;
    }
  }

  void clear() {
    const next = RecommendationFilterState();
    if (next != state) {
      state = next;
    }
  }
}

@Riverpod(retry: noApiRetry)
class RecommendationList extends _$RecommendationList {
  int _refreshVersion = 0;

  @override
  Future<RecommendationListState> build() async {
    ref.listen(selectedStoreIdProvider, (previous, next) {
      _reloadFirstPage(filterCurrentItems: false);
    });
    ref.listen(selectedOrderingDayProvider, (previous, next) {
      _reloadFirstPage(filterCurrentItems: false);
    });
    ref.listen(recommendationFiltersProvider, (previous, next) {
      _reloadFirstPage(filterCurrentItems: true);
    });

    final version = ++_refreshVersion;
    final next = await _loadFirstPage();
    if (version != _refreshVersion) {
      return state.asData?.value ?? next;
    }
    return next;
  }

  Future<RecommendationListState> _loadFirstPage() async {
    final storeId = ref.read(selectedStoreIdProvider);
    final orderingDay = ref.read(selectedOrderingDayProvider);
    final limit = ref.read(recommendationPageLimitProvider);
    final filters = ref.read(recommendationFiltersProvider);

    if (storeId == null) {
      return const RecommendationListState();
    }

    final page = await _fetchPage(
      storeId: storeId,
      orderingDay: orderingDay,
      limit: limit,
      filters: filters,
    );

    return RecommendationListState(
      items: page?.items ?? const [],
      nextPageToken: page?.nextPageToken,
    );
  }

  Future<void> _reloadFirstPage({required bool filterCurrentItems}) async {
    final version = ++_refreshVersion;
    final current = state.asData?.value;
    final filters = ref.read(recommendationFiltersProvider);

    if (current != null && filterCurrentItems) {
      state = AsyncData(
        current.copyWith(
          items: _filterLoadedItems(current.items, filters),
          nextPageToken: null,
          isRefreshing: true,
          isLoadingMore: false,
          loadMoreError: null,
        ),
      );
    } else {
      state = const AsyncLoading();
    }

    try {
      final next = await _loadFirstPage();
      if (version == _refreshVersion) {
        state = AsyncData(next);
      }
    } catch (error, stackTrace) {
      if (version == _refreshVersion) {
        state = AsyncError(error, stackTrace);
      }
    }
  }

  Future<void> loadNextPage() async {
    final version = _refreshVersion;
    final current = state.asData?.value;
    final storeId = ref.read(selectedStoreIdProvider);
    final orderingDay = ref.read(selectedOrderingDayProvider);
    final limit = ref.read(recommendationPageLimitProvider);
    final filters = ref.read(recommendationFiltersProvider);

    if (current == null ||
        storeId == null ||
        current.nextPageToken == null ||
        current.isRefreshing ||
        current.isLoadingMore) {
      return;
    }

    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreError: null),
    );

    try {
      final page = await _fetchPage(
        storeId: storeId,
        orderingDay: orderingDay,
        limit: limit,
        filters: filters,
        pageToken: current.nextPageToken,
      );
      if (version != _refreshVersion) {
        return;
      }
      state = AsyncData(
        RecommendationListState(
          items: [...current.items, ...?page?.items],
          nextPageToken: page?.nextPageToken,
        ),
      );
    } catch (error) {
      if (version != _refreshVersion) {
        return;
      }
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreError: error),
      );
    }
  }

  Future<RecommendationPage?> _fetchPage({
    required String storeId,
    required DateTime orderingDay,
    required int limit,
    required RecommendationFilterState filters,
    String? pageToken,
  }) {
    final trimmedName = filters.name.trim();
    return ref
        .read(recommendationsApiProvider)
        .listRecommendations(
          storeId,
          orderingDay,
          limit: limit,
          pageToken: pageToken,
          name: trimmedName.isEmpty ? null : trimmedName,
          category: filters.category,
          isBio: filters.isBio,
          recommendedQuantityMin: filters.recommendedQuantityMin,
          recommendedQuantityMax: filters.recommendedQuantityMax,
        );
  }

  List<RecommendationRow> _filterLoadedItems(
    List<RecommendationRow> items,
    RecommendationFilterState filters,
  ) {
    final name = filters.name.trim().toLowerCase();
    return [
      for (final item in items)
        if (_matchesFilters(item, filters, name)) item,
    ];
  }

  bool _matchesFilters(
    RecommendationRow item,
    RecommendationFilterState filters,
    String normalizedName,
  ) {
    if (normalizedName.isNotEmpty &&
        !item.name.toLowerCase().contains(normalizedName)) {
      return false;
    }
    if (filters.category != null && item.category != filters.category) {
      return false;
    }
    if (filters.isBio != null && item.isBio != filters.isBio) {
      return false;
    }
    final minQuantity = filters.recommendedQuantityMin;
    if (minQuantity != null && item.recommendedQuantity < minQuantity) {
      return false;
    }
    final maxQuantity = filters.recommendedQuantityMax;
    if (maxQuantity != null && item.recommendedQuantity > maxQuantity) {
      return false;
    }
    return true;
  }
}
