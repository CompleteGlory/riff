# dio_factory_test

A mistyped password-reset code sent people back to the login screen. The server
answers it with a 401, and the interceptor took every 401 as an expired session
unless the endpoint was on a short list that left out the reset endpoints, Apple
sign-in and the admin login.

## What's covered

- a 401 from each endpoint used while signed out reaches the caller with the
  server's own message, and ends nothing
- a 401 from any other endpoint, with no refresh token stored, still ends the
  session

## Gotchas

- `DioFactory.dio` is static, so each test clears it.
- A new endpoint that is used while signed out belongs in
  `DioFactory._authEndpoints`, and in the list here.
