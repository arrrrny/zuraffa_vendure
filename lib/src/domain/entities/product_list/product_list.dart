import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../product/product.dart';

part 'product_list.zorphy.dart';

/// Vendure `ProductList` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $ProductList {
  List<Product> get items;
  int get totalItems;
}
