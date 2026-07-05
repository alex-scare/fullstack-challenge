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
    state = state.copyWith(name: value);
  }

  void setCategory(String? value) {
    state = state.copyWith(category: value);
  }

  void setIsBio(bool? value) {
    state = state.copyWith(isBio: value);
  }

  void setRecommendedQuantityMin(int? value) {
    state = state.copyWith(recommendedQuantityMin: value);
  }

  void setRecommendedQuantityMax(int? value) {
    state = state.copyWith(recommendedQuantityMax: value);
  }

  void clear() {
    state = const RecommendationFilterState();
  }
}

@Riverpod(retry: noApiRetry)
class RecommendationList extends _$RecommendationList {
  @override
  Future<RecommendationListState> build() async {
    final storeId = ref.watch(selectedStoreIdProvider);
    final orderingDay = ref.watch(selectedOrderingDayProvider);
    final limit = ref.watch(recommendationPageLimitProvider);
    final filters = ref.watch(recommendationFiltersProvider);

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

  Future<void> loadNextPage() async {
    final current = state.asData?.value;
    final storeId = ref.read(selectedStoreIdProvider);
    final orderingDay = ref.read(selectedOrderingDayProvider);
    final limit = ref.read(recommendationPageLimitProvider);
    final filters = ref.read(recommendationFiltersProvider);

    if (current == null ||
        storeId == null ||
        current.nextPageToken == null ||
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
      state = AsyncData(
        RecommendationListState(
          items: [...current.items, ...?page?.items],
          nextPageToken: page?.nextPageToken,
        ),
      );
    } catch (error) {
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
}
