import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'tag.zorphy.dart';

/// Vendure `Tag` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyEntity(principalKey: #id)
abstract class $Tag {
  DateTime get createdAt;
  String get id;
  DateTime get updatedAt;
  String get value;
}
