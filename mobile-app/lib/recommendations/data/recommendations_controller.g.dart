// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recommendations_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(stores)
final storesProvider = StoresProvider._();

final class StoresProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Store>>,
          List<Store>,
          FutureOr<List<Store>>
        >
    with $FutureModifier<List<Store>>, $FutureProvider<List<Store>> {
  StoresProvider._()
    : super(
        from: null,
        argument: null,
        retry: noApiRetry,
        name: r'storesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storesHash();

  @$internal
  @override
  $FutureProviderElement<List<Store>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Store>> create(Ref ref) {
    return stores(ref);
  }
}

String _$storesHash() => r'e1cf6eefde0a754655bd8b312c00fc7234871395';

@ProviderFor(recommendationCategories)
final recommendationCategoriesProvider = RecommendationCategoriesProvider._();

final class RecommendationCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  RecommendationCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noApiRetry,
        name: r'recommendationCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recommendationCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return recommendationCategories(ref);
  }
}

String _$recommendationCategoriesHash() =>
    r'ef209f664c9e3eca604180453839d32a2544a9d9';

@ProviderFor(recommendationPageLimit)
final recommendationPageLimitProvider = RecommendationPageLimitProvider._();

final class RecommendationPageLimitProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  RecommendationPageLimitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recommendationPageLimitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recommendationPageLimitHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return recommendationPageLimit(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$recommendationPageLimitHash() =>
    r'4d05155244efd3cf1dff097fdd53ce3378a3fa04';

@ProviderFor(SelectedStoreId)
final selectedStoreIdProvider = SelectedStoreIdProvider._();

final class SelectedStoreIdProvider
    extends $NotifierProvider<SelectedStoreId, String?> {
  SelectedStoreIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedStoreIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedStoreIdHash();

  @$internal
  @override
  SelectedStoreId create() => SelectedStoreId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedStoreIdHash() => r'9ccf28d2d1179074dc20565383f699ea7d931e11';

abstract class _$SelectedStoreId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SelectedOrderingDay)
final selectedOrderingDayProvider = SelectedOrderingDayProvider._();

final class SelectedOrderingDayProvider
    extends $NotifierProvider<SelectedOrderingDay, DateTime> {
  SelectedOrderingDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedOrderingDayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedOrderingDayHash();

  @$internal
  @override
  SelectedOrderingDay create() => SelectedOrderingDay();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$selectedOrderingDayHash() =>
    r'723deaeb2af648c7a484aaaf0d9a73f485fe3d1e';

abstract class _$SelectedOrderingDay extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(RecommendationFilters)
final recommendationFiltersProvider = RecommendationFiltersProvider._();

final class RecommendationFiltersProvider
    extends
        $NotifierProvider<RecommendationFilters, RecommendationFilterState> {
  RecommendationFiltersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recommendationFiltersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recommendationFiltersHash();

  @$internal
  @override
  RecommendationFilters create() => RecommendationFilters();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecommendationFilterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecommendationFilterState>(value),
    );
  }
}

String _$recommendationFiltersHash() =>
    r'038dfb0b138d62085edfc3443776fb96dc20c040';

abstract class _$RecommendationFilters
    extends $Notifier<RecommendationFilterState> {
  RecommendationFilterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<RecommendationFilterState, RecommendationFilterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecommendationFilterState, RecommendationFilterState>,
              RecommendationFilterState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(RecommendationList)
final recommendationListProvider = RecommendationListProvider._();

final class RecommendationListProvider
    extends
        $AsyncNotifierProvider<RecommendationList, RecommendationListState> {
  RecommendationListProvider._()
    : super(
        from: null,
        argument: null,
        retry: noApiRetry,
        name: r'recommendationListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recommendationListHash();

  @$internal
  @override
  RecommendationList create() => RecommendationList();
}

String _$recommendationListHash() =>
    r'37d47f64a33b8a7d8f37552ccd9e095475c00452';

abstract class _$RecommendationList
    extends $AsyncNotifier<RecommendationListState> {
  FutureOr<RecommendationListState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<RecommendationListState>,
              RecommendationListState
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<RecommendationListState>,
                RecommendationListState
              >,
              AsyncValue<RecommendationListState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
