# Challenge Mobile App

Flutter 3.44.4 / Dart 3.12.2 application shell for the order recommendations flow.

The generated OpenAPI client is kept as a local package at `packages/challenge_api` and is referenced from this app through `pubspec.yaml`.

Handwritten Flutter code wires the generated client through `hooks_riverpod` providers declared with `riverpod_annotation` in `lib/api/api_providers.dart`. Recommendation state uses Freezed in `lib/recommendations/data/recommendations_controller.dart`; recommendation UI widgets live under `lib/recommendations/widgets/`.

Runtime API configuration uses Dart defines:

- `API_BASE_URL`, default `http://localhost:8000`
- `API_TOKEN`, default `admin-token`

`flutter_lints` is pinned to 5.0.0 because 6.x pulls `strict_top_level_inference`, which can still warn in current analyzer integrations.

Useful commands:

```bash
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run
```

Override the defaults when needed:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8000 \
  --dart-define=API_TOKEN=store-token:store_a
```
