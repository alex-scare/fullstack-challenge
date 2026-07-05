# Challenge Mobile App

Flutter 3.44.4 / Dart 3.12.2 application shell for the order recommendations flow.

The generated OpenAPI client is kept as a local package at `packages/challenge_api` and is referenced from this app through `pubspec.yaml`.

Handwritten Flutter code wires the generated client through Riverpod providers in `lib/api/api_providers.dart`.

Runtime API configuration uses Dart defines:

- `API_BASE_URL`, default `http://localhost:8000`
- `API_TOKEN`, default empty

`flutter_lints` is pinned to 5.0.0 because 6.x pulls `strict_top_level_inference`, which can still warn in current analyzer integrations.

Useful commands:

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```
