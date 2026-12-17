import 'package:zorphy_annotation/zorphy_annotation.dart';

import './province.dart';
part 'province_list.zorphy.dart';

@ZorphyValue()
abstract class $ProvinceList {
  List<$Province> get items;
  int get totalItems;
}
