// dart format width=80
part of 'update_address_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateAddressInput
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  UpdateAddressInput.fromTrusted({
    this.city,
    this.company,
    this.countryCode,
    Map<String, dynamic>? customFields,
    this.defaultBillingAddress,
    this.defaultShippingAddress,
    this.fullName,
    required this.id,
    this.phoneNumber,
    this.postalCode,
    this.province,
    this.streetLine1,
    this.streetLine2,
  }) : customFields = customFields == null
           ? null
           : Map<String, dynamic>.unmodifiable(customFields);

  final String? city;

  final String? company;

  final String? countryCode;

  final Map<String, dynamic>? customFields;

  final bool? defaultBillingAddress;

  final bool? defaultShippingAddress;

  final String? fullName;

  final String id;

  final String? phoneNumber;

  final String? postalCode;

  final String? province;

  final String? streetLine1;

  final String? streetLine2;

  static const UpdateAddressInputLenses lenses = UpdateAddressInputLenses();

  static const ZorphySingleKeyDescriptor<UpdateAddressInput> descriptor =
      _UpdateAddressInputDescriptor._();

  static const String cityPointer = '/city';

  static const String companyPointer = '/company';

  static const String countryCodePointer = '/countryCode';

  static const String customFieldsPointer = '/customFields';

  static const String defaultBillingAddressPointer = '/defaultBillingAddress';

  static const String defaultShippingAddressPointer = '/defaultShippingAddress';

  static const String fullNamePointer = '/fullName';

  static const String idPointer = '/id';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String postalCodePointer = '/postalCode';

  static const String provincePointer = '/province';

  static const String streetLine1Pointer = '/streetLine1';

  static const String streetLine2Pointer = '/streetLine2';

  UpdateAddressInputCopyWith get copyWith => _UpdateAddressInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateAddressInput &&
        this.city == other.city &&
        this.company == other.company &&
        this.countryCode == other.countryCode &&
        ZorphyCollections.equals(this.customFields, other.customFields) &&
        this.defaultBillingAddress == other.defaultBillingAddress &&
        this.defaultShippingAddress == other.defaultShippingAddress &&
        this.fullName == other.fullName &&
        this.id == other.id &&
        this.phoneNumber == other.phoneNumber &&
        this.postalCode == other.postalCode &&
        this.province == other.province &&
        this.streetLine1 == other.streetLine1 &&
        this.streetLine2 == other.streetLine2;
  }

  @override
  int get hashCode => Object.hashAll([
    city,
    company,
    countryCode,
    ZorphyCollections.hash(customFields),
    defaultBillingAddress,
    defaultShippingAddress,
    fullName,
    id,
    phoneNumber,
    postalCode,
    province,
    streetLine1,
    streetLine2,
  ]);

  @override
  String toString() =>
      'UpdateAddressInput(city: ${city}, company: ${company}, countryCode: ${countryCode}, customFields: ${customFields}, defaultBillingAddress: ${defaultBillingAddress}, defaultShippingAddress: ${defaultShippingAddress}, fullName: ${fullName}, id: ${id}, phoneNumber: ${phoneNumber}, postalCode: ${postalCode}, province: ${province}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2})';

  String get principalKey => id;

  static ZorphyBoundaryResult<UpdateAddressInput> fromWire(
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
      return BoundaryErr<UpdateAddressInput>(
        targetType: 'UpdateAddressInput',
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
          'city',
          'company',
          'countryCode',
          'customFields',
          'defaultBillingAddress',
          'defaultShippingAddress',
          'fullName',
          'id',
          'phoneNumber',
          'postalCode',
          'province',
          'streetLine1',
          'streetLine2',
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
    final Object? raw_city = rawMap['city'];
    String? _city;
    if (raw_city != null) {
      _city = _boundaryAs<String>(raw_city, cityPointer, violations);
    }
    final Object? raw_company = rawMap['company'];
    String? _company;
    if (raw_company != null) {
      _company = _boundaryAs<String>(raw_company, companyPointer, violations);
    }
    final Object? raw_countryCode = rawMap['countryCode'];
    String? _countryCode;
    if (raw_countryCode != null) {
      _countryCode = _boundaryAs<String>(
        raw_countryCode,
        countryCodePointer,
        violations,
      );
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
    final Object? raw_defaultBillingAddress = rawMap['defaultBillingAddress'];
    bool? _defaultBillingAddress;
    if (raw_defaultBillingAddress != null) {
      _defaultBillingAddress = _boundaryAs<bool>(
        raw_defaultBillingAddress,
        defaultBillingAddressPointer,
        violations,
      );
    }
    final Object? raw_defaultShippingAddress = rawMap['defaultShippingAddress'];
    bool? _defaultShippingAddress;
    if (raw_defaultShippingAddress != null) {
      _defaultShippingAddress = _boundaryAs<bool>(
        raw_defaultShippingAddress,
        defaultShippingAddressPointer,
        violations,
      );
    }
    final Object? raw_fullName = rawMap['fullName'];
    String? _fullName;
    if (raw_fullName != null) {
      _fullName = _boundaryAs<String>(
        raw_fullName,
        fullNamePointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    String? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryAs<String>(
        raw_phoneNumber,
        phoneNumberPointer,
        violations,
      );
    }
    final Object? raw_postalCode = rawMap['postalCode'];
    String? _postalCode;
    if (raw_postalCode != null) {
      _postalCode = _boundaryAs<String>(
        raw_postalCode,
        postalCodePointer,
        violations,
      );
    }
    final Object? raw_province = rawMap['province'];
    String? _province;
    if (raw_province != null) {
      _province = _boundaryAs<String>(
        raw_province,
        provincePointer,
        violations,
      );
    }
    final Object? raw_streetLine1 = rawMap['streetLine1'];
    String? _streetLine1;
    if (raw_streetLine1 != null) {
      _streetLine1 = _boundaryAs<String>(
        raw_streetLine1,
        streetLine1Pointer,
        violations,
      );
    }
    final Object? raw_streetLine2 = rawMap['streetLine2'];
    String? _streetLine2;
    if (raw_streetLine2 != null) {
      _streetLine2 = _boundaryAs<String>(
        raw_streetLine2,
        streetLine2Pointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateAddressInput>(
        targetType: 'UpdateAddressInput',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateAddressInput>(
      UpdateAddressInput.fromTrusted(
        city: _city,
        company: _company,
        countryCode: _countryCode,
        customFields: _customFields,
        defaultBillingAddress: _defaultBillingAddress,
        defaultShippingAddress: _defaultShippingAddress,
        fullName: _fullName,
        id: _id!,
        phoneNumber: _phoneNumber,
        postalCode: _postalCode,
        province: _province,
        streetLine1: _streetLine1,
        streetLine2: _streetLine2,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateAddressInput',
      );
    }
    final map = <String, Object?>{};
    final _city = this.city;
    if (_city != null) {
      map['city'] = _city;
    }
    final _company = this.company;
    if (_company != null) {
      map['company'] = _company;
    }
    final _countryCode = this.countryCode;
    if (_countryCode != null) {
      map['countryCode'] = _countryCode;
    }
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    final _defaultBillingAddress = this.defaultBillingAddress;
    if (_defaultBillingAddress != null) {
      map['defaultBillingAddress'] = _defaultBillingAddress;
    }
    final _defaultShippingAddress = this.defaultShippingAddress;
    if (_defaultShippingAddress != null) {
      map['defaultShippingAddress'] = _defaultShippingAddress;
    }
    final _fullName = this.fullName;
    if (_fullName != null) {
      map['fullName'] = _fullName;
    }
    map['id'] = this.id;
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    final _postalCode = this.postalCode;
    if (_postalCode != null) {
      map['postalCode'] = _postalCode;
    }
    final _province = this.province;
    if (_province != null) {
      map['province'] = _province;
    }
    final _streetLine1 = this.streetLine1;
    if (_streetLine1 != null) {
      map['streetLine1'] = _streetLine1;
    }
    final _streetLine2 = this.streetLine2;
    if (_streetLine2 != null) {
      map['streetLine2'] = _streetLine2;
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateAddressInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateAddressInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateAddressInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateAddressInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cityPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: cityPointer,
        get: (root) => root.city,
        set: (root, value) => root.copyWith(city: value as String?),
      ),
      companyPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: companyPointer,
        get: (root) => root.company,
        set: (root, value) => root.copyWith(company: value as String?),
      ),
      countryCodePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: countryCodePointer,
        get: (root) => root.countryCode,
        set: (root, value) => root.copyWith(countryCode: value as String?),
      ),
      customFieldsPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) =>
            root.copyWith(customFields: value as Map<String, dynamic>?),
      ),
      defaultBillingAddressPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: defaultBillingAddressPointer,
        get: (root) => root.defaultBillingAddress,
        set: (root, value) =>
            root.copyWith(defaultBillingAddress: value as bool?),
      ),
      defaultShippingAddressPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: defaultShippingAddressPointer,
        get: (root) => root.defaultShippingAddress,
        set: (root, value) =>
            root.copyWith(defaultShippingAddress: value as bool?),
      ),
      fullNamePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: fullNamePointer,
        get: (root) => root.fullName,
        set: (root, value) => root.copyWith(fullName: value as String?),
      ),
      idPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      phoneNumberPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      postalCodePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: postalCodePointer,
        get: (root) => root.postalCode,
        set: (root, value) => root.copyWith(postalCode: value as String?),
      ),
      provincePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: provincePointer,
        get: (root) => root.province,
        set: (root, value) => root.copyWith(province: value as String?),
      ),
      streetLine1Pointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: streetLine1Pointer,
        get: (root) => root.streetLine1,
        set: (root, value) => root.copyWith(streetLine1: value as String?),
      ),
      streetLine2Pointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: streetLine2Pointer,
        get: (root) => root.streetLine2,
        set: (root, value) => root.copyWith(streetLine2: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateAddressInputCopyWith {
  UpdateAddressInput call({
    String? city,
    String? company,
    String? countryCode,
    Map<String, dynamic>? customFields,
    bool? defaultBillingAddress,
    bool? defaultShippingAddress,
    String? fullName,
    String? id,
    String? phoneNumber,
    String? postalCode,
    String? province,
    String? streetLine1,
    String? streetLine2,
  });
}

final class _UpdateAddressInputCopyWith implements UpdateAddressInputCopyWith {
  const _UpdateAddressInputCopyWith(this._value);

  final UpdateAddressInput _value;

  @override
  UpdateAddressInput call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? countryCode = _sentinel,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    Object? id,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1 = _sentinel,
    Object? streetLine2 = _sentinel,
  }) {
    _value;
    return UpdateAddressInput.fromTrusted(
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      company: _zorphyCopyWithIdentical(company, _sentinel)
          ? _value.company
          : company as String?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields as Map<String, dynamic>?,
      defaultBillingAddress:
          _zorphyCopyWithIdentical(defaultBillingAddress, _sentinel)
          ? _value.defaultBillingAddress
          : defaultBillingAddress as bool?,
      defaultShippingAddress:
          _zorphyCopyWithIdentical(defaultShippingAddress, _sentinel)
          ? _value.defaultShippingAddress
          : defaultShippingAddress as bool?,
      fullName: _zorphyCopyWithIdentical(fullName, _sentinel)
          ? _value.fullName
          : fullName as String?,
      id: id == null ? _value.id : id as String,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      postalCode: _zorphyCopyWithIdentical(postalCode, _sentinel)
          ? _value.postalCode
          : postalCode as String?,
      province: _zorphyCopyWithIdentical(province, _sentinel)
          ? _value.province
          : province as String?,
      streetLine1: _zorphyCopyWithIdentical(streetLine1, _sentinel)
          ? _value.streetLine1
          : streetLine1 as String?,
      streetLine2: _zorphyCopyWithIdentical(streetLine2, _sentinel)
          ? _value.streetLine2
          : streetLine2 as String?,
    );
  }
}

