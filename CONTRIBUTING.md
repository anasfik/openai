# Contributing to dart_openai

Thanks for helping improve this unofficial SDK. Use [GitHub Issues](https://github.com/anasfik/openai/issues) for bugs and feature requests; report suspected vulnerabilities using [SECURITY.md](SECURITY.md).

## Development

Use a Dart SDK compatible with [pubspec.yaml](pubspec.yaml). From the repository root:

```sh
dart pub get
dart analyze
dart test
```

Format changed Dart files with `dart format <paths>`. The existing GitHub Actions workflow runs `dart test`.

## Changes and tests

- Keep changes focused and follow the existing resource layout in `lib/src/instance/<module>/` and model layout in `lib/src/core/models/<module>/`.
- For API changes, cite the relevant official API reference or specification and test request serialization and response decoding.
- Use mocked HTTP for automated regressions, including malformed responses, streaming or retry behavior when relevant. Live integration tests are optional; use explicitly authorized credentials and avoid running paid requests by default.
- Preserve the global facade and per-client APIs where practical. Clearly explain any breaking change and update examples and [CHANGELOG.md](CHANGELOG.md) when needed.
- Do not commit provider API keys, tokens or customer data.

## Pull requests

Describe the problem, solution, affected resource, compatibility implications, and verification. Keep the existing Conventional Commits convention (for example, `fix: handle missing response fields`). Report checks you actually ran and explain anything skipped.
