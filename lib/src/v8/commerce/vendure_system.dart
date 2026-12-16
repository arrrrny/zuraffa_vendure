import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/channel/channel.dart';
import '../../domain/entities/country/country.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';
import 'vendure_store_repository.dart';

/// The currency policy of the active channel.
typedef VendureCurrencyPolicy = ({
  String defaultCurrencyCode,
  List<String> availableCurrencyCodes,
});

/// One configured tax region, projected from the admin tax-rate list.
typedef VendureTaxRegion = ({
  String id,
  String name,
  bool enabled,
  double value,
  String? zoneName,
});

/// The system domain: the active channel, the countries/currencies it serves
/// and the tax regions configured for it.
final class VendureSystem {
  /// Wires the system use cases over [gateway].
  VendureSystem({
    required VendureCommerceGateway gateway,
    required this.channelStore,
  }) : getActiveChannel = VendureCachedUseCase<Channel>(
         gateway: gateway,
         operation: VendureCommerceOperation.activeChannel,
         repository: channelStore,
         keyOf: (_) => activeChannelKey,
         singleton: true,
         decode: (payload) => commerceEntity(
           Channel.fromWire(commerceField(payload, 'activeChannel')),
           path: '/activeChannel',
         ),
       ),
       getAvailableCountries = VendureCommerceUseCase<List<Country>>(
         gateway: gateway,
         operation: VendureCommerceOperation.availableCountries,
         decode: (payload) {
           final countries = commerceFieldList(payload, 'availableCountries');
           return <Country>[
             for (var index = 0; index < countries.length; index++)
               commerceEntity(
                 Country.fromWire(
                   commerceObject(
                     countries[index],
                     path: '/availableCountries[$index]',
                   ),
                 ),
                 path: '/availableCountries[$index]',
               ),
           ];
         },
       ),
       getCurrencies = VendureCommerceUseCase<VendureCurrencyPolicy>(
         gateway: gateway,
         operation: VendureCommerceOperation.currencies,
         decode: (payload) {
           final channel = commerceField(payload, 'activeChannel');
           final codes = commerceList(
             channel['availableCurrencyCodes'],
             path: '/activeChannel/availableCurrencyCodes',
           );
           return (
             defaultCurrencyCode: '${channel['defaultCurrencyCode'] ?? ''}',
             availableCurrencyCodes: List<String>.unmodifiable(
               codes.map((code) => '$code'),
             ),
           );
         },
       ),
       getTaxRegions = VendureCommerceUseCase<List<VendureTaxRegion>>(
         gateway: gateway,
         operation: VendureCommerceOperation.taxRates,
         decode: (payload) {
           final connection = commerceField(payload, 'taxRates');
           final items = commerceList(
             connection['items'],
             path: '/taxRates/items',
           );
           return <VendureTaxRegion>[
             for (var index = 0; index < items.length; index++)
               _taxRegion(
                 commerceObject(items[index], path: '/taxRates/items[$index]'),
                 index,
               ),
           ];
         },
       );

  /// The stable store key the active channel is cached under.
  static const String activeChannelKey = 'active-channel';

  /// The store-backed channel cache.
  final VendureStoreRepository<Channel> channelStore;

  /// The active channel, read through the store.
  final VendureCachedUseCase<Channel> getActiveChannel;

  /// The countries the shop ships to.
  final VendureCommerceUseCase<List<Country>> getAvailableCountries;

  /// The channel's currency policy.
  final VendureCommerceUseCase<VendureCurrencyPolicy> getCurrencies;

  /// The configured tax regions.
  final VendureCommerceUseCase<List<VendureTaxRegion>> getTaxRegions;

  /// Fetches the active channel (cache-first).
  Future<Result<Channel, AppFailure>> activeChannel({
    bool refresh = false,
    ZfaContext? context,
  }) => getActiveChannel(
    VendureCommerceIntent(
      VendureCommerceOperation.activeChannel,
      refresh: refresh,
    ),
    context ?? ZfaContext.root(),
  );
}

VendureTaxRegion _taxRegion(Map<String, Object?> item, int index) {
  final zone = item['zone'];
  final value = item['value'];
  return (
    id: '${item['id'] ?? ''}',
    name: '${item['name'] ?? ''}',
    enabled: item['enabled'] == true,
    value: value is num ? value.toDouble() : 0,
    zoneName: zone is Map ? zone['name']?.toString() : null,
  );
}
