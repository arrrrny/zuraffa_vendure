import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/runtime.dart';

AppFailure failureOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => throw TestFailure(
    'expected a failure, got $value',
  ),
  Err<T, AppFailure>(:final failure) => failure,
};

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

void main() {
  test('an unseeded root is a typed fake_unscripted failure', () async {
    final commerce = VendureCommerce.create(
      port: FakeGraphqlPort(handler: InMemoryVendureServer().handle),
    );

    final failure = failureOf(await commerce.order.activeOrder());

    expect(failure.code, 'vendure.fake_unscripted');
  });

  test('a seeded null answers the empty success', () async {
    final client = FakeVendureClient();
    client.server.seedNull('activeOrder');

    final result = await client.commerce.order.activeOrder();

    expect(result, isA<Ok<Order?, AppFailure>>());
    expect(valueOf(result), isNull);
  });

  test('a seeded value answers verbatim', () async {
    final client = FakeVendureClient();
    client.server.set('activeOrder', VendureFixtures.orderWire());

    final order = valueOf(await client.commerce.order.activeOrder());

    expect(order?.id, isNotEmpty);
  });
}
