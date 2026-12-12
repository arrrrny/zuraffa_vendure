import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../coordinate/coordinate.dart';

part 'search_result_asset.zorphy.dart';

/// Vendure `SearchResultAsset` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyEntity(principalKey: #id)
abstract class $SearchResultAsset {
  Coordinate? get focalPoint;
  String get id;
  String get preview;
}
