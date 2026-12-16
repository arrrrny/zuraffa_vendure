import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

import 'vendure_commerce_gateway.dart';

/// Reads [value] as a JSON object, or raises a typed boundary failure.
Map<String, Object?> commerceObject(Object? value, {required String path}) {
  if (value is Map<String, Object?>) return value;
  if (value is Map) {
    return value.map((key, item) => MapEntry('$key', item));
  }
  throw AppFailure.unexpected(
    message: 'Expected a JSON object at $path, got ${value.runtimeType}',
    code: 'vendure.boundary',
  );
}

/// Reads [value] as a JSON array, or raises a typed boundary failure.
List<Object?> commerceList(Object? value, {required String path}) {
  if (value is List) return value;
  throw AppFailure.unexpected(
    message: 'Expected a JSON array at $path, got ${value.runtimeType}',
    code: 'vendure.boundary',
  );
}

/// Reads [field] as a JSON object from an operation's payload.
Map<String, Object?> commerceField(
  VendureCommercePayload payload,
  String field,
) => commerceObject(payload[field], path: '/$field');

/// Reads [field] as a JSON array from an operation's payload.
List<Object?> commerceFieldList(VendureCommercePayload payload, String field) =>
    commerceList(payload[field], path: '/$field');

/// Unwraps a zorphy boundary decode or raises a typed failure naming every
/// field violation.
T commerceEntity<T>(
  ZorphyBoundaryResult<T> result, {
  required String path,
}) => switch (result) {
  BoundaryOk<T>(:final value) => value,
  BoundaryErr<T>(:final violations) => throw AppFailure.unexpected(
    message:
        'Boundary decode failed at $path: '
        '${violations.map((v) => '${v.path} expected ${v.expected} got ${v.actual}').join('; ')}',
    code: 'vendure.boundary',
  ),
};

/// The union branches Vendure answers a mutation with instead of its payload.
const Set<String> vendureErrorTypenames = <String>{
  'ErrorResult',
  'InsufficientStockError',
  'NegativeQuantityError',
  'OrderLimitError',
  'OrderModificationError',
  'NoActiveOrderError',
  'AlreadyLoggedInError',
  'NotVerifiedError',
  'InvalidCredentialsError',
  'IdentifierChangeTokenExpiredError',
  'IdentifierChangeTokenInvalidError',
  'PasswordValidationError',
  'NativeAuthStrategyError',
  'EmailAddressConflictError',
  'CustomerNotVerifiedError',
  'GuestCheckoutError',
  'OrderStateTransitionError',
  'PaymentFailedError',
  'PaymentDeclinedError',
  'IneligibleShippingMethodError',
  'IneligiblePaymentMethodError',
  'CouponCodeExpiredError',
  'CouponCodeInvalidError',
  'CouponCodeLimitError',
  'OrderInterceptorError',
  'OrderTaxModeError',
};

/// Whether [payload] is one of Vendure's error-union branches.
bool isVendureErrorPayload(Map<String, Object?> payload) {
  final typename = payload['__typename'];
  if (typename is String && vendureErrorTypenames.contains(typename)) {
    return true;
  }
  return payload['errorCode'] is String;
}

/// Raises the typed failure a Vendure error-union branch describes.
///
/// The union is the server's own vocabulary (`errorCode` + `message`), mapped
/// onto the kernel's closed failure union: an auth error is
/// [AppFailure.unauthenticated], a state conflict is [AppFailure.conflict],
/// and everything else keeps the server's code on [AppFailure.unexpected].
Never commerceUnionError(
  Map<String, Object?> error, {
  required String operation,
}) {
  final code =
      error['errorCode']?.toString() ??
      error['__typename']?.toString() ??
      'vendure.error';
  final message =
      error['message']?.toString() ?? 'The $operation operation failed';
  switch (code) {
    case 'NOT_AUTHENTICATED_ERROR':
    case 'INVALID_CREDENTIALS_ERROR':
    case 'NATIVE_AUTH_STRATEGY_ERROR':
      throw AppFailure.unauthenticated(
        message: message,
        code: code,
        provider: 'vendure',
        renewalHint: 'Authenticate again to renew the session.',
      );
    case 'FORBIDDEN_ERROR':
      throw AppFailure.policyDenied(message: message, code: code);
    case 'ORDER_MODIFICATION_ERROR':
    case 'ORDER_STATE_TRANSITION_ERROR':
    case 'EMAIL_ADDRESS_CONFLICT_ERROR':
    case 'ALREADY_LOGGED_IN_ERROR':
      throw AppFailure.conflict(message: message, code: code);
    case 'PASSWORD_VALIDATION_ERROR':
    case 'NEGATIVE_QUANTITY_ERROR':
    case 'INSUFFICIENT_STOCK_ERROR':
    case 'ORDER_LIMIT_ERROR':
      throw AppFailure.unexpected(message: message, code: code);
    case 'COUPON_CODE_INVALID_ERROR':
    case 'COUPON_CODE_EXPIRED_ERROR':
    case 'COUPON_CODE_LIMIT_ERROR':
      throw AppFailure.unexpected(message: message, code: code);
    case 'INELIGIBLE_SHIPPING_METHOD_ERROR':
    case 'INELIGIBLE_PAYMENT_METHOD_ERROR':
      throw AppFailure.unexpected(message: message, code: code);
    case 'PAYMENT_FAILED_ERROR':
    case 'PAYMENT_DECLINED_ERROR':
      throw AppFailure.unexpected(message: message, code: code);
  }
  throw AppFailure.unexpected(message: message, code: code);
}

/// Decodes a mutation's union payload: the success branch with [decode], or
/// the error branch's typed failure.
T commerceUnion<T>(
  Map<String, Object?> payload, {
  required String operation,
  required T Function(Map<String, Object?> success) decode,
}) {
  if (isVendureErrorPayload(payload)) {
    commerceUnionError(payload, operation: operation);
  }
  return decode(payload);
}
