import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'refund_line.zorphy.dart';

/// Vendure `RefundLine` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $RefundLine {
  String get orderLineId;
  int get quantity;
  String get refundId;
}