final class UpdateAddressInputPatch implements ZorphyPatch<UpdateAddressInput> {
  UpdateAddressInputPatch({
    PatchValue<String?> city = const PatchValue.unchanged(),
    PatchValue<String?> company = const PatchValue.unchanged(),
    PatchValue<String?> countryCode = const PatchValue.unchanged(),
    PatchValue<Map<String, dynamic>?> customFields =
        const PatchValue.unchanged(),
    PatchValue<bool?> defaultBillingAddress = const PatchValue.unchanged(),
    PatchValue<bool?> defaultShippingAddress = const PatchValue.unchanged(),
    PatchValue<String?> fullName = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String?> phoneNumber = const PatchValue.unchanged(),
    PatchValue<String?> postalCode = const PatchValue.unchanged(),
    PatchValue<String?> province = const PatchValue.unchanged(),
    PatchValue<String?> streetLine1 = const PatchValue.unchanged(),
    PatchValue<String?> streetLine2 = const PatchValue.unchanged(),
  }) : city = city,
       company = company,
       countryCode = countryCode,
       customFields = customFields,
       defaultBillingAddress = defaultBillingAddress,
       defaultShippingAddress = defaultShippingAddress,
       fullName = fullName,
       id = id,
       phoneNumber = phoneNumber,
       postalCode = postalCode,
       province = province,
       streetLine1 = streetLine1,
       streetLine2 = streetLine2;

