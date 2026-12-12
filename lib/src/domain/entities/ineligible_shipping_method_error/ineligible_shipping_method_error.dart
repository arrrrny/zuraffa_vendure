import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/error_code.dart';

part 'ineligible_shipping_method_error.zorphy.dart';

/// Vendure `IneligibleShippingMethodError` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $IneligibleShippingMethodError {
  ErrorCode get errorCode;
  String get message;
}
