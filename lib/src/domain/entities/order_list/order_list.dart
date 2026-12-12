import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../order/order.dart';

part 'order_list.zorphy.dart';

/// Vendure `OrderList` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $OrderList {
  List<Order> get items;
  int get totalItems;
}
