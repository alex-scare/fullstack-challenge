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

@Riverpod(keepAlive: true)
int recommendationPageLimit(Ref ref) => 50;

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

@Riverpod(retry: noApiRetry)
class RecommendationList extends _$RecommendationList {
  @override
  Future<RecommendationListState> build() async {
    final storeId = ref.watch(selectedStoreIdProvider);
    final orderingDay = ref.watch(selectedOrderingDayProvider);
    final limit = ref.watch(recommendationPageLimitProvider);

    if (storeId == null) {
      return const RecommendationListState();
    }

    final page = await ref
        .watch(recommendationsApiProvider)
        .listRecommendations(storeId, orderingDay, limit: limit);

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
      final page = await ref
          .read(recommendationsApiProvider)
          .listRecommendations(
            storeId,
            orderingDay,
            limit: limit,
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
}
