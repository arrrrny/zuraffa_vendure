import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/error_code.dart';

part 'coupon_code_invalid_error.zorphy.dart';

/// Vendure `CouponCodeInvalidError` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $CouponCodeInvalidError {
  String get couponCode;
  ErrorCode get errorCode;
  String get message;
}
