import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/deletion_result.dart';

part 'deletion_response.zorphy.dart';

/// Vendure `DeletionResponse` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $DeletionResponse {
  String? get message;
  DeletionResult get result;
}
