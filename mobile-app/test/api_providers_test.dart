import 'package:challenge_api/api.dart';
import 'package:challenge_mobile/api/api_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('configures generated API client from providers', () async {
    final container = ProviderContainer(
      overrides: [
        apiBaseUrlProvider.overrideWithValue('http://api.test'),
        apiTokenProvider.overrideWithValue('demo-token'),
      ],
    );
    addTearDown(container.dispose);

    final client = container.read(apiClientProvider);
    final headers = <String, String>{};

    await client.authentication?.applyToParams(<QueryParam>[], headers);

    expect(client.basePath, 'http://api.test');
    expect(headers['Authorization'], 'Bearer demo-token');
    expect(container.read(healthApiProvider).apiClient, same(client));
    expect(container.read(storesApiProvider).apiClient, same(client));
    expect(container.read(recommendationsApiProvider).apiClient, same(client));
  });
}
