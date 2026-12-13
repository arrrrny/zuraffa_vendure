// dart format width=80
part of 'create_customer_input.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CreateCustomerInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CreateCustomerInput.fromTrusted({
    Map<String, dynamic>? customFields,
    required this.emailAddress,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.title,
  }) : customFields = customFields == null
           ? null
           : Map<String, dynamic>.unmodifiable(customFields);

  final Map<String, dynamic>? customFields;

  final String emailAddress;

  final String firstName;

  final String lastName;

  final String? phoneNumber;

  final String? title;

  static const CreateCustomerInputLenses lenses = CreateCustomerInputLenses();

  static const String customFieldsPointer = '/customFields';

  static const String emailAddressPointer = '/emailAddress';

  static const String firstNamePointer = '/firstName';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  CreateCustomerInputCopyWith get copyWith =>
      _CreateCustomerInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerInput &&
        ZorphyCollections.equals(this.customFields, other.customFields) &&
        this.emailAddress == other.emailAddress &&
        this.firstName == other.firstName &&
        this.lastName == other.lastName &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(customFields),
    emailAddress,
    firstName,
    lastName,
    phoneNumber,
    title,
  ]);

  @override
  String toString() =>
      'CreateCustomerInput(customFields: ${customFields}, emailAddress: ${emailAddress}, firstName: ${firstName}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, title: ${title})';

  static ZorphyBoundaryResult<CreateCustomerInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CreateCustomerInput>(
        targetType: 'CreateCustomerInput',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'customFields',
          'emailAddress',
          'firstName',
          'lastName',
          'phoneNumber',
          'title',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_customFields = rawMap['customFields'];
    Map<String, dynamic>? _customFields;
    if (raw_customFields != null) {
      final map_customFields = _boundaryObject(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
      if (map_customFields != null) {
        final decoded_customFields = <String, dynamic>{};
        for (final entry in map_customFields.entries) {
          final path_customFields =
              customFieldsPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_customFields[entry.key] == null) {
            decoded_customFields[entry.key] = null;
          } else {
            final element_customFields = _boundaryAs<dynamic>(
              map_customFields[entry.key],
              path_customFields,
              violations,
            );
            if (element_customFields != null) {
              decoded_customFields[entry.key] = element_customFields;
            }
          }
        }
        _customFields = decoded_customFields;
      }
    }
    final Object? raw_emailAddress = rawMap['emailAddress'];
    final String? _emailAddress = _boundaryAs<String>(
      raw_emailAddress,
      emailAddressPointer,
      violations,
    );
    final Object? raw_firstName = rawMap['firstName'];
    final String? _firstName = _boundaryAs<String>(
      raw_firstName,
      firstNamePointer,
      violations,
    );
    final Object? raw_lastName = rawMap['lastName'];
    final String? _lastName = _boundaryAs<String>(
      raw_lastName,
      lastNamePointer,
      violations,
    );
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    String? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryAs<String>(
        raw_phoneNumber,
        phoneNumberPointer,
        violations,
      );
    }
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateCustomerInput>(
        targetType: 'CreateCustomerInput',
        violations: violations,
      );
    }
    return BoundaryOk<CreateCustomerInput>(
      CreateCustomerInput.fromTrusted(
        customFields: _customFields,
        emailAddress: _emailAddress!,
        firstName: _firstName!,
        lastName: _lastName!,
        phoneNumber: _phoneNumber,
        title: _title,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerInput',
      );
    }
    final map = <String, Object?>{};
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['emailAddress'] = this.emailAddress;
    map['firstName'] = this.firstName;
    map['lastName'] = this.lastName;
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    return map;
  }

  static ZorphyBoundaryResult<CreateCustomerInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return CreateCustomerInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateCustomerInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      customFieldsPointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) =>
            root.copyWith(customFields: value as Map<String, dynamic>?),
      ),
      emailAddressPointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) => root.copyWith(emailAddress: value as String),
      ),
      firstNamePointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as String),
      ),
      lastNamePointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as String),
      ),
      phoneNumberPointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      titlePointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerInputCopyWith {
  CreateCustomerInput call({
    Map<String, dynamic>? customFields,
    String? emailAddress,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? title,
  });
}

final class _CreateCustomerInputCopyWith
    implements CreateCustomerInputCopyWith {
  const _CreateCustomerInputCopyWith(this._value);

  final CreateCustomerInput _value;

  @override
  CreateCustomerInput call({
    Object? customFields = _sentinel,
    Object? emailAddress,
    Object? firstName,
    Object? lastName,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  }) {
    _value;
    return CreateCustomerInput.fromTrusted(
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields as Map<String, dynamic>?,
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
      firstName: firstName == null ? _value.firstName : firstName as String,
      lastName: lastName == null ? _value.lastName : lastName as String,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
    );
  }
}

