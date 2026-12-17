import 'package:zorphy_annotation/zorphy_annotation.dart';

import './boolean_custom_field_config.dart';
import './date_time_custom_field_config.dart';
import './float_custom_field_config.dart';
import './int_custom_field_config.dart';
import './locale_string_custom_field_config.dart';
import './locale_text_custom_field_config.dart';
import './relation_custom_field_config.dart';
import './string_custom_field_config.dart';
import './text_custom_field_config.dart';
part 'custom_field_config.zorphy.dart';

@ZorphyUnion()
abstract class $CustomFieldConfig {}

@ZorphyValue()
abstract class $CustomFieldConfig$BooleanCustomFieldConfig
    implements $CustomFieldConfig {
  $BooleanCustomFieldConfig get booleanCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$DateTimeCustomFieldConfig
    implements $CustomFieldConfig {
  $DateTimeCustomFieldConfig get dateTimeCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$FloatCustomFieldConfig
    implements $CustomFieldConfig {
  $FloatCustomFieldConfig get floatCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$IntCustomFieldConfig
    implements $CustomFieldConfig {
  $IntCustomFieldConfig get intCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$LocaleStringCustomFieldConfig
    implements $CustomFieldConfig {
  $LocaleStringCustomFieldConfig get localeStringCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$LocaleTextCustomFieldConfig
    implements $CustomFieldConfig {
  $LocaleTextCustomFieldConfig get localeTextCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$RelationCustomFieldConfig
    implements $CustomFieldConfig {
  $RelationCustomFieldConfig get relationCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$StringCustomFieldConfig
    implements $CustomFieldConfig {
  $StringCustomFieldConfig get stringCustomFieldConfig;
}

@ZorphyValue()
abstract class $CustomFieldConfig$TextCustomFieldConfig
    implements $CustomFieldConfig {
  $TextCustomFieldConfig get textCustomFieldConfig;
}

ZorphyBoundaryResult<CustomFieldConfig> decodeCustomFieldConfigFromGraphqlWire(
  Map<String, Object?> wire,
) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'BooleanCustomFieldConfig':
      return BooleanCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
            booleanCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'DateTimeCustomFieldConfig':
      return DateTimeCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
            dateTimeCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'FloatCustomFieldConfig':
      return FloatCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
            floatCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'IntCustomFieldConfig':
      return IntCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigIntCustomFieldConfig.fromTrusted(
            intCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'LocaleStringCustomFieldConfig':
      return LocaleStringCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
            localeStringCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'LocaleTextCustomFieldConfig':
      return LocaleTextCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
            localeTextCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'RelationCustomFieldConfig':
      return RelationCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
            relationCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'StringCustomFieldConfig':
      return StringCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigStringCustomFieldConfig.fromTrusted(
            stringCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    case 'TextCustomFieldConfig':
      return TextCustomFieldConfig.fromWire(wire).fold(
        (value) => BoundaryOk<CustomFieldConfig>(
          CustomFieldConfigTextCustomFieldConfig.fromTrusted(
            textCustomFieldConfig: value,
          ),
        ),
        (error) => BoundaryErr<CustomFieldConfig>(
          targetType: 'CustomFieldConfig',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<CustomFieldConfig>(
        targetType: 'CustomFieldConfig',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of CustomFieldConfig',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
