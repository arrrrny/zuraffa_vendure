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
}
