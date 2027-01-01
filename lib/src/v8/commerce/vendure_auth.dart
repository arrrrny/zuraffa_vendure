import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/current_user.dart';
import '../../domain/entities/types/customer.dart';
import '../../domain/entities/types/order.dart';
import 'vendure_auth_session.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';
import 'vendure_customer.dart';
import 'vendure_order.dart';
import 'vendure_order_mapping.dart';
import 'vendure_store_repository.dart';

/// Decodes a `CurrentUser` union branch, raising the error branch's typed
/// failure when the server answered one.
CurrentUser decodeCurrentUserUnion(
  VendureCommercePayload payload,
  String rootField,
  String operation,
) => commerceUnion(
  commerceField(payload, rootField),
  operation: operation,
  decode: (success) =>
      commerceEntity(CurrentUser.fromWire(success), path: '/$rootField'),
);

/// Whether a mutation's union answered one of the `Success`-style branches.
bool decodeUnionSuccess(
  VendureCommercePayload payload,
  String rootField,
  String operation,
) => commerceUnion(
  commerceField(payload, rootField),
  operation: operation,
  decode: (success) => true,
);

/// The auth domain: native/external authentication, registration, password
/// reset, email change and the guest-to-customer upgrade.
///
/// Every operation is a [VendureCommerceUseCase] over the one
/// [VendureCommerceGateway]; a successful authentication caches the
/// [CurrentUser] in the [ZfaStore] and rotates the [VendureAuthSession].
final class VendureAuth {
  /// Wires the auth use cases over [gateway].
  VendureAuth({
    required VendureCommerceGateway gateway,
    required this.currentUsers,
    required this.customerStore,
    required this.orderStore,
    required this.session,
  }) : authenticate = VendureCommerceUseCase<CurrentUser>(
         gateway: gateway,
         operation: VendureCommerceOperation.authenticate,
         decode: (payload) =>
             decodeCurrentUserUnion(payload, 'authenticate', 'authenticate'),
       ),
       login = VendureCommerceUseCase<CurrentUser>(
         gateway: gateway,
         operation: VendureCommerceOperation.login,
         decode: (payload) => decodeCurrentUserUnion(payload, 'login', 'login'),
       ),
       logout = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.logout,
         decode: (payload) {
           final success = commerceField(payload, 'logout')['success'];
           if (success is! bool) {
             throw AppFailure.unexpected(
               message: 'Expected a boolean logout.success',
               code: 'vendure.boundary',
             );
           }
           return success;
         },
       ),
       registerCustomerAccount = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.registerCustomerAccount,
         decode: (payload) => decodeUnionSuccess(
           payload,
           'registerCustomerAccount',
           'registerCustomerAccount',
         ),
       ),
       requestPasswordReset = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.requestPasswordReset,
         decode: (payload) => decodeUnionSuccess(
           payload,
           'requestPasswordReset',
           'requestPasswordReset',
         ),
       ),
       resetPassword = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.resetPassword,
         decode: (payload) => commerceUnion(
           commerceField(payload, 'resetPassword'),
           operation: 'resetPassword',
           decode: (success) =>
               success['__typename'] == 'PasswordReset' ||
               success['__typename'] == 'Success',
         ),
       ),
       updateCustomerPassword = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.updateCustomerPassword,
         decode: (payload) => decodeUnionSuccess(
           payload,
           'updateCustomerPassword',
           'updateCustomerPassword',
         ),
       ),
       requestUpdateCustomerEmailAddress = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.requestUpdateCustomerEmailAddress,
         decode: (payload) => decodeUnionSuccess(
           payload,
           'requestUpdateCustomerEmailAddress',
           'requestUpdateCustomerEmailAddress',
         ),
       ),
       updateCustomerEmailAddress = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.updateCustomerEmailAddress,
         decode: (payload) => decodeUnionSuccess(
           payload,
           'updateCustomerEmailAddress',
           'updateCustomerEmailAddress',
         ),
       ),
       verifyCustomerAccount = VendureCommerceUseCase<CurrentUser>(
         gateway: gateway,
         operation: VendureCommerceOperation.verifyCustomerAccount,
         decode: (payload) => decodeCurrentUserUnion(
           payload,
           'verifyCustomerAccount',
           'verifyCustomerAccount',
         ),
       ),
       refreshCustomerVerification = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.refreshCustomerVerification,
         decode: (payload) => decodeUnionSuccess(
           payload,
           'refreshCustomerVerification',
           'refreshCustomerVerification',
         ),
       ),
       upgradeGuest = VendureCommerceUseCase<Order>(
         gateway: gateway,
         operation: VendureCommerceOperation.setCustomerForOrder,
         decode: (payload) => commerceUnion(
           commerceField(payload, 'setCustomerForOrder'),
           operation: 'setCustomerForOrder',
           decode: (success) =>
               cartOrderFromWire(success, path: '/setCustomerForOrder'),
         ),
       );

  /// The rotating credential this domain owns.
  final VendureAuthSession session;

  /// The ZfaStore-backed current-user cache.
  final VendureStoreRepository<CurrentUser> currentUsers;

  /// The store-backed active-customer cache, evicted on logout.
  final VendureStoreRepository<Customer> customerStore;

  /// The store-backed active-order cache, evicted on logout.
  final VendureStoreRepository<Order> orderStore;

  /// Native/external authentication (`authenticate`).
  final VendureCommerceUseCase<CurrentUser> authenticate;

  /// Session login (`login`).
  final VendureCommerceUseCase<CurrentUser> login;

  /// Session logout (`logout`).
  final VendureCommerceUseCase<bool> logout;

  /// Account registration.
  final VendureCommerceUseCase<bool> registerCustomerAccount;

  /// Sends a password-reset link.
  final VendureCommerceUseCase<bool> requestPasswordReset;

  /// Consumes a password-reset token.
  final VendureCommerceUseCase<bool> resetPassword;

  /// Changes the signed-in customer's password.
  final VendureCommerceUseCase<bool> updateCustomerPassword;

  /// Requests an email-address change.
  final VendureCommerceUseCase<bool> requestUpdateCustomerEmailAddress;

  /// Consumes an email-address change token.
  final VendureCommerceUseCase<bool> updateCustomerEmailAddress;

  /// Verifies an account from its verification token.
  final VendureCommerceUseCase<CurrentUser> verifyCustomerAccount;

  /// Re-sends the verification mail.
  final VendureCommerceUseCase<bool> refreshCustomerVerification;

  /// Assigns the signed-in customer to the active order (the guest upgrade).
  final VendureCommerceUseCase<Order> upgradeGuest;

  /// Authenticates with native credentials, caches the user and rotates the
  /// session token supplied by [renewToken].
  Future<Result<CurrentUser, AppFailure>> authenticateNative(
    String username,
    String password,
    ZfaContext context, {
    Future<String?> Function()? renewToken,
  }) async {
    final result = await authenticate(
      vendureIntent(
        VendureCommerceOperation.authenticate,
        variables: <String, Object?>{
          'username': username,
          'password': password,
        },
      ),
      context,
    );
    return _adopt(result, context: context, renewToken: renewToken);
  }

  /// Logs in, caches the user and rotates the session token.
  Future<Result<CurrentUser, AppFailure>> loginNative(
    String username,
    String password,
    ZfaContext context, {
    Future<String?> Function()? renewToken,
  }) async {
    final result = await login(
      vendureIntent(
        VendureCommerceOperation.login,
        variables: <String, Object?>{
          'username': username,
          'password': password,
        },
      ),
      context,
    );
    return _adopt(result, context: context, renewToken: renewToken);
  }

  /// Registers an account and, when [password] is given, the credentials it is
  /// created with.
  Future<Result<bool, AppFailure>> register(
    String emailAddress,
    ZfaContext context, {
    String? firstName,
    String? lastName,
    String? password,
  }) => registerCustomerAccount(
    vendureIntent(
      VendureCommerceOperation.registerCustomerAccount,
      variables: <String, Object?>{
        'input': <String, Object?>{
          'emailAddress': emailAddress,
          'firstName': ?firstName,
          'lastName': ?lastName,
          'password': ?password,
        },
      },
    ),
    context,
  );

  /// Logs out, clears the session and evicts the identity caches: the current
  /// user, the active customer and the active order singleton slots, so the
  /// next read of any of them is a fresh request (or an honest `empty`).
  Future<Result<bool, AppFailure>> logoutAndClear(ZfaContext context) async {
    final result = await logout(
      vendureIntent(VendureCommerceOperation.logout),
      context,
    );
    if (result case Ok<bool, AppFailure>(:final value)) {
      session.clear();
      if (value) {
        for (final evicted in <Result<bool, AppFailure>>[
          currentUsers.evict(VendureCustomer.currentUserKey, context),
          customerStore.evict(VendureCustomer.activeCustomerKey, context),
          orderStore.evict(VendureOrder.activeOrderKey, context),
        ]) {
          if (evicted case Err<bool, AppFailure>(:final failure)) {
            return Err<bool, AppFailure>(failure);
          }
        }
      }
    }
    return result;
  }

  Future<Result<CurrentUser, AppFailure>> _adopt(
    Result<CurrentUser, AppFailure> result, {
    required ZfaContext context,
    Future<String?> Function()? renewToken,
  }) async {
    if (result case Ok<CurrentUser, AppFailure>(:final value)) {
      currentUsers.put(value, context);
      final renewed = await renewToken?.call();
      if (renewed != null) session.rotate(renewed);
    }
    return result;
  }
}
