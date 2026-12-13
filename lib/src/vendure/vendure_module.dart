import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import '../domain/datasources/vendure_datasource.dart';
import '../domain/entities/exports.dart';
import '../v8/vendure_failure.dart';

/// The Vendure composition unit of the durable substrate (issue #23,
/// zuraffa_core#291).
///
/// It is a DESCRIPTOR, not a service locator: it never exposes `get<T>()` and
/// never keys anything by [Type]. What it owns is the three bootstrap phases:
///
/// 1. [registerDescriptors] registers every generated Vendure entity
///    descriptor, so a recovered record's type is already known before the
///    store hydrates.
/// 2. [configure] contributes the transport failure classifier that maps the
///    Vendure datasource's own exceptions onto the v8 [AppFailure] vocabulary.
/// 3. [start] / [stop] are the ordered lifecycle; [stop] is idempotent and
///    safe after a partial start.
final class VendureModule extends ZfaModule {
  VendureModule();

  /// Stable module id.
  @override
  String get id => 'vendure';

  @override
  void registerDescriptors(ZfaTypeRegistry registry) {
    for (final descriptor in vendureEntityDescriptors) {
      registry.register(descriptor);
    }
  }

  @override
  void configure(ZfaBootstrapBuilder builder) {
    builder.registerFailureClassifier(
      const VendureFailureClassifier().classify,
    );
  }

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    if (_started) return const Ok<void, AppFailure>(null);
    _started = true;
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<void> stop() async {
    _started = false;
  }

  bool _started = false;
}

/// Every generated Vendure entity descriptor, in name order.
const List<ZorphyEntityDescriptor> vendureEntityDescriptors =
    <ZorphyEntityDescriptor>[
      Address.descriptor,
      Asset.descriptor,
      AuthenticationMethod.descriptor,
      Channel.descriptor,
      Collection.descriptor,
      CollectionBreadcrumb.descriptor,
      CollectionTranslation.descriptor,
      Country.descriptor,
      CurrentUser.descriptor,
      CurrentUserChannel.descriptor,
      Customer.descriptor,
      CustomerGroup.descriptor,
      Facet.descriptor,
      FacetTranslation.descriptor,
      FacetValue.descriptor,
      FacetValueTranslation.descriptor,
      Fulfillment.descriptor,
      HistoryEntry.descriptor,
      Order.descriptor,
      OrderLine.descriptor,
      Payment.descriptor,
      PaymentMethod.descriptor,
      PaymentMethodQuote.descriptor,
      PaymentMethodTranslation.descriptor,
      Product.descriptor,
      ProductOption.descriptor,
      ProductOptionGroup.descriptor,
      ProductOptionGroupTranslation.descriptor,
      ProductOptionTranslation.descriptor,
      ProductTranslation.descriptor,
      ProductVariant.descriptor,
      ProductVariantTranslation.descriptor,
      Promotion.descriptor,
      PromotionTranslation.descriptor,
      Province.descriptor,
      Refund.descriptor,
      Region.descriptor,
      RegionTranslation.descriptor,
      Role.descriptor,
      SearchResultAsset.descriptor,
      Seller.descriptor,
      ShippingLine.descriptor,
      ShippingMethod.descriptor,
      ShippingMethodQuote.descriptor,
      ShippingMethodTranslation.descriptor,
      Surcharge.descriptor,
      Tag.descriptor,
      TaxCategory.descriptor,
      TaxRate.descriptor,
      UpdateAddressInput.descriptor,
      User.descriptor,
      Zone.descriptor,
    ];

/// Maps the Vendure transport's own errors onto the v8 failure vocabulary.
///
/// It answers `null` for anything it does not recognize, so the kernel's
/// default classification keeps applying to unrelated errors.
final class VendureFailureClassifier
    implements ZfaFailureClassifier<AppFailure> {
  const VendureFailureClassifier();

  @override
  AppFailure? classify(Object error, StackTrace? stackTrace) {
    if (error is VendureDataSourceException) {
      final vendorCode = error.statusCode?.toString();
      final status = error.statusCode;
      if (status == 401) {
        return AppFailure.unauthenticated(
          message: error.message,
          code: vendorCode,
        );
      }
      if (status == 403) {
        return AppFailure.policyDenied(
          message: error.message,
          code: vendorCode,
        );
      }
      if (status == 408 || status == 504) {
        return AppFailure.timeout(message: error.message, code: vendorCode);
      }
      if (error.cause is TimeoutException) {
        return AppFailure.timeout(message: error.message, code: vendorCode);
      }
      return AppFailure.network(
        message: error.message,
        statusCode: status,
        reason: status == null
            ? NetworkFailureReason.connect
            : NetworkFailureReason.unknown,
        vendorCode: vendorCode,
      );
    }
    if (error is VendureFailure) {
      return switch (error) {
        VendureCancelledFailure() => AppFailure.cancelled(
          message: error.message,
        ),
        VendureDeadlineFailure() => AppFailure.timeout(message: error.message),
        VendureMalformedGraphQLFailure() => AppFailure.boundaryViolation(
          message: error.message,
          violations: const <FieldViolation>[],
        ),
        VendureTransportFailure() => AppFailure.network(
          message: error.message,
          statusCode: error.statusCode,
          vendorCode: error.cause?.runtimeType.toString(),
        ),
        VendureUnknownTypenameFailure() => AppFailure.boundaryViolation(
          message: error.message,
          violations: const <FieldViolation>[],
        ),
        VendureBoundaryFailure() => AppFailure.boundaryViolation(
          message: error.message,
          violations: <FieldViolation>[
            for (final violation in error.violations)
              FieldViolation(
                path: violation.path,
                expected: violation.expected,
                actual: violation.actual,
              ),
          ],
        ),
      };
    }
    if (error is TimeoutException) {
      return AppFailure.timeout(message: '$error');
    }
    return null;
  }
}
