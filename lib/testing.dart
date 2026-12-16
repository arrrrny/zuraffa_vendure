/// Deterministic, zero-network testing harness for the v8 commerce layer.
///
/// ```dart
/// import 'package:vendure/testing.dart';
/// import 'package:vendure/vendure.dart';
///
/// final client = FakeVendureClient();
/// client.server.set('products', VendureFixtures.connection([
///   VendureFixtures.productWire(),
/// ]));
/// final page = await client.commerce.catalog.products();
/// ```
///
/// [FakeVendureClient] wires a [FakeGraphqlPort] in front of an
/// [InMemoryVendureServer], a [ZfaVirtualClock] for both clocks and a
/// [ZfaStore] for the repositories: no socket, no wall clock, no sleeps.
library;

export 'src/v8/testing/fake_graphql_port.dart';
export 'src/v8/testing/fake_vendure_client.dart';
export 'src/v8/testing/in_memory_vendure_server.dart';
export 'src/v8/testing/vendure_fixtures.dart';
