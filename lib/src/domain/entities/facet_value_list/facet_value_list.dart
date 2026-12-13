import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../facet_value/facet_value.dart';

part 'facet_value_list.zorphy.dart';

/// Vendure `FacetValueList` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $FacetValueList {
  List<FacetValue> get items;
  int get totalItems;
}
