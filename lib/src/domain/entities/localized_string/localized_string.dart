import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../enums/language_code.dart';

part 'localized_string.zorphy.dart';

/// Vendure `LocalizedString` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $LocalizedString {
  LanguageCode get languageCode;
  String get value;
}
