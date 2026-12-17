import 'package:zorphy_annotation/zorphy_annotation.dart';

import './error_code.dart';
part 'payment_failed_error.zorphy.dart';

@ZorphyValue()
abstract class $PaymentFailedError {
  ErrorCode get errorCode;
  String get message;
  String get paymentErrorMessage;
}
