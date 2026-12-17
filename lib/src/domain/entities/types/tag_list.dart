import 'package:zorphy_annotation/zorphy_annotation.dart';

import './tag.dart';
part 'tag_list.zorphy.dart';

@ZorphyValue()
abstract class $TagList {
  List<$Tag> get items;
  int get totalItems;
}