  final PatchValue<String?> city;

  final PatchValue<String?> company;

  final PatchValue<String?> countryCode;

  final PatchValue<Map<String, dynamic>?> customFields;

  final PatchValue<bool?> defaultBillingAddress;

  final PatchValue<bool?> defaultShippingAddress;

  final PatchValue<String?> fullName;

  final PatchValue<String> id;

  final PatchValue<String?> phoneNumber;

  final PatchValue<String?> postalCode;

  final PatchValue<String?> province;

  final PatchValue<String?> streetLine1;

  final PatchValue<String?> streetLine2;

  UpdateAddressInputPatch withCity(String? value) {
    return UpdateAddressInputPatch(
      city: PatchValue.set(value),
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withCompany(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: PatchValue.set(value),
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withCountryCode(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: PatchValue.set(value),
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withCustomFields(Map<String, dynamic>? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: PatchValue.set(value),
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withDefaultBillingAddress(bool? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: PatchValue.set(value),
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withDefaultShippingAddress(bool? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: PatchValue.set(value),
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withFullName(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: PatchValue.set(value),
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withId(String value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: PatchValue.set(value),
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withPhoneNumber(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: PatchValue.set(value),
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withPostalCode(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: PatchValue.set(value),
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withProvince(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: PatchValue.set(value),
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withStreetLine1(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: PatchValue.set(value),
      streetLine2: this.streetLine2,
    );
  }

  UpdateAddressInputPatch withStreetLine2(String? value) {
    return UpdateAddressInputPatch(
      city: this.city,
      company: this.company,
      countryCode: this.countryCode,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return city.isUnchanged &&
        company.isUnchanged &&
        countryCode.isUnchanged &&
        customFields.isUnchanged &&
        defaultBillingAddress.isUnchanged &&
        defaultShippingAddress.isUnchanged &&
        fullName.isUnchanged &&
        id.isUnchanged &&
        phoneNumber.isUnchanged &&
        postalCode.isUnchanged &&
        province.isUnchanged &&
        streetLine1.isUnchanged &&
        streetLine2.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.city.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.cityPointer
            : '${UpdateAddressInput.cityPointer}$pointer',
      );
    }
    for (final pointer in this.company.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.companyPointer
            : '${UpdateAddressInput.companyPointer}$pointer',
      );
    }
    for (final pointer in this.countryCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.countryCodePointer
            : '${UpdateAddressInput.countryCodePointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.customFieldsPointer
            : '${UpdateAddressInput.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.defaultBillingAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.defaultBillingAddressPointer
            : '${UpdateAddressInput.defaultBillingAddressPointer}$pointer',
      );
    }
    for (final pointer in this.defaultShippingAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.defaultShippingAddressPointer
            : '${UpdateAddressInput.defaultShippingAddressPointer}$pointer',
      );
    }
    for (final pointer in this.fullName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.fullNamePointer
            : '${UpdateAddressInput.fullNamePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.idPointer
            : '${UpdateAddressInput.idPointer}$pointer',
      );
    }
    for (final pointer in this.phoneNumber.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.phoneNumberPointer
            : '${UpdateAddressInput.phoneNumberPointer}$pointer',
      );
    }
    for (final pointer in this.postalCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.postalCodePointer
            : '${UpdateAddressInput.postalCodePointer}$pointer',
      );
    }
    for (final pointer in this.province.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.provincePointer
            : '${UpdateAddressInput.provincePointer}$pointer',
      );
    }
    for (final pointer in this.streetLine1.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.streetLine1Pointer
            : '${UpdateAddressInput.streetLine1Pointer}$pointer',
      );
    }
    for (final pointer in this.streetLine2.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UpdateAddressInput.streetLine2Pointer
            : '${UpdateAddressInput.streetLine2Pointer}$pointer',
      );
    }
    return paths;
  }

  @override
  UpdateAddressInput apply(covariant UpdateAddressInput target) {
    if (isEmpty) return target;
    return target.copyWith(
      city: this.city.isUnchanged ? target.city : this.city.valueOrNull,
      company: this.company.isUnchanged
          ? target.company
          : this.company.valueOrNull,
      countryCode: this.countryCode.isUnchanged
          ? target.countryCode
          : this.countryCode.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      defaultBillingAddress: this.defaultBillingAddress.isUnchanged
          ? target.defaultBillingAddress
          : this.defaultBillingAddress.valueOrNull,
      defaultShippingAddress: this.defaultShippingAddress.isUnchanged
          ? target.defaultShippingAddress
          : this.defaultShippingAddress.valueOrNull,
      fullName: this.fullName.isUnchanged
          ? target.fullName
          : this.fullName.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      phoneNumber: this.phoneNumber.isUnchanged
          ? target.phoneNumber
          : this.phoneNumber.valueOrNull,
      postalCode: this.postalCode.isUnchanged
          ? target.postalCode
          : this.postalCode.valueOrNull,
      province: this.province.isUnchanged
          ? target.province
          : this.province.valueOrNull,
      streetLine1: this.streetLine1.isUnchanged
          ? target.streetLine1
          : this.streetLine1.valueOrNull,
      streetLine2: this.streetLine2.isUnchanged
          ? target.streetLine2
          : this.streetLine2.valueOrNull,
    );
  }

  @override
  UpdateAddressInputPatch compose(ZorphyPatch<UpdateAddressInput> next) {
    if (next.isEmpty) return this;
    if (next is! UpdateAddressInputPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'UpdateAddressInputPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return UpdateAddressInputPatch(
      city: next.city.isUnchanged ? this.city : next.city,
      company: next.company.isUnchanged ? this.company : next.company,
      countryCode: next.countryCode.isUnchanged
          ? this.countryCode
          : next.countryCode,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      defaultBillingAddress: next.defaultBillingAddress.isUnchanged
          ? this.defaultBillingAddress
          : next.defaultBillingAddress,
      defaultShippingAddress: next.defaultShippingAddress.isUnchanged
          ? this.defaultShippingAddress
          : next.defaultShippingAddress,
      fullName: next.fullName.isUnchanged ? this.fullName : next.fullName,
      id: next.id.isUnchanged ? this.id : next.id,
      phoneNumber: next.phoneNumber.isUnchanged
          ? this.phoneNumber
          : next.phoneNumber,
      postalCode: next.postalCode.isUnchanged
          ? this.postalCode
          : next.postalCode,
      province: next.province.isUnchanged ? this.province : next.province,
      streetLine1: next.streetLine1.isUnchanged
          ? this.streetLine1
          : next.streetLine1,
      streetLine2: next.streetLine2.isUnchanged
          ? this.streetLine2
          : next.streetLine2,
    );
  }

  @override
  UpdateAddressInputPatch invert(UpdateAddressInput before) {
    return UpdateAddressInputPatch(
      city: this.city.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.city),
      company: this.company.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.company),
      countryCode: this.countryCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.countryCode),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      defaultBillingAddress: this.defaultBillingAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultBillingAddress),
      defaultShippingAddress: this.defaultShippingAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultShippingAddress),
      fullName: this.fullName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.fullName),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      phoneNumber: this.phoneNumber.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.phoneNumber),
      postalCode: this.postalCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.postalCode),
      province: this.province.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.province),
      streetLine1: this.streetLine1.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.streetLine1),
      streetLine2: this.streetLine2.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.streetLine2),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.city.isSet) wire['city'] = this.city.valueOrNull;
    if (this.company.isSet) wire['company'] = this.company.valueOrNull;
    if (this.countryCode.isSet)
      wire['countryCode'] = this.countryCode.valueOrNull;
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull?.map(
        (key, value) => MapEntry(key, value),
      );
    if (this.defaultBillingAddress.isSet)
      wire['defaultBillingAddress'] = this.defaultBillingAddress.valueOrNull;
    if (this.defaultShippingAddress.isSet)
      wire['defaultShippingAddress'] = this.defaultShippingAddress.valueOrNull;
    if (this.fullName.isSet) wire['fullName'] = this.fullName.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.phoneNumber.isSet)
      wire['phoneNumber'] = this.phoneNumber.valueOrNull;
    if (this.postalCode.isSet) wire['postalCode'] = this.postalCode.valueOrNull;
    if (this.province.isSet) wire['province'] = this.province.valueOrNull;
    if (this.streetLine1.isSet)
      wire['streetLine1'] = this.streetLine1.valueOrNull;
    if (this.streetLine2.isSet)
      wire['streetLine2'] = this.streetLine2.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'UpdateAddressInput',
      'patchKind': 'UpdateAddressInput',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static UpdateAddressInputPatch diff(
    UpdateAddressInput previous,
    UpdateAddressInput next,
  ) {
    if (identical(previous, next)) return UpdateAddressInputPatch();
    final patch_city = previous.city != next.city
        ? PatchValue<String?>.set(next.city)
        : const PatchValue<String?>.unchanged();
    final patch_company = previous.company != next.company
        ? PatchValue<String?>.set(next.company)
        : const PatchValue<String?>.unchanged();
    final patch_countryCode = previous.countryCode != next.countryCode
        ? PatchValue<String?>.set(next.countryCode)
        : const PatchValue<String?>.unchanged();
    final patch_customFields =
        !zorphyCollectionEquals(previous.customFields, next.customFields)
        ? PatchValue<Map<String, dynamic>?>.set(next.customFields)
        : const PatchValue<Map<String, dynamic>?>.unchanged();
    final patch_defaultBillingAddress =
        previous.defaultBillingAddress != next.defaultBillingAddress
        ? PatchValue<bool?>.set(next.defaultBillingAddress)
        : const PatchValue<bool?>.unchanged();
    final patch_defaultShippingAddress =
        previous.defaultShippingAddress != next.defaultShippingAddress
        ? PatchValue<bool?>.set(next.defaultShippingAddress)
        : const PatchValue<bool?>.unchanged();
    final patch_fullName = previous.fullName != next.fullName
        ? PatchValue<String?>.set(next.fullName)
        : const PatchValue<String?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_phoneNumber = previous.phoneNumber != next.phoneNumber
        ? PatchValue<String?>.set(next.phoneNumber)
        : const PatchValue<String?>.unchanged();
    final patch_postalCode = previous.postalCode != next.postalCode
        ? PatchValue<String?>.set(next.postalCode)
        : const PatchValue<String?>.unchanged();
    final patch_province = previous.province != next.province
        ? PatchValue<String?>.set(next.province)
        : const PatchValue<String?>.unchanged();
    final patch_streetLine1 = previous.streetLine1 != next.streetLine1
        ? PatchValue<String?>.set(next.streetLine1)
        : const PatchValue<String?>.unchanged();
    final patch_streetLine2 = previous.streetLine2 != next.streetLine2
        ? PatchValue<String?>.set(next.streetLine2)
        : const PatchValue<String?>.unchanged();
    return UpdateAddressInputPatch(
      city: patch_city,
      company: patch_company,
      countryCode: patch_countryCode,
      customFields: patch_customFields,
      defaultBillingAddress: patch_defaultBillingAddress,
      defaultShippingAddress: patch_defaultShippingAddress,
      fullName: patch_fullName,
      id: patch_id,
      phoneNumber: patch_phoneNumber,
      postalCode: patch_postalCode,
      province: patch_province,
      streetLine1: patch_streetLine1,
      streetLine2: patch_streetLine2,
    );
  }

  static ZorphyBoundaryResult<UpdateAddressInputPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String?>? cityValue;
    if (ops != null && ops.containsKey('city')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['city'],
        '$prefix/city',
        violations,
      );
      cityValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final cityDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/city',
          violations,
        );
        return cityDecoded == null
            ? null
            : PatchValue<String?>.set(cityDecoded);
      })();
    }
    PatchValue<String?>? companyValue;
    if (ops != null && ops.containsKey('company')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['company'],
        '$prefix/company',
        violations,
      );
      companyValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final companyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/company',
          violations,
        );
        return companyDecoded == null
            ? null
            : PatchValue<String?>.set(companyDecoded);
      })();
    }
    PatchValue<String?>? countryCodeValue;
    if (ops != null && ops.containsKey('countryCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['countryCode'],
        '$prefix/countryCode',
        violations,
      );
      countryCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final countryCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/countryCode',
          violations,
        );
        return countryCodeDecoded == null
            ? null
            : PatchValue<String?>.set(countryCodeDecoded);
      })();
    }
    PatchValue<Map<String, dynamic>?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null)
          return PatchValue<Map<String, dynamic>?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.mapValue<String, dynamic>(
          rawValue,
          '$prefix/customFields',
          violations,
          decodeKey: (key, keyPath, violations) =>
              ZorphyPatchWire.as<String>(key, keyPath, violations),
          decodeValue: (entry, entryPath, violations) =>
              ZorphyPatchWire.as<dynamic>(
                entry,
                entryPath,
                violations,
                nullable: true,
              ),
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Map<String, dynamic>?>.set(customFieldsDecoded);
      })();
    }
    PatchValue<bool?>? defaultBillingAddressValue;
    if (ops != null && ops.containsKey('defaultBillingAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultBillingAddress'],
        '$prefix/defaultBillingAddress',
        violations,
      );
      defaultBillingAddressValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final defaultBillingAddressDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/defaultBillingAddress',
          violations,
        );
        return defaultBillingAddressDecoded == null
            ? null
            : PatchValue<bool?>.set(defaultBillingAddressDecoded);
      })();
    }
    PatchValue<bool?>? defaultShippingAddressValue;
    if (ops != null && ops.containsKey('defaultShippingAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultShippingAddress'],
        '$prefix/defaultShippingAddress',
        violations,
      );
      defaultShippingAddressValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final defaultShippingAddressDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/defaultShippingAddress',
          violations,
        );
        return defaultShippingAddressDecoded == null
            ? null
            : PatchValue<bool?>.set(defaultShippingAddressDecoded);
      })();
    }
    PatchValue<String?>? fullNameValue;
    if (ops != null && ops.containsKey('fullName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['fullName'],
        '$prefix/fullName',
        violations,
      );
      fullNameValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final fullNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/fullName',
          violations,
        );
        return fullNameDecoded == null
            ? null
            : PatchValue<String?>.set(fullNameDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<String?>? phoneNumberValue;
    if (ops != null && ops.containsKey('phoneNumber')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['phoneNumber'],
        '$prefix/phoneNumber',
        violations,
      );
      phoneNumberValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final phoneNumberDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/phoneNumber',
          violations,
        );
        return phoneNumberDecoded == null
            ? null
            : PatchValue<String?>.set(phoneNumberDecoded);
      })();
    }
    PatchValue<String?>? postalCodeValue;
    if (ops != null && ops.containsKey('postalCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['postalCode'],
        '$prefix/postalCode',
        violations,
      );
      postalCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final postalCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/postalCode',
          violations,
        );
        return postalCodeDecoded == null
            ? null
            : PatchValue<String?>.set(postalCodeDecoded);
      })();
    }
    PatchValue<String?>? provinceValue;
    if (ops != null && ops.containsKey('province')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['province'],
        '$prefix/province',
        violations,
      );
      provinceValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final provinceDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/province',
          violations,
        );
        return provinceDecoded == null
            ? null
            : PatchValue<String?>.set(provinceDecoded);
      })();
    }
    PatchValue<String?>? streetLine1Value;
    if (ops != null && ops.containsKey('streetLine1')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['streetLine1'],
        '$prefix/streetLine1',
        violations,
      );
      streetLine1Value = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final streetLine1Decoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/streetLine1',
          violations,
        );
        return streetLine1Decoded == null
            ? null
            : PatchValue<String?>.set(streetLine1Decoded);
      })();
    }
    PatchValue<String?>? streetLine2Value;
    if (ops != null && ops.containsKey('streetLine2')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['streetLine2'],
        '$prefix/streetLine2',
        violations,
      );
      streetLine2Value = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final streetLine2Decoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/streetLine2',
          violations,
        );
        return streetLine2Decoded == null
            ? null
            : PatchValue<String?>.set(streetLine2Decoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateAddressInputPatch>(
        targetType: 'UpdateAddressInputPatch',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateAddressInputPatch>(
      UpdateAddressInputPatch(
        city: cityValue ?? const PatchValue<String?>.unchanged(),
        company: companyValue ?? const PatchValue<String?>.unchanged(),
        countryCode: countryCodeValue ?? const PatchValue<String?>.unchanged(),
        customFields:
            customFieldsValue ??
            const PatchValue<Map<String, dynamic>?>.unchanged(),
        defaultBillingAddress:
            defaultBillingAddressValue ?? const PatchValue<bool?>.unchanged(),
        defaultShippingAddress:
            defaultShippingAddressValue ?? const PatchValue<bool?>.unchanged(),
        fullName: fullNameValue ?? const PatchValue<String?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        phoneNumber: phoneNumberValue ?? const PatchValue<String?>.unchanged(),
        postalCode: postalCodeValue ?? const PatchValue<String?>.unchanged(),
        province: provinceValue ?? const PatchValue<String?>.unchanged(),
        streetLine1: streetLine1Value ?? const PatchValue<String?>.unchanged(),
        streetLine2: streetLine2Value ?? const PatchValue<String?>.unchanged(),
      ),
    );
  }
}

