import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../collection/collection.dart';

part 'collection_result.zorphy.dart';

/// Vendure `CollectionResult` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $CollectionResult {
  Collection get collection;
  int get count;
}
