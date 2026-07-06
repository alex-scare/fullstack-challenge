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
    expect(find.text('Order 3'), findsOneWidget);
    expect(find.text('Order 5'), findsOneWidget);
    expect(find.text('Stock 41'), findsOneWidget);
    expect(find.text('Stock 82'), findsOneWidget);
    expect(find.text('2024-01-02'), findsNothing);
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Load more'), findsNothing);
    expect(recommendationsApi.pageTokens, [null]);
    expect(recommendationsApi.calls.single.limit, 20);

    await tester.drag(_recommendationScrollable(), const Offset(0, -1600));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Milk'),
      300,
      scrollable: _recommendationScrollable(),
    );
    expect(find.text('Milk'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No more items'),
      300,
      scrollable: _recommendationScrollable(),
    );
    expect(find.text('No more items'), findsOneWidget);
    expect(recommendationsApi.pageTokens, [null, 'page-2']);
    expect(recommendationsApi.calls.map((call) => call.limit), [20, 20]);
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

    await tester.drag(_recommendationScrollable(), const Offset(0, -1600));
    await tester.pumpAndSettle();

    expect(find.text('Could not load more'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
    expect(recommendationsApi.pageTokens, [null, 'page-2']);

    await tester.drag(_recommendationScrollable(), const Offset(0, 1600));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('sends filters and category options through the API', (
    tester,
  ) async {
    final recommendationsApi = _FakeRecommendationsApi(
      firstPage: _page(_scrollableRows()),
      categories: const ['Dairy', 'Fruits', 'Vegetables'],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(recommendationsApi: recommendationsApi),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(recommendationsApi.categoryCalls, 0);
    expect(
      find.byKey(const ValueKey('recommendation-name-filter')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('recommendation-filters-button')),
    );
    await tester.pumpAndSettle();

    expect(recommendationsApi.categoryCalls, 1);
    expect(find.text('All'), findsOneWidget);

    final callsBeforeTyping = recommendationsApi.calls.length;
    await tester.enterText(
      find.byKey(const ValueKey('recommendation-name-filter')),
      'app',
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(recommendationsApi.calls.length, callsBeforeTyping);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(recommendationsApi.calls.last.name, 'app');

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fruits').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bio only').last);
    await tester.pumpAndSettle();

    final callsBeforeQuantityTyping = recommendationsApi.calls.length;
    await tester.enterText(
      find.byKey(const ValueKey('recommendation-quantity-min-filter')),
      '2',
    );
    await tester.enterText(
      find.byKey(const ValueKey('recommendation-quantity-max-filter')),
      '7',
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(recommendationsApi.calls.length, callsBeforeQuantityTyping);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    final call = recommendationsApi.calls.last;
    expect(call.pageToken, isNull);
    expect(call.name, 'app');
    expect(call.category, 'Fruits');
    expect(call.isBio, isTrue);
    expect(call.recommendedQuantityMin, 2);
    expect(call.recommendedQuantityMax, 7);
  });

  testWidgets('locally narrows loaded rows while filtered refresh is pending', (
    tester,
  ) async {
    final recommendationsApi = _FakeRecommendationsApi(
      firstPage: _page(_scrollableRows()),
      filteredFirstPage: _page([
        _row(1001, 'Apple', 'Fruits', false, 41, 3, '2024-01-02'),
      ]),
      filteredResponseDelay: const Duration(milliseconds: 500),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(recommendationsApi: recommendationsApi),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Carrot'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('recommendation-filters-button')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('recommendation-name-filter')),
      'app',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Close filters'));
    await tester.pump();

    expect(recommendationsApi.calls.last.name, 'app');
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Carrot'), findsNothing);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Carrot'), findsNothing);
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

  testWidgets('surfaces recommendation authorization failures without retry', (
    tester,
  ) async {
    final recommendationsApi = _FakeRecommendationsApi(
      firstPageError: ApiException(401, 'Unauthorized'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(recommendationsApi: recommendationsApi),
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load recommendations'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Loading recommendations'), findsNothing);
    expect(recommendationsApi.pageTokens, [null]);
    expect(recommendationsApi.calls, hasLength(1));
  });
}

Finder _recommendationScrollable() {
  return find.byType(Scrollable).last;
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
        index + 10,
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
    this.filteredFirstPage,
    this.nextPage,
    this.firstPageError,
    this.nextPageError,
    this.filteredResponseDelay = Duration.zero,
    this.categories = const ['Fruits', 'Vegetables', 'Dairy'],
  }) : super(ApiClient());

  final RecommendationPage? firstPage;
  final RecommendationPage? filteredFirstPage;
  final RecommendationPage? nextPage;
  final Object? firstPageError;
  final Object? nextPageError;
  final Duration filteredResponseDelay;
  final List<String> categories;
  final List<String?> pageTokens = [];
  final List<_RecommendationCall> calls = [];
  int categoryCalls = 0;

  @override
  Future<CategoryListResponse?> listRecommendationCategories(
    String storeId,
    DateTime orderingDay, {
    Future<void>? abortTrigger,
  }) async {
    categoryCalls += 1;
    return CategoryListResponse(
      categories: [
        for (final category in categories) CategoryOption(category: category),
      ],
    );
  }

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
    calls.add(
      _RecommendationCall(
        limit: limit,
        pageToken: pageToken,
        name: name,
        category: category,
        isBio: isBio,
        recommendedQuantityMin: recommendedQuantityMin,
        recommendedQuantityMax: recommendedQuantityMax,
      ),
    );
    pageTokens.add(pageToken);
    if (pageToken == null) {
      final hasFilters =
          name != null ||
          category != null ||
          isBio != null ||
          recommendedQuantityMin != null ||
          recommendedQuantityMax != null;
      if (hasFilters && filteredResponseDelay > Duration.zero) {
        await Future<void>.delayed(filteredResponseDelay);
      }
      final error = firstPageError;
      if (error != null) {
        throw error;
      }
      if (hasFilters) {
        return filteredFirstPage ?? firstPage;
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

class _RecommendationCall {
  const _RecommendationCall({
    required this.limit,
    required this.pageToken,
    required this.name,
    required this.category,
    required this.isBio,
    required this.recommendedQuantityMin,
    required this.recommendedQuantityMax,
  });

  final int? limit;
  final String? pageToken;
  final String? name;
  final String? category;
  final bool? isBio;
  final int? recommendedQuantityMin;
  final int? recommendedQuantityMax;
}
