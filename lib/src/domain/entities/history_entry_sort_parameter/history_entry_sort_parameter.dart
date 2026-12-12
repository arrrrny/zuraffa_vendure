import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/sort_order.dart';

part 'history_entry_sort_parameter.zorphy.dart';

/// Vendure `HistoryEntrySortParameter` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $HistoryEntrySortParameter {
  SortOrder? get createdAt;
  SortOrder? get id;
  SortOrder? get updatedAt;
}
