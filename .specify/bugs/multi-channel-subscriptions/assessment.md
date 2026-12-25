# Bug Assessment: multi-channel/multi-market WS subscriptions silently rebind

- **Slug**: multi-channel-subscriptions
- **Created**: 2026-12-25T00:00:00Z
- **Source**: https://github.com/arrrrny/zuraffa_vendure/issues/68
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

Two blockers in `zuraffa_vendure`:

1. `VendureClient` stores one mutable `_subscriptionContext` and one shared
   `_subscriptionPort` (`lib/src/v8/vendure_client.dart:170-196`). `subscribe()`
   refuses only a differing `channelToken`; when two subscriptions share a
   channel but differ in market (`languageTag`/`countryCode`/`currencyCode`),
   the second `subscribe()` silently overwrites `_subscriptionContext`, so on
   reconnect the first subscription re-authenticates under the second market's
   headers. The client's concurrent multi-market design is broken.
2. `arrrrny/zik_zak` is pinned to `vendure`/`zuraffa_graphql`
   `8.0.0-dev.61` because `8.0.0-dev.63` shipped a null-unsafe
   `FacetValueFilterParameter.toWire()`. PR #65 fixed the nullability on
   master (published as `8.0.0-dev.64`).

## Symptom

Two live subscriptions on one `VendureClient` in different markets (same
channel) share one WebSocket connection and one `_subscriptionContext`; the
second subscription wins, and the first subscription's reconnect re-auths
under the wrong market headers. Expected: one isolated transport and
`connection_init` per `(channelToken, languageTag, countryCode, currencyCode)`,
each resolving its own live bearer token on every (re)connect.

## Reproduction

1. Build a `VendureClient` with a single fixed `subscriptionPort`.
2. `subscribe()` on market `de_AT/AT/EUR`, then `subscribe()` on
   `en_US/US/USD` (same channel token). Current code accepts the second and
   overwrites `_subscriptionContext`; a reconnect re-sends the US headers for
   the EU subscription. (Fixed below: refused with `subscription_channel_conflict`.)

## Suspected Code Paths

- `lib/src/v8/vendure_client.dart:72` — `ZfaContext? _subscriptionContext` (single mutable slot).
- `lib/src/v8/vendure_client.dart:67` — `GraphqlPort? _subscriptionPort` (single shared transport).
- `lib/src/v8/vendure_client.dart:170-196` — `subscribe()` channel-only conflict check + unconditional `_subscriptionContext = context`.
- `lib/src/v8/vendure_module.dart:95-120` — one eager `WsGraphqlTransport` shared by the whole module.

## Root Cause Hypothesis

High confidence. The client models exactly one WebSocket connection (`_subscriptionPort`) and one
`connection_init` context (`_subscriptionContext`), but the API and the module's
`wsEndpoint` wiring imply concurrent multi-market subscriptions. A shared
socket carries one `connection_init`, so per-key isolation requires a keyed pool of
transport ports, each with its own immutable context and a `connectionParamsProvider`
that re-reads the live bearer token on every (re)connect. Single-port callers must be
refused (not silently rebound) on any key mismatch — channel OR market.

## Proposed Remediation

**Preferred**: replace the single port/context with a keyed pool.
- Key = canonical `(channelToken ?? '', market.languageTag, market.countryCode, market.currencyCode)` (empty for null market).
- New optional `subscriptionPortFactory` (`GraphqlPort Function(String connectionKey, Future<Map<String, Object?>> Function() connectionParamsProvider)`); `VendureModule` supplies it (default) when `wsEndpoint != null`, lazily opening one isolated `WsGraphqlTransport` per key, each with its own immutable context and a provider reading `_sessionInterceptor.authToken` live on every (re)connect.
- Fixed-`subscriptionPort` mode (backwards compat): reject any key mismatch (channel OR market) with `subscription_channel_conflict` instead of overwriting.
- Track active subscriptions per pooled transport; `VendureClient.dispose()` / `VendureModule.stop()` await `close()` on every pooled transport, isolated per transport so one failing socket cannot leak the rest.
- Add unit tests: (a) two concurrent markets/channels reconnect with distinct headers + rotated token, (b) single-port market-conflict refusal, (c) clean multi-transport teardown, (d) `FacetValueFilterParameter.toWire()` round-trip.

**Files likely to change**: `lib/src/v8/vendure_client.dart`, `lib/src/v8/vendure_module.dart`, `test/v8/vendure_client_test.dart`, `test/v8/vendure_module_test.dart`.

**Tests to add or update**: the four acceptance unit tests above, plus a module-level integration test proving the factory default isolates two markets over a real WS server.

## Risks & Considerations

- Public API additive (new optional constructor param) — no breakage for single-port callers.
- `subscriptionConnectionParams()` semantics in factory mode (multi-context): returns the most recent pooled context; single-port behavior unchanged (pins K21/K22).
- Teardown must not close caller-owned injected single ports; only pooled factory transports are closed by the client.

## Open Questions

- none blocking
