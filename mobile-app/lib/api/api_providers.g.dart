// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(apiBaseUrl)
final apiBaseUrlProvider = ApiBaseUrlProvider._();

final class ApiBaseUrlProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  ApiBaseUrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiBaseUrlProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiBaseUrlHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return apiBaseUrl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$apiBaseUrlHash() => r'66e017a0e3c49a6ce98f54e1a1e3e7981eb7b867';

@ProviderFor(apiToken)
final apiTokenProvider = ApiTokenProvider._();

final class ApiTokenProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  ApiTokenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiTokenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiTokenHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return apiToken(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$apiTokenHash() => r'fa04e9f266cf26d2867b18c0caced88896f95794';

@ProviderFor(apiClient)
final apiClientProvider = ApiClientProvider._();

final class ApiClientProvider
    extends $FunctionalProvider<ApiClient, ApiClient, ApiClient>
    with $Provider<ApiClient> {
  ApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiClientHash();

  @$internal
  @override
  $ProviderElement<ApiClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ApiClient create(Ref ref) {
    return apiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiClient>(value),
    );
  }
}

String _$apiClientHash() => r'f15bc26b70b4ca3507393574bcc43f328eb41d25';

@ProviderFor(healthApi)
final healthApiProvider = HealthApiProvider._();

final class HealthApiProvider
    extends $FunctionalProvider<HealthApi, HealthApi, HealthApi>
    with $Provider<HealthApi> {
  HealthApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthApiHash();

  @$internal
  @override
  $ProviderElement<HealthApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HealthApi create(Ref ref) {
    return healthApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HealthApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HealthApi>(value),
    );
  }
}

String _$healthApiHash() => r'b55acaa57b95268f30099f4eaa69f25e3699e7b1';

@ProviderFor(storesApi)
final storesApiProvider = StoresApiProvider._();

final class StoresApiProvider
    extends $FunctionalProvider<StoresApi, StoresApi, StoresApi>
    with $Provider<StoresApi> {
  StoresApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storesApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storesApiHash();

  @$internal
  @override
  $ProviderElement<StoresApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StoresApi create(Ref ref) {
    return storesApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StoresApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StoresApi>(value),
    );
  }
}

String _$storesApiHash() => r'e1c5eb4a345a10f2d69415f9b9c10976bf4e4b59';

@ProviderFor(recommendationsApi)
final recommendationsApiProvider = RecommendationsApiProvider._();

final class RecommendationsApiProvider
    extends
        $FunctionalProvider<
          RecommendationsApi,
          RecommendationsApi,
          RecommendationsApi
        >
    with $Provider<RecommendationsApi> {
  RecommendationsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recommendationsApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recommendationsApiHash();

  @$internal
  @override
  $ProviderElement<RecommendationsApi> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecommendationsApi create(Ref ref) {
    return recommendationsApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecommendationsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecommendationsApi>(value),
    );
  }
}

String _$recommendationsApiHash() =>
    r'ec0449ebf2bcf92e9f3789d1dbe3973e514d9b9f';

@ProviderFor(backendHealth)
final backendHealthProvider = BackendHealthProvider._();

final class BackendHealthProvider
    extends
        $FunctionalProvider<
          AsyncValue<HealthResponse?>,
          HealthResponse?,
          FutureOr<HealthResponse?>
        >
    with $FutureModifier<HealthResponse?>, $FutureProvider<HealthResponse?> {
  BackendHealthProvider._()
    : super(
        from: null,
        argument: null,
        retry: noApiRetry,
        name: r'backendHealthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backendHealthHash();

  @$internal
  @override
  $FutureProviderElement<HealthResponse?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HealthResponse?> create(Ref ref) {
    return backendHealth(ref);
  }
}

String _$backendHealthHash() => r'a427b0fb48516724e07b6fa44663f79d4c8cdecb';
