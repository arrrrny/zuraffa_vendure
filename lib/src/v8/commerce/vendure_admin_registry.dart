import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/operations/get_all_url_endpoints_operation.dart';
import '../../domain/entities/operations/get_channel_list_operation.dart';
import '../../domain/entities/operations/get_url_endpoint_operation.dart';
import '../../domain/entities/operations/update_url_endpoint_operation.dart';
import '../../domain/entities/types/update_url_endpoint_input.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';

/// The Admin API registry: channels and URL endpoints, read and written
/// through generated documents.
///
/// Vendure serves these operations only on the Admin API (`/admin-api`, with
/// an admin credential), so the gateway this registry runs over must be
/// pointed there: pass `adminPort` to `VendureCommerce.create` when the same
/// app also serves shop operations on the shop-api endpoint.
///
/// Every operation here owns its document (generated from the Admin API SDL
/// in `lib/src/domain/entities/operations/`), so a consumer calls a method and
/// receives the decoded entity; there is no place to pass a GraphQL string.
final class VendureAdminRegistry {
  /// Wires the registry use cases over [gateway].
  VendureAdminRegistry({required VendureCommerceGateway gateway})
    : listChannels = VendureCommerceUseCase<GetChannelListData>(
        gateway: gateway,
        operation: VendureCommerceOperation.channels,
        decode: (payload) => commerceEntity(
          GetChannelListData.fromWire(payload),
          path: '/channels',
        ),
      ),
      listUrlEndpoints = VendureCommerceUseCase<GetAllUrlEndpointsData>(
        gateway: gateway,
        operation: VendureCommerceOperation.urlEndpoints,
        decode: (payload) => commerceEntity(
          GetAllUrlEndpointsData.fromWire(payload),
          path: '/getAllUrlEndpoints',
        ),
      ),
      fetchUrlEndpoint = VendureCommerceUseCase<GetUrlEndpointData>(
        gateway: gateway,
        operation: VendureCommerceOperation.urlEndpoint,
        decode: (payload) => commerceEntity(
          GetUrlEndpointData.fromWire(payload),
          path: '/getUrlEndpoint',
        ),
      ),
      saveUrlEndpoint = VendureCommerceUseCase<UpdateUrlEndpointData>(
        gateway: gateway,
        operation: VendureCommerceOperation.updateUrlEndpoint,
        decode: (payload) => commerceEntity(
          UpdateUrlEndpointData.fromWire(payload),
          path: '/updateUrlEndpoint',
        ),
      );

  /// The channels the server serves.
  final VendureCommerceUseCase<GetChannelListData> listChannels;

  /// Every URL endpoint of the server.
  final VendureCommerceUseCase<GetAllUrlEndpointsData> listUrlEndpoints;

  /// One URL endpoint by id.
  final VendureCommerceUseCase<GetUrlEndpointData> fetchUrlEndpoint;

  /// Updates one URL endpoint by id.
  final VendureCommerceUseCase<UpdateUrlEndpointData> saveUrlEndpoint;

  /// Lists the server's channels.
  Future<Result<GetChannelListData, AppFailure>> channels({
    ZfaContext? context,
  }) => listChannels(
    vendureIntent(VendureCommerceOperation.channels),
    context ?? ZfaContext.root(),
  );

  /// Lists every URL endpoint.
  Future<Result<GetAllUrlEndpointsData, AppFailure>> urlEndpoints({
    ZfaContext? context,
  }) => listUrlEndpoints(
    vendureIntent(VendureCommerceOperation.urlEndpoints),
    context ?? ZfaContext.root(),
  );

  /// Fetches one URL endpoint by [id].
  Future<Result<GetUrlEndpointData, AppFailure>> urlEndpoint(
    String id, {
    ZfaContext? context,
  }) => fetchUrlEndpoint(
    vendureIntent(
      VendureCommerceOperation.urlEndpoint,
      variables: GetUrlEndpointVariables.fromTrusted(id: id).toWire(),
    ),
    context ?? ZfaContext.root(),
  );

  /// Updates the URL endpoint [id] with [input].
  ///
  /// [idempotencyKey] makes a retried save replay the first answer instead of
  /// writing twice.
  Future<Result<UpdateUrlEndpointData, AppFailure>> updateUrlEndpoint(
    String id,
    UpdateUrlEndpointInput input, {
    String? idempotencyKey,
    ZfaContext? context,
  }) => saveUrlEndpoint(
    vendureIntent(
      VendureCommerceOperation.updateUrlEndpoint,
      variables: UpdateUrlEndpointVariables.fromTrusted(
        id: id,
        input: input,
      ).toWire(),
      idempotencyKey: idempotencyKey,
    ),
    context ?? ZfaContext.root(),
  );
}