class CreateCustomerInputMockData {
  CreateCustomerInputMockData._();

  static CreateCustomerInput single({int seed = 0, int depth = 0}) {
    return CreateCustomerInput.fromTrusted(
      customFields: {},
      emailAddress: 'emailaddress-${seed}',
      firstName: 'firstname-${seed}',
      lastName: 'lastname-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      title: 'title-${seed}',
    );
  }

  static CreateCustomerInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerInput> list({int count = 10}) {
    return List<CreateCustomerInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [CreateCustomerInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerInputLenses {
  const CreateCustomerInputLenses();

  ZorphyLens<CreateCustomerInput, Map<String, dynamic>?> get customFields =>
      const ZorphyLens<CreateCustomerInput, Map<String, dynamic>?>(
        path: CreateCustomerInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Map<String, dynamic>? _getCustomFields(CreateCustomerInput root) =>
      root.customFields;

  static CreateCustomerInput _setCustomFields(
    CreateCustomerInput root,
    Map<String, dynamic>? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<CreateCustomerInput, String> get emailAddress =>
      const ZorphyLens<CreateCustomerInput, String>(
        path: CreateCustomerInput.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(CreateCustomerInput root) => root.emailAddress;

  static CreateCustomerInput _setEmailAddress(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(emailAddress: value);

  ZorphyLens<CreateCustomerInput, String> get firstName =>
      const ZorphyLens<CreateCustomerInput, String>(
        path: CreateCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String _getFirstName(CreateCustomerInput root) => root.firstName;

  static CreateCustomerInput _setFirstName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<CreateCustomerInput, String> get lastName =>
      const ZorphyLens<CreateCustomerInput, String>(
        path: CreateCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String _getLastName(CreateCustomerInput root) => root.lastName;

  static CreateCustomerInput _setLastName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<CreateCustomerInput, String?> get phoneNumber =>
      const ZorphyLens<CreateCustomerInput, String?>(
        path: CreateCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(CreateCustomerInput root) => root.phoneNumber;

  static CreateCustomerInput _setPhoneNumber(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<CreateCustomerInput, String?> get title =>
      const ZorphyLens<CreateCustomerInput, String?>(
        path: CreateCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(CreateCustomerInput root) => root.title;

  static CreateCustomerInput _setTitle(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// Typed field descriptors over [CreateCustomerInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerInputFields.all`.
abstract final class CreateCustomerInputFields {
  static const ZorphyField<CreateCustomerInput, Map<String, dynamic>?>
  customFields = ZorphyField<CreateCustomerInput, Map<String, dynamic>?>(
    name: 'customFields',
    jsonKey: 'customFields',
    pointer: CreateCustomerInput.customFieldsPointer,
    get: _getCustomFields,
    set: _setCustomFields,
  );

  static const ZorphyField<CreateCustomerInput, String> emailAddress =
      ZorphyField<CreateCustomerInput, String>(
        name: 'emailAddress',
        jsonKey: 'emailAddress',
        pointer: CreateCustomerInput.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static const ZorphyField<CreateCustomerInput, String> firstName =
      ZorphyField<CreateCustomerInput, String>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: CreateCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<CreateCustomerInput, String> lastName =
      ZorphyField<CreateCustomerInput, String>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: CreateCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<CreateCustomerInput, String?> phoneNumber =
      ZorphyField<CreateCustomerInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: CreateCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<CreateCustomerInput, String?> title =
      ZorphyField<CreateCustomerInput, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: CreateCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static final List<ZorphyField<CreateCustomerInput, Object?>> all =
      List.unmodifiable([
        customFields.asObject,
        emailAddress.asObject,
        firstName.asObject,
        lastName.asObject,
        phoneNumber.asObject,
        title.asObject,
      ]);

  static Map<String, dynamic>? _getCustomFields(CreateCustomerInput root) =>
      root.customFields;

  static CreateCustomerInput _setCustomFields(
    CreateCustomerInput root,
    Map<String, dynamic>? value,
  ) => root.copyWith(customFields: value);

  static String _getEmailAddress(CreateCustomerInput root) => root.emailAddress;

  static CreateCustomerInput _setEmailAddress(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(emailAddress: value);

  static String _getFirstName(CreateCustomerInput root) => root.firstName;

  static CreateCustomerInput _setFirstName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(firstName: value);

  static String _getLastName(CreateCustomerInput root) => root.lastName;

  static CreateCustomerInput _setLastName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(lastName: value);

  static String? _getPhoneNumber(CreateCustomerInput root) => root.phoneNumber;

  static CreateCustomerInput _setPhoneNumber(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getTitle(CreateCustomerInput root) => root.title;

  static CreateCustomerInput _setTitle(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}
