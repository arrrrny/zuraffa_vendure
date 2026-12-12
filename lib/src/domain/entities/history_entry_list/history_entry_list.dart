import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../history_entry/history_entry.dart';

part 'history_entry_list.zorphy.dart';

/// Vendure `HistoryEntryList` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $HistoryEntryList {
  List<HistoryEntry> get items;
  int get totalItems;
}
