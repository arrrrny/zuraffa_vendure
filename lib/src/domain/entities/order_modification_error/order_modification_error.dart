import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/error_code.dart';

part 'order_modification_error.zorphy.dart';

/// Vendure `OrderModificationError` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $OrderModificationError {
  ErrorCode get errorCode;
  String get message;
}
