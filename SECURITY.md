# Security policy

This policy covers the unofficial `dart_openai` Dart/Flutter SDK.

Please report a suspected vulnerability privately by emailing [work@gwhyyy.com](mailto:work@gwhyyy.com). Do not open a public issue or pull request containing vulnerability details, credentials, or private user data.

Never ship a long-lived provider API key inside a browser or distributed mobile/desktop app. Keep private credentials on a trusted backend; use provider-supported limited credentials for flows that require client-side access. If a key is exposed, revoke or rotate it with its provider. Do not publish request or response logs without checking their contents.

A useful report includes:

- The SDK version, Dart/Flutter version, platform, and affected provider.
- The failing or vulnerable request/response shape, with all keys, tokens, headers, personal data, and organization/project identifiers removed.
- A minimal reproduction using placeholders or mocked HTTP, expected behavior, and possible impact.

When practical, reproduce against the latest published release and state the exact version you tested. Coordinate disclosure with the maintainer before publishing technical details. There is no guaranteed response or fix deadline.

For ordinary bugs, feature requests, or usage questions without sensitive information, use [GitHub Issues](https://github.com/anasfik/openai/issues).
