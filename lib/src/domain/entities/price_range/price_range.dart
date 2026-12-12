import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'price_range.zorphy.dart';

/// Vendure `PriceRange` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $PriceRange {
  double get max;
  double get min;
}