class UpdateAddressInputMockData {
  UpdateAddressInputMockData._();

  static UpdateAddressInput single({int seed = 0, int depth = 0}) {
    return UpdateAddressInput.fromTrusted(
      city: 'city-${seed}',
      company: 'company-${seed}',
      countryCode: 'countrycode-${seed}',
      customFields: {},
      defaultBillingAddress: seed.isEven,
      defaultShippingAddress: (seed + 645) % 2 == 0,
      fullName: 'fullname-${seed}',
      id: 'id-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      postalCode: 'postalcode-${seed}',
      province: 'province-${seed}',
      streetLine1: 'streetline1-${seed}',
      streetLine2: 'streetline2-${seed}',
    );
  }

  static UpdateAddressInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateAddressInput> list({int count = 10}) {
    return List<UpdateAddressInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static UpdateAddressInputPatch samplePatch() {
    var patch = UpdateAddressInputPatch();
    patch = patch.withCity('city-${0}');
    patch = patch.withCompany('company-${0}');
    patch = patch.withCountryCode('countrycode-${0}');
    patch = patch.withCustomFields({});
    patch = patch.withDefaultBillingAddress(0.isEven);
    patch = patch.withDefaultShippingAddress((0 + 645) % 2 == 0);
    patch = patch.withFullName('fullname-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withPhoneNumber('phonenumber-${0}');
    patch = patch.withPostalCode('postalcode-${0}');
    patch = patch.withProvince('province-${0}');
    patch = patch.withStreetLine1('streetline1-${0}');
    patch = patch.withStreetLine2('streetline2-${0}');
    return patch;
  }
}

class UpdateAddressInputWireFixtures {
  UpdateAddressInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateAddressInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['company'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['customFields'] = 'not-a-map');
    maps.add(
      Map<String, Object?>.of(base)..['defaultBillingAddress'] = 'not-a-bool',
    );
    maps.add(
      Map<String, Object?>.of(base)..['defaultShippingAddress'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..['fullName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['postalCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['province'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['streetLine1'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['streetLine2'] = 12345);
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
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
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [UpdateAddressInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateAddressInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateAddressInputLenses {
  const UpdateAddressInputLenses();

  ZorphyLens<UpdateAddressInput, String?> get city =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(UpdateAddressInput root) => root.city;

  static UpdateAddressInput _setCity(UpdateAddressInput root, String? value) =>
      root.copyWith(city: value);

  ZorphyLens<UpdateAddressInput, String?> get company =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(UpdateAddressInput root) => root.company;

  static UpdateAddressInput _setCompany(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(company: value);

  ZorphyLens<UpdateAddressInput, String?> get countryCode =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(UpdateAddressInput root) => root.countryCode;

  static UpdateAddressInput _setCountryCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(countryCode: value);

  ZorphyLens<UpdateAddressInput, Map<String, dynamic>?> get customFields =>
      const ZorphyLens<UpdateAddressInput, Map<String, dynamic>?>(
        path: UpdateAddressInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Map<String, dynamic>? _getCustomFields(UpdateAddressInput root) =>
      root.customFields;

  static UpdateAddressInput _setCustomFields(
    UpdateAddressInput root,
    Map<String, dynamic>? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<UpdateAddressInput, bool?> get defaultBillingAddress =>
      const ZorphyLens<UpdateAddressInput, bool?>(
        path: UpdateAddressInput.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static bool? _getDefaultBillingAddress(UpdateAddressInput root) =>
      root.defaultBillingAddress;

  static UpdateAddressInput _setDefaultBillingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);

  ZorphyLens<UpdateAddressInput, bool?> get defaultShippingAddress =>
      const ZorphyLens<UpdateAddressInput, bool?>(
        path: UpdateAddressInput.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static bool? _getDefaultShippingAddress(UpdateAddressInput root) =>
      root.defaultShippingAddress;

  static UpdateAddressInput _setDefaultShippingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  ZorphyLens<UpdateAddressInput, String?> get fullName =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(UpdateAddressInput root) => root.fullName;

  static UpdateAddressInput _setFullName(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(fullName: value);

  ZorphyLens<UpdateAddressInput, String> get id =>
      const ZorphyLens<UpdateAddressInput, String>(
        path: UpdateAddressInput.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateAddressInput root) => root.id;

  static UpdateAddressInput _setId(UpdateAddressInput root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<UpdateAddressInput, String?> get phoneNumber =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(UpdateAddressInput root) => root.phoneNumber;

  static UpdateAddressInput _setPhoneNumber(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<UpdateAddressInput, String?> get postalCode =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(UpdateAddressInput root) => root.postalCode;

  static UpdateAddressInput _setPostalCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(postalCode: value);

  ZorphyLens<UpdateAddressInput, String?> get province =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(UpdateAddressInput root) => root.province;

  static UpdateAddressInput _setProvince(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(province: value);

  ZorphyLens<UpdateAddressInput, String?> get streetLine1 =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String? _getStreetLine1(UpdateAddressInput root) => root.streetLine1;

  static UpdateAddressInput _setStreetLine1(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine1: value);

  ZorphyLens<UpdateAddressInput, String?> get streetLine2 =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(UpdateAddressInput root) => root.streetLine2;

  static UpdateAddressInput _setStreetLine2(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine2: value);
}

/// Typed field descriptors over [UpdateAddressInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateAddressInputFields.all`.
abstract final class UpdateAddressInputFields {
  static const ZorphyField<UpdateAddressInput, String?> city =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'city',
        jsonKey: 'city',
        pointer: UpdateAddressInput.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static const ZorphyField<UpdateAddressInput, String?> company =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: UpdateAddressInput.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<UpdateAddressInput, String?> countryCode =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'countryCode',
        jsonKey: 'countryCode',
        pointer: UpdateAddressInput.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static const ZorphyField<UpdateAddressInput, Map<String, dynamic>?>
  customFields = ZorphyField<UpdateAddressInput, Map<String, dynamic>?>(
    name: 'customFields',
    jsonKey: 'customFields',
    pointer: UpdateAddressInput.customFieldsPointer,
    get: _getCustomFields,
    set: _setCustomFields,
  );

  static const ZorphyField<UpdateAddressInput, bool?> defaultBillingAddress =
      ZorphyField<UpdateAddressInput, bool?>(
        name: 'defaultBillingAddress',
        jsonKey: 'defaultBillingAddress',
        pointer: UpdateAddressInput.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static const ZorphyField<UpdateAddressInput, bool?> defaultShippingAddress =
      ZorphyField<UpdateAddressInput, bool?>(
        name: 'defaultShippingAddress',
        jsonKey: 'defaultShippingAddress',
        pointer: UpdateAddressInput.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static const ZorphyField<UpdateAddressInput, String?> fullName =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: UpdateAddressInput.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<UpdateAddressInput, String> id =
      ZorphyField<UpdateAddressInput, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateAddressInput.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UpdateAddressInput, String?> phoneNumber =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: UpdateAddressInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<UpdateAddressInput, String?> postalCode =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer: UpdateAddressInput.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<UpdateAddressInput, String?> province =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: UpdateAddressInput.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<UpdateAddressInput, String?> streetLine1 =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer: UpdateAddressInput.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<UpdateAddressInput, String?> streetLine2 =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer: UpdateAddressInput.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static final List<ZorphyField<UpdateAddressInput, Object?>> all =
      List.unmodifiable([
        city.asObject,
        company.asObject,
        countryCode.asObject,
        customFields.asObject,
        defaultBillingAddress.asObject,
        defaultShippingAddress.asObject,
        fullName.asObject,
        id.asObject,
        phoneNumber.asObject,
        postalCode.asObject,
        province.asObject,
        streetLine1.asObject,
        streetLine2.asObject,
      ]);

  static String? _getCity(UpdateAddressInput root) => root.city;

  static UpdateAddressInput _setCity(UpdateAddressInput root, String? value) =>
      root.copyWith(city: value);

  static String? _getCompany(UpdateAddressInput root) => root.company;

  static UpdateAddressInput _setCompany(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(company: value);

  static String? _getCountryCode(UpdateAddressInput root) => root.countryCode;

  static UpdateAddressInput _setCountryCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(countryCode: value);

  static Map<String, dynamic>? _getCustomFields(UpdateAddressInput root) =>
      root.customFields;

  static UpdateAddressInput _setCustomFields(
    UpdateAddressInput root,
    Map<String, dynamic>? value,
  ) => root.copyWith(customFields: value);

  static bool? _getDefaultBillingAddress(UpdateAddressInput root) =>
      root.defaultBillingAddress;

  static UpdateAddressInput _setDefaultBillingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);

  static bool? _getDefaultShippingAddress(UpdateAddressInput root) =>
      root.defaultShippingAddress;

  static UpdateAddressInput _setDefaultShippingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  static String? _getFullName(UpdateAddressInput root) => root.fullName;

  static UpdateAddressInput _setFullName(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(fullName: value);

  static String _getId(UpdateAddressInput root) => root.id;

  static UpdateAddressInput _setId(UpdateAddressInput root, String value) =>
      root.copyWith(id: value);

  static String? _getPhoneNumber(UpdateAddressInput root) => root.phoneNumber;

  static UpdateAddressInput _setPhoneNumber(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getPostalCode(UpdateAddressInput root) => root.postalCode;

  static UpdateAddressInput _setPostalCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(postalCode: value);

  static String? _getProvince(UpdateAddressInput root) => root.province;

  static UpdateAddressInput _setProvince(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(province: value);

  static String? _getStreetLine1(UpdateAddressInput root) => root.streetLine1;

  static UpdateAddressInput _setStreetLine1(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine1: value);

  static String? _getStreetLine2(UpdateAddressInput root) => root.streetLine2;

  static UpdateAddressInput _setStreetLine2(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine2: value);
}

/// The reflection-free descriptor for [UpdateAddressInput] (issue #251).
final class _UpdateAddressInputDescriptor
    implements ZorphySingleKeyDescriptor<UpdateAddressInput> {
  const _UpdateAddressInputDescriptor._();

  String get typeName {
    return 'UpdateAddressInput';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<UpdateAddressInput, Object?>> get principalKeyFields {
    return [
      Field<UpdateAddressInput, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<UpdateAddressInput, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(UpdateAddressInput entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(UpdateAddressInput entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'UpdateAddressInput',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(UpdateAddressInput entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  Object? keyComponent(UpdateAddressInput entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: UpdateAddressInput.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'UpdateAddressInput',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<UpdateAddressInput, Object?>> get fields {
    return [
      Field<UpdateAddressInput, Object?>(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) =>
            entity.copyWith(customFields: value as Map<String, dynamic>?),
      ),
      Field<UpdateAddressInput, Object?>(
        'defaultBillingAddress',
        (entity) => entity.defaultBillingAddress,
        (entity, value) =>
            entity.copyWith(defaultBillingAddress: value as bool?),
      ),
      Field<UpdateAddressInput, Object?>(
        'defaultShippingAddress',
        (entity) => entity.defaultShippingAddress,
        (entity, value) =>
            entity.copyWith(defaultShippingAddress: value as bool?),
      ),
      Field<UpdateAddressInput, Object?>(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<UpdateAddressInput, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String?),
      ),
      Field<UpdateAddressInput, Object?>(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
    ];
  }

  List<ZorphyIndex<UpdateAddressInput>> get indexes {
    return const <ZorphyIndex<UpdateAddressInput>>[];
  }

  ZorphyPatch<UpdateAddressInput> diff(
    UpdateAddressInput previous,
    UpdateAddressInput next,
  ) {
    return UpdateAddressInputPatch.diff(previous, next);
  }

  UpdateAddressInput applyPatch(
    UpdateAddressInput entity,
    ZorphyPatch<UpdateAddressInput> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(UpdateAddressInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateAddressInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateAddressInput.fromWire(raw, mode: mode);
  }

  Object principalKeyOf(UpdateAddressInput entity) {
    return entity.id;
  }

  Field<UpdateAddressInput, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<UpdateAddressInput> a,
    ZorphyPatch<UpdateAddressInput> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<UpdateAddressInput> composePatches(
    ZorphyPatch<UpdateAddressInput> base,
    ZorphyPatch<UpdateAddressInput> next,
  ) {
    return base.compose(next);
  }
}
