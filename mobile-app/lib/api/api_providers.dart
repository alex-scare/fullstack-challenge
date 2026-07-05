import 'package:challenge_api/api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
const _defaultApiToken = String.fromEnvironment('API_TOKEN');

final apiBaseUrlProvider = Provider<String>((ref) => _defaultApiBaseUrl);

final apiTokenProvider = Provider<String?>((ref) {
  if (_defaultApiToken.isEmpty) {
    return null;
  }
  return _defaultApiToken;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final token = ref.watch(apiTokenProvider);
  final authentication = token == null
      ? null
      : (HttpBearerAuth()..accessToken = token);

  return ApiClient(
    basePath: ref.watch(apiBaseUrlProvider),
    authentication: authentication,
  );
});

final healthApiProvider = Provider<HealthApi>(
  (ref) => HealthApi(ref.watch(apiClientProvider)),
);

final storesApiProvider = Provider<StoresApi>(
  (ref) => StoresApi(ref.watch(apiClientProvider)),
);

final recommendationsApiProvider = Provider<RecommendationsApi>(
  (ref) => RecommendationsApi(ref.watch(apiClientProvider)),
);

final backendHealthProvider = FutureProvider<HealthResponse?>(
  (ref) => ref.watch(healthApiProvider).getHealth(),
);
