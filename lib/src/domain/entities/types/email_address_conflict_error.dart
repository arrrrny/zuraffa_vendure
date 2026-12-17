import 'package:zorphy_annotation/zorphy_annotation.dart';

import './error_code.dart';
part 'email_address_conflict_error.zorphy.dart';

@ZorphyValue()
abstract class $EmailAddressConflictError {
  ErrorCode get errorCode;
  String get message;
}
