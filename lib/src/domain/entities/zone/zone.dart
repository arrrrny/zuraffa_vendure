import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'zone.zorphy.dart';

/// Vendure `Zone` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyEntity(principalKey: #id)
abstract class $Zone {
  DateTime get createdAt;
  Map<String, dynamic>? get customFields;
  String get id;
  String get name;
  DateTime get updatedAt;
}
