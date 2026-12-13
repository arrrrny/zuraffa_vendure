import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../facet/facet.dart';

part 'facet_list.zorphy.dart';

/// Vendure `FacetList` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $FacetList {
  List<Facet> get items;
  int get totalItems;
}
