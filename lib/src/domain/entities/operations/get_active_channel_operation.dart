import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import '../types/currency_code.dart';
import '../types/language_code.dart';
part 'get_active_channel_operation.zorphy.dart';

@ZorphyValue()
abstract class $GetActiveChannelData {
  $GetActiveChannelDataActiveChannel get activeChannel;
}

@ZorphyValue()
abstract class $GetActiveChannelDataActiveChannel {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  String get code;
  String get token;
  CurrencyCode get currencyCode;
  $GetActiveChannelDataActiveChannelDefaultTaxZone? get defaultTaxZone;
  $GetActiveChannelDataActiveChannelDefaultShippingZone?
  get defaultShippingZone;
  LanguageCode get defaultLanguageCode;
  List<LanguageCode>? get availableLanguageCodes;
  CurrencyCode get defaultCurrencyCode;
  List<CurrencyCode> get availableCurrencyCodes;
  bool? get trackInventory;
  int? get outOfStockThreshold;
  bool get pricesIncludeTax;
  $GetActiveChannelDataActiveChannelSeller? get seller;
}

@ZorphyValue()
abstract class $GetActiveChannelDataActiveChannelDefaultTaxZone {
  String get id;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveChannelDataActiveChannelDefaultShippingZone {
  String get id;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveChannelDataActiveChannelSeller {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  String get name;
}

const String getActiveChannelDocument =
    'query GetActiveChannel {\n  activeChannel {\n    ...Channel\n  }\n}\n\nfragment Channel on Channel {\n  __typename\n  id\n  createdAt\n  updatedAt\n  code\n  token\n  currencyCode\n  defaultTaxZone {\n    id\n    name\n    createdAt\n    updatedAt\n  }\n  defaultShippingZone {\n    id\n    name\n    createdAt\n    updatedAt\n  }\n  defaultLanguageCode\n  availableLanguageCodes\n  defaultCurrencyCode\n  availableCurrencyCodes\n  trackInventory\n  outOfStockThreshold\n  pricesIncludeTax\n  seller {\n    id\n    createdAt\n    updatedAt\n    name\n  }\n}\n';
const String getActiveChannelApqHash =
    '28b3ab7bf9d922ea2b8fd70179f5e02fbe99d3be9879060285164016a740139e';
const GraphqlOperation<Map<String, Object?>, GetActiveChannelData>
getActiveChannelOperation =
    GraphqlOperation<Map<String, Object?>, GetActiveChannelData>(
      document: getActiveChannelDocument,
      operationName: 'GetActiveChannel',
      decodeData: GetActiveChannelData.fromWire,
    );
