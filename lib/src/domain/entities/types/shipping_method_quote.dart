import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
part 'shipping_method_quote.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class $ShippingMethodQuote {
  String get code;
  Object? get customFields;
  String get description;
  String get id;
  Object? get metadata;
  String get name;
  ZfaMoney get price;
  ZfaMoney get priceWithTax;
}
