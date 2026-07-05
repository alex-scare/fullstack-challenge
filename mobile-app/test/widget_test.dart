import 'package:challenge_api/api.dart';
import 'package:challenge_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:challenge_mobile/api/api_providers.dart';

void main() {
  testWidgets('shows the recommendations shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiBaseUrlProvider.overrideWithValue('http://api.test'),
          backendHealthProvider.overrideWith(
            (ref) async => HealthResponse(status: HealthResponseStatusEnum.ok),
          ),
        ],
        child: const ChallengeMobileApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Recommendations'), findsWidgets);
    expect(find.text('Backend online'), findsOneWidget);
    expect(find.text('http://api.test'), findsOneWidget);
    expect(find.text('Waiting for ingested data'), findsOneWidget);
  });
}
