The facade is the application-facing lifecycle boundary for the typed commerce client. It does not implement transport or repository behavior itself; it composes those services, exposes controlled replacement points, and releases the resources it owns. This page focuses on that lifecycle contract: **initialization**, **runtime capability replacement**, and **teardown**.

Sources: [Vendure](lib/src/vendure/vendure.dart#L20-L81), [Vendure](lib/src/vendure/vendure.dart#L103-L170)

## Lifecycle at a Glance

The facade has three explicit phases. Construction creates an uninitialized composition object. Initialization builds the service graph. Runtime setters can then replace selected capabilities without rebuilding the facade. Disposal is separate and releases the active outbound adapter.

```mermaid
flowchart LR
    A[Construct Vendure] --> B[Initialize]
    B --> C[Ready Client]
    C --> D[Replace Capability]
    D --> C
    C --> E[Dispose]
    B --> F[Initialization Failure]
    F --> G[Dispose Partial Graph]
```

The default constructor only assigns the service locator and an uninitialized state. The named `Vendure.create` constructor performs composition immediately by calling `initialize`. This means callers choose between deferred initialization and a ready-to-use instance at construction time.

Sources: [Vendure](lib/src/vendure/vendure.dart#L83-L101), [Vendure](lib/src/vendure/vendure.dart#L372-L379)

## Initializers and Composition

`Vendure.create` accepts an endpoint, an optional HTTP client, and an optional outbound port. It supplies defaults for the service locator, schema provider, logger, header link, and retry policy before delegating to `initialize`. The initialization method is the actual composition point: it resolves or creates the schema, constructs the outbound adapter, creates the request link chain, and builds repositories and use cases.

| Input | Default when omitted | Role during initialization |
|---|---|---|
| `endpoint` | Required | Target GraphQL endpoint passed to adapter construction |
| `httpClient` | New `graphql.Client` | HTTP transport used by the default adapter |
| `port` | New `GraphQLAdapter` | Outbound contract implementation |
| `serviceLocator` | New `VendureServiceLocator` | Service resolution and instance ownership |
| `schemaProvider` | `DefaultSchemaManifestProvider` | Supplies the generated schema manifest |
| `headerLink` | `DefaultHeaderLink` | Builds the request link chain |
| `logger` | `VendureLogger` | Receives initialization and disposal diagnostics |
| `retryPolicy` | `DefaultRetryPolicy` | Supplies transient retry behavior |

Sources: [Vendure](lib/src/vendure/vendure.dart#L372-L410), [Vendure](lib/src/vendure/vendure.dart#L412-L455)

Initialization is guarded by `_initialized`; repeated calls do not recompose the graph. If composition fails after the adapter has been created, the facade disposes that adapter and rethrows. The service locator is configured afterward with the adapter and composed services, making initialization the point where the facade’s service graph becomes externally usable.

Sources: [Vendure](lib/src/vendure/vendure.dart#L412-L481), [Vendure](lib/src/vendure/vendure.dart#L483-L501)

## Runtime Setters

Runtime setters are deliberate capability replacements, not general-purpose dependency injection. Each setter validates initialization state, records an initialization log entry, and delegates the actual replacement to the service locator. The facade therefore preserves a consistent audit trail while keeping service ownership centralized.

| Setter | Replaced capability | Guard |
|---|---|---|
| `setSchemaProvider` | Schema manifest provider | Facade initialized |
| `setHeaderLink` | Request header/link builder | Facade initialized |
| `setLogger` | Logger | Facade initialized |
| `setOutboundPort` | Outbound transport adapter | Facade initialized |
| `setRetryPolicy` | Transient retry policy | Facade initialized |

Sources: [Vendure](lib/src/vendure/vendure.dart#L214-L262), [Vendure](lib/src/vendure/vendure.dart#L288-L370)

These methods do not reconstruct repositories or use cases. Their contract is replacement of the selected service in the existing locator. The setter surface is also directly pinned by the facade test suite, which verifies that each setter reaches the locator and that calls before initialization fail.

Sources: [facade_suite_test.dart](test/facade_suite_test.dart#L59-L123)

## Teardown and Ownership

`dispose` is idempotent at the facade boundary. It emits a debug log, delegates to the service locator, and marks the facade uninitialized. The locator performs the substantive cleanup: it disposes the active outbound port, disposes the schema provider when it implements `SchemaProviderLifecycle`, clears all registered services, and resets its own state.

```mermaid
flowchart TD
    D[Vendure.dispose] --> L[ServiceLocator.dispose]
    L --> P{Adapters to dispose}
    P -->|Yes| A[Dispose active port]
    P -->|No| S[Skip port disposal]
    A --> M[Dispose lifecycle schema provider]
    M --> C[Clear service registrations]
    C --> R[Reset locator state]
```

The ownership rule is important: the facade does not independently dispose arbitrary runtime replacements. Teardown acts on the locator’s currently registered adapter set and lifecycle-aware schema provider. Tests verify active-port disposal, preservation of the original adapter when a replacement is installed, and disposal of isolated adapter sets.

Sources: [Vendure](lib/src/vendure/vendure.dart#L264-L286), [service_locator.dart](lib/src/vendure/service_locator.dart#L153-L199), [facade_suite_test.dart](test/facade_suite_test.dart#L125-L143), [isolated_clone_resolution_test.dart](test/isolated_clone_resolution_test.dart#L149-L174)

## Lifecycle Failure and Debug Contract

Initialization failures follow a resource-safety rule rather than leaving a partially composed facade silently usable. The facade logs the failure, attempts cleanup of the newly created port, and rethrows the original error. The tests pin both the exception propagation and the cleanup call.

Sources: [Vendure](lib/src/vendure/vendure.dart#L457-L481), [facade_suite_test.dart](test/facade_suite_test.dart#L145-L158)

Debug construction is intentionally outside the normal initialized lifecycle. `Vendure.debugConstruct` resolves the locator and schema provider, constructs a debug service graph, and returns a facade without calling `initialize`. This supports isolated inspection or test composition while preserving the standard initializer as the production composition path.

Sources: [Vendure](lib/src/vendure/vendure.dart#L188-L212), [Vendure](lib/src/vendure/vendure.dart#L503-L529)

## Developer Checklist

Use the facade lifecycle deliberately: construct with `Vendure.create` when the graph should be ready immediately, or use the default constructor followed by `initialize` when setup must be staged. Install runtime replacements only after initialization, and call `dispose` when the facade’s active service graph is no longer needed. Treat setters as replacement operations and teardown as locator-directed resource release.

Sources: [Vendure](lib/src/vendure/vendure.dart#L83-L101), [Vendure](lib/src/vendure/vendure.dart#L214-L286)

For the surrounding composition model, continue to [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters). For registration and resolution mechanics behind the facade, read [Service Location and Instance Lifecycle](13-service-location-and-instance-lifecycle). For the transport contract being replaced and disposed, continue to [The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters).