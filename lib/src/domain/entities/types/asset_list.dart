import 'package:zorphy_annotation/zorphy_annotation.dart';

import './asset.dart';
part 'asset_list.zorphy.dart';

@ZorphyValue()
abstract class $AssetList {
  List<$Asset> get items;
  int get totalItems;
}
