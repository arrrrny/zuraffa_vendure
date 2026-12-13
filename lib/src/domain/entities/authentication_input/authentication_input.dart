import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../native_auth_input/native_auth_input.dart';

part 'authentication_input.zorphy.dart';

/// Vendure `AuthenticationInput` entity — zorphy-generated from the schema
/// manifest (spec 001, entity-manifest.json).
@ZorphyValue()
abstract class $AuthenticationInput {
  NativeAuthInput? get native;
}
