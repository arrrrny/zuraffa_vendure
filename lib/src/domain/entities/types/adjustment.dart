import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import './adjustment_type.dart';
part 'adjustment.zorphy.dart';

@ZorphyValue()
abstract class $Adjustment {
  String get adjustmentSource;
  ZfaMoney get amount;
  Object? get data;
  String get description;
  AdjustmentType get type;
}
