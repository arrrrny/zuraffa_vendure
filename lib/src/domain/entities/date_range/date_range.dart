import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'date_range.zorphy.dart';

/// Vendure `DateRange` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $DateRange {
  DateTime get end;
  DateTime get start;
}
