import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'tax_line.zorphy.dart';

/// Vendure `TaxLine` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $TaxLine {
  String get description;
  double get taxRate;
}
