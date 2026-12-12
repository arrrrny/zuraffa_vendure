import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../province/province.dart';

part 'province_list.zorphy.dart';

/// Vendure `ProvinceList` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $ProvinceList {
  List<Province> get items;
  int get totalItems;
}
