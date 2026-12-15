## 0.0.1

- Initial version.

## 0.0.2

- Added line items support.

## 0.0.3

- Documentation updated.

## 0.0.4

- Improve line items support.

## 0.1.0

- Added the `thinking` parameter (Thinking Mode: `light` or `deep`).
- Decode API responses as UTF-8.
- Allow Dart 3 (SDK constraint `<4.0.0`).

## 0.2.0

- Support client-scoped API keys (`vrfk_...`): they are sent as `Authorization: Bearer <key>` and don't need a username. Pass `null` as the username or use `VeryfiDart.withClientScopedKey`. Legacy keys are still sent as `apikey <username>:<key>`.
- Client-scoped keys only work with API v8: any other `apiVersion` throws an `ArgumentError`.
- `request()` with a client-scoped key throws an `ArgumentError` before sending for routes that don't accept them (client keys, TLS certificate, OCR counts, global tags).
