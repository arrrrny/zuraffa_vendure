import 'package:zorphy_annotation/zorphy_annotation.dart';

import './error_code.dart';
part 'already_logged_in_error.zorphy.dart';

@ZorphyValue()
abstract class $AlreadyLoggedInError {
  ErrorCode get errorCode;
  String get message;
}
