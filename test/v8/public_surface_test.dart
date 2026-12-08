import 'package:test/test.dart';
import 'package:vendure/v8.dart';
import 'package:vendure/vendure.dart' as barrel;

/// Architectural contract 3 of issue #19: the v8 surface is public. A consumer
/// names every v8 type through `package:vendure/vendure.dart` (or the focused
/// `package:vendure/v8.dart`) and never reaches into `package:vendure/src/…`
/// or re-implements a transport.
void main() {
  group('v8 public surface', () {
    test('P1: the v8 barrel and the main barrel expose the same types', () {
      expect(
        const VendorSurfaceProbe().describe(),
        'ch-eu/NormalizedListing/false/query/false',
      );
      expect(barrel.SellerKey, SellerKey);
      expect(barrel.NormalizedListing, NormalizedListing);
      expect(barrel.VendureExecutionContext, VendureExecutionContext);
      expect(barrel.MockGraphQLOperations, MockGraphQLOperations);
    });

    test('P2: every v8 intent kind is a first-class type', () {
      final intends = <VendureIntent>[
        VendureQueryIntent(operation: 'q', document: 'query Q { q }'),
        VendureMutationIntent(operation: 'm', document: 'mutation M { m }'),
        VendureListIntent(operation: 'l', document: 'query L { l }'),
        VendureSubscriptionIntent(
          operation: 's',
          document: 'subscription S { s }',
          variables: const {'id': '1'},
        ),
      ];

      expect(intends.map((i) => i.kind), [
        VendureIntentKind.query,
        VendureIntentKind.mutation,
        VendureIntentKind.list,
        VendureIntentKind.subscription,
      ]);
      expect(intends.last.variables, {'id': '1'});
    });

    test('P3: a consumer can script a transport end to end without the SDK internals', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [
          VendureMockFrame.data(const {
            'activeOrder': {'id': 'o1'},
          }),
        ]);
      final source = VendureV8DataSource(transport: transport);

      final outcome = await source.execute<Map<String, Object?>>(
        intent: VendureQueryIntent(
          operation: 'activeOrder',
          document: 'query ActiveOrder { activeOrder { id } }',
        ),
        context: VendureExecutionContext.root(),
        sellerKey: const SellerKey(channelId: 'ch-eu', sellerId: 'sportzone'),
        currency: 'EUR',
        schemaVersion: canonicalSchemaVersion,
        decode: (wire) => wire,
      );

      expect(outcome, isA<VendureOk<Map<String, Object?>>>());
      expect(transport.requests.single.operation, 'activeOrder');
    });

    test(
      'P4: the 7.x port composes with the v8 seam through one adapter',
      () async {
        final port = barrel.InMemoryVendureDataSource(
          script: const {
            'activeOrder': {'id': 'o1'},
          },
        );
        final transport = VendurePortTransport(port: port);
        final source = VendureV8DataSource(transport: transport);

        final outcome = await source.execute<Map<String, Object?>>(
          intent: VendureQueryIntent(
            operation: 'activeOrder',
            document: 'query ActiveOrder { activeOrder { id } }',
            expectedDataType: 'activeOrder',
          ),
          context: VendureExecutionContext.root(),
          sellerKey: const SellerKey(channelId: 'ch-eu', sellerId: 'sportzone'),
          currency: 'EUR',
          schemaVersion: canonicalSchemaVersion,
          decode: (wire) => wire,
        );

        expect(outcome, isA<VendureOk<Map<String, Object?>>>());
        expect(port.requests, hasLength(1));
      },
    );
  });
}

/// Compile-time proof that the types resolve from the public barrels: the class
/// would not compile if any of them lived behind `package:vendure/src/…`.
final class VendorSurfaceProbe {
  const VendorSurfaceProbe();

  String describe() {
    // Naming each type is the compile-time proof: any of them living behind
    // package:vendure/src would not resolve from the public barrel.
    const seller = SellerKey(channelId: 'ch-eu', sellerId: 'sportzone');
    final intent = VendureQueryIntent(
      operation: 'q',
      document: 'query Q { q }',
    );
    final context = VendureExecutionContext.root();
    final listing = NormalizedListing.fromWire(const {});
    return '${seller.channelId}/$NormalizedListing/'
        '${context.cancellation.isCancelled}/${intent.kind.name}/'
        '${listing.isOk}';
  }
}
