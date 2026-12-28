import 'dart:io';

import 'src/req_commerce.dart';
import 'src/req_domain_ops.dart';
import 'src/req_helpers.dart';
import 'src/req_testing.dart';
import 'src/reqs_runtime.dart';

Future<void> main() async {
  final counts = ReqCounts();
  try {
    await runReq(
      'REQ-01',
      'VendureConfig, VendureModule Lifecycle & Money Conversion',
      counts,
      req01ConfigModuleAndMoney,
    );
    await runReq(
      'REQ-02',
      'VendureClient, Exchange Wire Types & Pooled Subscriptions',
      counts,
      req02ClientAndExchangeWire,
    );
    await runReq(
      'REQ-03',
      'Channel, Market & App Check Interceptors',
      counts,
      req03ChannelAndAppCheckInterceptors,
    );
    await runReq(
      'REQ-04',
      'Session Token Rotation, Credential Persistence & Reactive Signal',
      counts,
      req04SessionRotationAndCredentials,
    );
    await runReq(
      'REQ-05',
      'Commerce Gateway, Decoding Helpers, Admin Registry & System Facade',
      counts,
      req05CommerceGatewayAndDecodeHelpers,
    );
    await runReq(
      'REQ-06',
      'Commerce Intents, Wire Codecs & Built-In Query Builders',
      counts,
      req06CommerceIntentsAndQueries,
    );
    await runReq(
      'REQ-07',
      'Commerce Use Cases, Caching & Stream Helpers',
      counts,
      req07CommerceUseCasesAndCaching,
    );
    await runReq(
      'REQ-08',
      'Auth, Customer & Currency/Tax Policy Facades',
      counts,
      req08AuthCustomerAndPolicyFacades,
    );
    await runReq(
      'REQ-09',
      'Catalog, Orders, Durable Outbox & Store Repository',
      counts,
      req09CatalogOrdersOutboxAndRepository,
    );
    await runReq(
      'REQ-10',
      'Deterministic Zero-Network Testing Harness',
      counts,
      req10TestingHarness,
    );
    await runReq(
      'REQ-11',
      'Domain Ops: Catalog, Collections, Facets & Search',
      counts,
      req11CatalogCollectionsFacetsSearch,
    );
    await runReq(
      'REQ-12',
      'Domain Ops: Cart & Order Lines',
      counts,
      req12CartAndOrderLines,
    );
    await runReq(
      'REQ-13',
      'Domain Ops: Checkout, Shipping & Payment',
      counts,
      req13CheckoutShippingPayment,
    );
    await runReq(
      'REQ-14',
      'Domain Ops: Customer Auth & Verification',
      counts,
      req14CustomerAuthAndVerification,
    );
    await runReq(
      'REQ-15',
      'Domain Ops: Customer Profile & Addresses',
      counts,
      req15CustomerProfileAndAddresses,
    );
    await runReq(
      'REQ-16',
      'Domain Ops: Channels, Countries & URL Endpoints',
      counts,
      req16ChannelsCountriesAndUrlEndpoints,
    );
  } catch (error, stackTrace) {
    stderr.writeln('FAIL: $error\n$stackTrace');
    exitCode = 1;
    return;
  }

  print(
    'Summary: ${counts.passed} PASS, ${counts.workaround} WORKAROUND, ${counts.blocked} BLOCKED',
  );
  print('ALL CHECKS PASSED');
}
