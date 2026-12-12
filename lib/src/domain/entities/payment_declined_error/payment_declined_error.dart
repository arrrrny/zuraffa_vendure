import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/error_code.dart';

part 'payment_declined_error.zorphy.dart';

/// Vendure `PaymentDeclinedError` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $PaymentDeclinedError {
  ErrorCode get errorCode;
  String get message;
  String get paymentErrorMessage;
}
