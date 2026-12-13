import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/error_code.dart';

part 'verification_token_expired_error.zorphy.dart';

/// Vendure `VerificationTokenExpiredError` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $VerificationTokenExpiredError {
  ErrorCode get errorCode;
  String get message;
}
