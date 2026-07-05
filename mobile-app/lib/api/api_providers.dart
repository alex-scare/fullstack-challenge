import 'package:challenge_api/api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_retry.dart';

part 'api_providers.g.dart';

const _defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
const _defaultApiToken = String.fromEnvironment(
  'API_TOKEN',
  defaultValue: 'admin-token',
);

@Riverpod(keepAlive: true)
String apiBaseUrl(Ref ref) => _defaultApiBaseUrl;

@Riverpod(keepAlive: true)
String? apiToken(Ref ref) {
  if (_defaultApiToken.isEmpty) {
    return null;
  }
  return _defaultApiToken;
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  final token = ref.watch(apiTokenProvider);
  final authentication = token == null
      ? null
      : (HttpBearerAuth()..accessToken = token);

  return ApiClient(
    basePath: ref.watch(apiBaseUrlProvider),
    authentication: authentication,
  );
}

@Riverpod(keepAlive: true)
HealthApi healthApi(Ref ref) => HealthApi(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
StoresApi storesApi(Ref ref) => StoresApi(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
RecommendationsApi recommendationsApi(Ref ref) =>
    RecommendationsApi(ref.watch(apiClientProvider));

@Riverpod(retry: noApiRetry)
Future<HealthResponse?> backendHealth(Ref ref) {
  return ref.watch(healthApiProvider).getHealth();
}
