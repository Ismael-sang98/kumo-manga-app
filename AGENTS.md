# Repository Guidelines

## Project Structure & Module Organization

Kumo is a multi-platform Flutter application. Application code lives in `lib/`:

- `config/` contains build-time application settings.
- `models/` defines AniList data objects.
- `providers/` owns state, persistence, and API coordination through Provider.
- `screens/` contains pages and navigation flows.
- `services/` contains OAuth, secure storage, downloads, and platform-specific implementations.

Tests live in `test/` and mirror the feature or class under test (for example, `lib/services/anilist_oauth.dart` is covered by `test/anilist_oauth_test.dart`). Native platform projects are under `android/`, `ios/`, `macos/`, `linux/`, `windows/`, and `web/`. Generated output belongs in `build/` and must not be committed. There is currently no application asset directory; declare new assets in `pubspec.yaml`.

## Build, Test, and Development Commands

- `flutter pub get`: install locked dependencies.
- `flutter run`: launch the app on a connected device or emulator.
- `dart format lib test`: format production and test Dart files.
- `flutter analyze`: enforce `flutter_lints` and catch static errors.
- `flutter test`: run the complete Flutter test suite.
- `flutter build apk --debug`: produce `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter build apk --dart-define=ANILIST_CLIENT_ID=12345`: build with another public AniList client.

Run formatting, analysis, and tests before submitting changes.

## Coding Style & Naming Conventions

Use Dart's standard two-space indentation and accept `dart format` output. Name files and directories in `snake_case`, types in `UpperCamelCase`, and variables, methods, and providers in `lowerCamelCase`. Prefer small widgets, immutable models, `const` constructors, and injected HTTP/storage dependencies for testability. Keep platform-specific code behind the existing `_io.dart` and `_stub.dart` pattern.

## Testing Guidelines

Use `flutter_test`; name files `*_test.dart` and describe behavior in test names. Add unit tests for parsing, caching, OAuth validation, and persistence changes. Add widget tests when navigation, loading, error, or theme behavior changes. No coverage threshold is configured, but changed logic should have regression coverage.

## Commit & Pull Request Guidelines

This repository has no commit history yet, so no established convention exists. Use concise Conventional Commit subjects such as `fix: validate AniList OAuth state` or `feat: add offline chapter cleanup`. Pull requests should explain user-visible behavior, list validation commands, link relevant issues, and include screenshots for UI changes. Keep unrelated refactors separate.

## Security & Configuration

Never commit AniList tokens, client secrets, signing keys, or local environment files. The AniList Client ID is public and configured in `lib/config/app_config.dart`; tokens must remain in `flutter_secure_storage`. Preserve the exact OAuth callback `mangaapp://callback` when changing platform manifests or AniList configuration.
