import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'number_range.zorphy.dart';

/// Vendure `NumberRange` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $NumberRange {
  double get end;
  double get start;
}
