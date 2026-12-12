import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/sort_order.dart';

part 'search_result_sort_parameter.zorphy.dart';

/// Vendure `SearchResultSortParameter` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $SearchResultSortParameter {
  SortOrder? get name;
  SortOrder? get price;
}
