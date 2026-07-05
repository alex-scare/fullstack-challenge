import 'package:challenge_api/api.dart';
import 'package:challenge_mobile/api/api_providers.dart';
import 'package:challenge_mobile/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  testWidgets('displays first-page recommendations and loads the next page', (
    tester,
  ) async {
    final recommendationsApi = _FakeRecommendationsApi(
      firstPage: _page(_scrollableRows(), nextPageToken: 'page-2'),
      nextPage: _page([_row(1003, 'Milk', 'Dairy', false, 2, 1, '2024-01-03')]),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(recommendationsApi: recommendationsApi),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('backend-status-online')), findsOneWidget);
    expect(find.text('store_a'), findsOneWidget);
    expect(find.text('2024-01-01'), findsAtLeastNWidgets(1));
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Carrot'), findsOneWidget);
    expect(find.text('Recommended'), findsWidgets);
    expect(find.text('Current inventory'), findsWidgets);
    expect(find.text('41'), findsOneWidget);
    expect(find.text('82'), findsOneWidget);
    expect(find.text('2024-01-02'), findsNothing);
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Load more'), findsNothing);
    expect(recommendationsApi.pageTokens, [null]);

    await tester.drag(find.byType(Scrollable), const Offset(0, -1600));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Milk'), 300);
    expect(find.text('Milk'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No more items'), 300);
    expect(find.text('No more items'), findsOneWidget);
    expect(recommendationsApi.pageTokens, [null, 'page-2']);
  });

  testWidgets('keeps loaded rows when incremental loading fails', (
    tester,
  ) async {
    final recommendationsApi = _FakeRecommendationsApi(
      firstPage: _page(_scrollableRows(), nextPageToken: 'page-2'),
      nextPageError: Exception('next page failed'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(recommendationsApi: recommendationsApi),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable), const Offset(0, -1600));
    await tester.pumpAndSettle();

    expect(find.text('Could not load more'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
    expect(recommendationsApi.pageTokens, [null, 'page-2']);

    await tester.drag(find.byType(Scrollable), const Offset(0, 1600));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('displays empty and error states', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(
          storesApi: _FakeStoresApi(stores: const []),
          recommendationsApi: _FakeRecommendationsApi(firstPage: _page([])),
        ),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No stores'), findsOneWidget);
    expect(find.text('No recommendations'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(
          recommendationsApi: _FakeRecommendationsApi(
            firstPageError: Exception('first page failed'),
          ),
        ),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load recommendations'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('surfaces authorization failures without retry loading', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(
          storesApi: _FakeStoresApi(error: ApiException(401, 'Unauthorized')),
          recommendationsApi: _FakeRecommendationsApi(firstPage: _page([])),
        ),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stores unavailable'), findsOneWidget);
    expect(find.text('No recommendations'), findsOneWidget);
  });
}

_overrides({
  _FakeStoresApi? storesApi,
  required _FakeRecommendationsApi recommendationsApi,
}) {
  return [
    apiBaseUrlProvider.overrideWithValue('http://api.test'),
    backendHealthProvider.overrideWith(
      (ref) async => HealthResponse(status: HealthResponseStatusEnum.ok),
    ),
    storesApiProvider.overrideWithValue(
      storesApi ?? _FakeStoresApi(stores: [Store(storeId: 'store_a')]),
    ),
    recommendationsApiProvider.overrideWithValue(recommendationsApi),
  ];
}

RecommendationPage _page(
  List<RecommendationRow> items, {
  String? nextPageToken,
}) {
  return RecommendationPage(items: items, nextPageToken: nextPageToken);
}

List<RecommendationRow> _scrollableRows() {
  return [
    _row(1001, 'Apple', 'Fruits', false, 41, 3, '2024-01-02'),
    _row(1002, 'Carrot', 'Vegetables', true, 82, 5, '2024-01-02'),
    for (var index = 3; index <= 14; index += 1)
      _row(
        1000 + index,
        'Item $index',
        'Shelf',
        false,
        index,
        index + 1,
        '2024-01-02',
      ),
  ];
}

RecommendationRow _row(
  int itemNumber,
  String name,
  String category,
  bool isBio,
  num inventoryQuantity,
  int recommendedQuantity,
  String deliveryDay,
) {
  return RecommendationRow(
    itemNumber: itemNumber,
    name: name,
    category: category,
    isBio: isBio,
    inventoryQuantity: inventoryQuantity,
    recommendedQuantity: recommendedQuantity,
    deliveryDay: DateTime.parse(deliveryDay),
  );
}

class _FakeStoresApi extends StoresApi {
  _FakeStoresApi({this.stores = const [], this.error}) : super(ApiClient());

  final List<Store> stores;
  final Object? error;

  @override
  Future<StoreListResponse?> listStores({Future<void>? abortTrigger}) async {
    final error = this.error;
    if (error != null) {
      throw error;
    }
    return StoreListResponse(stores: stores);
  }
}

class _FakeRecommendationsApi extends RecommendationsApi {
  _FakeRecommendationsApi({
    this.firstPage,
    this.nextPage,
    this.firstPageError,
    this.nextPageError,
  }) : super(ApiClient());

  final RecommendationPage? firstPage;
  final RecommendationPage? nextPage;
  final Object? firstPageError;
  final Object? nextPageError;
  final List<String?> pageTokens = [];

  @override
  Future<RecommendationPage?> listRecommendations(
    String storeId,
    DateTime orderingDay, {
    int? limit,
    String? pageToken,
    int? itemNumber,
    String? name,
    String? category,
    bool? isBio,
    num? inventoryQuantityMin,
    num? inventoryQuantityMax,
    int? recommendedQuantityMin,
    int? recommendedQuantityMax,
    DateTime? deliveryDay,
    Future<void>? abortTrigger,
  }) async {
    pageTokens.add(pageToken);
    if (pageToken == null) {
      final error = firstPageError;
      if (error != null) {
        throw error;
      }
      return firstPage;
    }

    final error = nextPageError;
    if (error != null) {
      throw error;
    }
    return nextPage;
  }
}
