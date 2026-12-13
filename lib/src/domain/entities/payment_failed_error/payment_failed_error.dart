import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/error_code.dart';

part 'payment_failed_error.zorphy.dart';

/// Vendure `PaymentFailedError` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $PaymentFailedError {
  ErrorCode get errorCode;
  String get message;
  String get paymentErrorMessage;
}
