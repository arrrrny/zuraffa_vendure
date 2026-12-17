import 'package:zorphy_annotation/zorphy_annotation.dart';

import './customer.dart';
part 'customer_list.zorphy.dart';

@ZorphyValue()
abstract class $CustomerList {
  List<$Customer> get items;
  int get totalItems;
}
