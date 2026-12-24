# safe_http_logger_test

Production builds printed the bearer token on every request and both session
cookies on every login, because `PrettyDioLogger` was installed unconditionally
with headers on and `print` is not stripped from a release binary.

## What's covered

- outside a debug build, `create` returns null, so no logger is installed
- request headers (`Authorization`, `Cookie`) and response headers
  (`set-cookie`) never reach the output, while an ordinary body still does
- endpoints that carry a credential in the body are not logged at all

## Gotchas

- Tests run in debug mode, so `enabled` is passed explicitly. The release
  behaviour comes from its default, `kDebugMode`.
- A new endpoint that takes a password or token must be added to
  `_credentialPaths`, and to the table here.
