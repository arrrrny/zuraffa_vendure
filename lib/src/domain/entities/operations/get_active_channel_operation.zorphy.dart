// dart format width=80
part of 'get_active_channel_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetActiveChannelData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelData.fromTrusted({required this.activeChannel});

  final GetActiveChannelDataActiveChannel activeChannel;

  static const GetActiveChannelDataLenses lenses = GetActiveChannelDataLenses();

  static const ZorphyValueDescriptor<GetActiveChannelData> descriptor =
      _GetActiveChannelDataDescriptor._();

  static const String activeChannelPointer = '/activeChannel';

  GetActiveChannelDataCopyWith get copyWith =>
      _GetActiveChannelDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelData &&
        this.activeChannel == other.activeChannel;
  }

  @override
  int get hashCode => Object.hashAll([activeChannel]);

  @override
  String toString() => 'GetActiveChannelData(activeChannel: ${activeChannel})';

  static ZorphyBoundaryResult<GetActiveChannelData> fromWire(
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
      return BoundaryErr<GetActiveChannelData>(
        targetType: 'GetActiveChannelData',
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
        if (!<String>{'activeChannel'}.contains(key)) {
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
    final Object? raw_activeChannel = rawMap['activeChannel'];
    GetActiveChannelDataActiveChannel? _activeChannel;
    final map_activeChannel = _boundaryObject(
      raw_activeChannel,
      activeChannelPointer,
      violations,
    );
    if (map_activeChannel != null) {
      GetActiveChannelDataActiveChannel.fromWire(
        map_activeChannel,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _activeChannel = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, activeChannelPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelData>(
        targetType: 'GetActiveChannelData',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelData>(
      GetActiveChannelData.fromTrusted(activeChannel: _activeChannel!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelData',
      );
    }
    final map = <String, Object?>{};
    map['activeChannel'] = this.activeChannel.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveChannelData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/activeChannel/')) {
        final nested = GetActiveChannelDataActiveChannel.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<
              GetActiveChannelData,
              GetActiveChannelDataActiveChannel
            >(
              path: activeChannelPointer,
              get: (root) => root.activeChannel,
              set: (root, value) => root.copyWith(activeChannel: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      activeChannelPointer => ZorphyLens<GetActiveChannelData, Object?>(
        path: activeChannelPointer,
        get: (root) => root.activeChannel,
        set: (root, value) => root.copyWith(
          activeChannel: value as GetActiveChannelDataActiveChannel,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataCopyWith {
  GetActiveChannelData call({GetActiveChannelDataActiveChannel? activeChannel});
}

final class _GetActiveChannelDataCopyWith
    implements GetActiveChannelDataCopyWith {
  const _GetActiveChannelDataCopyWith(this._value);

  final GetActiveChannelData _value;

  @override
  GetActiveChannelData call({Object? activeChannel}) {
    _value;
    return GetActiveChannelData.fromTrusted(
      activeChannel: activeChannel == null
          ? _value.activeChannel
          : activeChannel as GetActiveChannelDataActiveChannel,
    );
  }
}

class GetActiveChannelDataMockData {
  GetActiveChannelDataMockData._();

  static GetActiveChannelData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelData.fromTrusted(
      activeChannel: GetActiveChannelDataActiveChannelMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetActiveChannelData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelData> list({int count = 10}) {
    return List<GetActiveChannelData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class GetActiveChannelDataActiveChannel
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetActiveChannelDataActiveChannel.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.code,
    required this.token,
    required this.currencyCode,
    this.defaultTaxZone,
    this.defaultShippingZone,
    required this.defaultLanguageCode,
    List<LanguageCode>? availableLanguageCodes,
    required this.defaultCurrencyCode,
    required List<CurrencyCode> availableCurrencyCodes,
    this.trackInventory,
    this.outOfStockThreshold,
    required this.pricesIncludeTax,
    this.seller,
  }) : availableLanguageCodes = availableLanguageCodes == null
           ? null
           : List<LanguageCode>.unmodifiable(availableLanguageCodes),
       availableCurrencyCodes = List<CurrencyCode>.unmodifiable(
         availableCurrencyCodes,
       );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String code;

  final String token;

  final CurrencyCode currencyCode;

  final GetActiveChannelDataActiveChannelDefaultTaxZone? defaultTaxZone;

  final GetActiveChannelDataActiveChannelDefaultShippingZone?
  defaultShippingZone;

  final LanguageCode defaultLanguageCode;

  final List<LanguageCode>? availableLanguageCodes;

  final CurrencyCode defaultCurrencyCode;

  final List<CurrencyCode> availableCurrencyCodes;

  final bool? trackInventory;

  final int? outOfStockThreshold;

  final bool pricesIncludeTax;

  final GetActiveChannelDataActiveChannelSeller? seller;

  static const GetActiveChannelDataActiveChannelLenses lenses =
      GetActiveChannelDataActiveChannelLenses();

  static const ZorphyValueDescriptor<GetActiveChannelDataActiveChannel>
  descriptor = _GetActiveChannelDataActiveChannelDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String codePointer = '/code';

  static const String tokenPointer = '/token';

  static const String currencyCodePointer = '/currencyCode';

  static const String defaultTaxZonePointer = '/defaultTaxZone';

  static const String defaultShippingZonePointer = '/defaultShippingZone';

  static const String defaultLanguageCodePointer = '/defaultLanguageCode';

  static const String availableLanguageCodesPointer = '/availableLanguageCodes';

  static const String defaultCurrencyCodePointer = '/defaultCurrencyCode';

  static const String availableCurrencyCodesPointer = '/availableCurrencyCodes';

  static const String trackInventoryPointer = '/trackInventory';

  static const String outOfStockThresholdPointer = '/outOfStockThreshold';

  static const String pricesIncludeTaxPointer = '/pricesIncludeTax';

  static const String sellerPointer = '/seller';

  GetActiveChannelDataActiveChannelCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannel &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.code == other.code &&
        this.token == other.token &&
        this.currencyCode == other.currencyCode &&
        this.defaultTaxZone == other.defaultTaxZone &&
        this.defaultShippingZone == other.defaultShippingZone &&
        this.defaultLanguageCode == other.defaultLanguageCode &&
        ZorphyCollections.equals(
          this.availableLanguageCodes,
          other.availableLanguageCodes,
        ) &&
        this.defaultCurrencyCode == other.defaultCurrencyCode &&
        ZorphyCollections.equals(
          this.availableCurrencyCodes,
          other.availableCurrencyCodes,
        ) &&
        this.trackInventory == other.trackInventory &&
        this.outOfStockThreshold == other.outOfStockThreshold &&
        this.pricesIncludeTax == other.pricesIncludeTax &&
        this.seller == other.seller;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    code,
    token,
    currencyCode,
    defaultTaxZone,
    defaultShippingZone,
    defaultLanguageCode,
    ZorphyCollections.hash(availableLanguageCodes),
    defaultCurrencyCode,
    ZorphyCollections.hash(availableCurrencyCodes),
    trackInventory,
    outOfStockThreshold,
    pricesIncludeTax,
    seller,
  ]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannel(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, code: ${code}, token: ${token}, currencyCode: ${currencyCode}, defaultTaxZone: ${defaultTaxZone}, defaultShippingZone: ${defaultShippingZone}, defaultLanguageCode: ${defaultLanguageCode}, availableLanguageCodes: ${availableLanguageCodes}, defaultCurrencyCode: ${defaultCurrencyCode}, availableCurrencyCodes: ${availableCurrencyCodes}, trackInventory: ${trackInventory}, outOfStockThreshold: ${outOfStockThreshold}, pricesIncludeTax: ${pricesIncludeTax}, seller: ${seller})';

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannel> fromWire(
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
      return BoundaryErr<GetActiveChannelDataActiveChannel>(
        targetType: 'GetActiveChannelDataActiveChannel',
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
          'id',
          'createdAt',
          'updatedAt',
          'code',
          'token',
          'currencyCode',
          'defaultTaxZone',
          'defaultShippingZone',
          'defaultLanguageCode',
          'availableLanguageCodes',
          'defaultCurrencyCode',
          'availableCurrencyCodes',
          'trackInventory',
          'outOfStockThreshold',
          'pricesIncludeTax',
          'seller',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    final Object? raw_currencyCode = rawMap['currencyCode'];
    final CurrencyCode? _currencyCode =
        ZorphyPatchWire.enumByName<CurrencyCode>(
          CurrencyCode.values,
          raw_currencyCode,
          currencyCodePointer,
          violations,
        );
    final Object? raw_defaultTaxZone = rawMap['defaultTaxZone'];
    GetActiveChannelDataActiveChannelDefaultTaxZone? _defaultTaxZone;
    if (raw_defaultTaxZone != null) {
      final map_defaultTaxZone = _boundaryObject(
        raw_defaultTaxZone,
        defaultTaxZonePointer,
        violations,
      );
      if (map_defaultTaxZone != null) {
        GetActiveChannelDataActiveChannelDefaultTaxZone.fromWire(
          map_defaultTaxZone,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _defaultTaxZone = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, defaultTaxZonePointer),
          ),
        );
      }
    }
    final Object? raw_defaultShippingZone = rawMap['defaultShippingZone'];
    GetActiveChannelDataActiveChannelDefaultShippingZone? _defaultShippingZone;
    if (raw_defaultShippingZone != null) {
      final map_defaultShippingZone = _boundaryObject(
        raw_defaultShippingZone,
        defaultShippingZonePointer,
        violations,
      );
      if (map_defaultShippingZone != null) {
        GetActiveChannelDataActiveChannelDefaultShippingZone.fromWire(
          map_defaultShippingZone,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _defaultShippingZone = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, defaultShippingZonePointer),
          ),
        );
      }
    }
    final Object? raw_defaultLanguageCode = rawMap['defaultLanguageCode'];
    final LanguageCode? _defaultLanguageCode =
        ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          raw_defaultLanguageCode,
          defaultLanguageCodePointer,
          violations,
        );
    final Object? raw_availableLanguageCodes = rawMap['availableLanguageCodes'];
    List<LanguageCode>? _availableLanguageCodes;
    if (raw_availableLanguageCodes != null) {
      final list_availableLanguageCodes = _boundaryList(
        raw_availableLanguageCodes,
        availableLanguageCodesPointer,
        violations,
      );
      if (list_availableLanguageCodes != null) {
        final decoded_availableLanguageCodes = <LanguageCode>[];
        for (var i = 0; i < list_availableLanguageCodes.length; i++) {
          final path_availableLanguageCodes =
              availableLanguageCodesPointer + '[$i]';
          final element_availableLanguageCodes =
              ZorphyPatchWire.enumByName<LanguageCode>(
                LanguageCode.values,
                list_availableLanguageCodes[i],
                path_availableLanguageCodes,
                violations,
              );
          if (element_availableLanguageCodes != null) {
            decoded_availableLanguageCodes.add(element_availableLanguageCodes);
          }
        }
        _availableLanguageCodes = decoded_availableLanguageCodes;
      }
    }
    final Object? raw_defaultCurrencyCode = rawMap['defaultCurrencyCode'];
    final CurrencyCode? _defaultCurrencyCode =
        ZorphyPatchWire.enumByName<CurrencyCode>(
          CurrencyCode.values,
          raw_defaultCurrencyCode,
          defaultCurrencyCodePointer,
          violations,
        );
    final Object? raw_availableCurrencyCodes = rawMap['availableCurrencyCodes'];
    List<CurrencyCode>? _availableCurrencyCodes;
    final list_availableCurrencyCodes = _boundaryList(
      raw_availableCurrencyCodes,
      availableCurrencyCodesPointer,
      violations,
    );
    if (list_availableCurrencyCodes != null) {
      final decoded_availableCurrencyCodes = <CurrencyCode>[];
      for (var i = 0; i < list_availableCurrencyCodes.length; i++) {
        final path_availableCurrencyCodes =
            availableCurrencyCodesPointer + '[$i]';
        final element_availableCurrencyCodes =
            ZorphyPatchWire.enumByName<CurrencyCode>(
              CurrencyCode.values,
              list_availableCurrencyCodes[i],
              path_availableCurrencyCodes,
              violations,
            );
        if (element_availableCurrencyCodes != null) {
          decoded_availableCurrencyCodes.add(element_availableCurrencyCodes);
        }
      }
      _availableCurrencyCodes = decoded_availableCurrencyCodes;
    }
    final Object? raw_trackInventory = rawMap['trackInventory'];
    bool? _trackInventory;
    if (raw_trackInventory != null) {
      _trackInventory = _boundaryAs<bool>(
        raw_trackInventory,
        trackInventoryPointer,
        violations,
      );
    }
    final Object? raw_outOfStockThreshold = rawMap['outOfStockThreshold'];
    int? _outOfStockThreshold;
    if (raw_outOfStockThreshold != null) {
      _outOfStockThreshold = _boundaryAs<int>(
        raw_outOfStockThreshold,
        outOfStockThresholdPointer,
        violations,
      );
    }
    final Object? raw_pricesIncludeTax = rawMap['pricesIncludeTax'];
    final bool? _pricesIncludeTax = _boundaryAs<bool>(
      raw_pricesIncludeTax,
      pricesIncludeTaxPointer,
      violations,
    );
    final Object? raw_seller = rawMap['seller'];
    GetActiveChannelDataActiveChannelSeller? _seller;
    if (raw_seller != null) {
      final map_seller = _boundaryObject(raw_seller, sellerPointer, violations);
      if (map_seller != null) {
        GetActiveChannelDataActiveChannelSeller.fromWire(
          map_seller,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _seller = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, sellerPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannel>(
        targetType: 'GetActiveChannelDataActiveChannel',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannel>(
      GetActiveChannelDataActiveChannel.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        code: _code!,
        token: _token!,
        currencyCode: _currencyCode!,
        defaultTaxZone: _defaultTaxZone,
        defaultShippingZone: _defaultShippingZone,
        defaultLanguageCode: _defaultLanguageCode!,
        availableLanguageCodes: _availableLanguageCodes,
        defaultCurrencyCode: _defaultCurrencyCode!,
        availableCurrencyCodes: _availableCurrencyCodes!,
        trackInventory: _trackInventory,
        outOfStockThreshold: _outOfStockThreshold,
        pricesIncludeTax: _pricesIncludeTax!,
        seller: _seller,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannel',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['code'] = this.code;
    map['token'] = this.token;
    map['currencyCode'] = this.currencyCode.name;
    final _defaultTaxZone = this.defaultTaxZone;
    if (_defaultTaxZone != null) {
      map['defaultTaxZone'] = _defaultTaxZone.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _defaultShippingZone = this.defaultShippingZone;
    if (_defaultShippingZone != null) {
      map['defaultShippingZone'] = _defaultShippingZone.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['defaultLanguageCode'] = this.defaultLanguageCode.name;
    final _availableLanguageCodes = this.availableLanguageCodes;
    if (_availableLanguageCodes != null) {
      map['availableLanguageCodes'] = _availableLanguageCodes
          .map((e) => e.name)
          .toList();
    }
    map['defaultCurrencyCode'] = this.defaultCurrencyCode.name;
    map['availableCurrencyCodes'] = this.availableCurrencyCodes
        .map((e) => e.name)
        .toList();
    final _trackInventory = this.trackInventory;
    if (_trackInventory != null) {
      map['trackInventory'] = _trackInventory;
    }
    final _outOfStockThreshold = this.outOfStockThreshold;
    if (_outOfStockThreshold != null) {
      map['outOfStockThreshold'] = _outOfStockThreshold;
    }
    map['pricesIncludeTax'] = this.pricesIncludeTax;
    final _seller = this.seller;
    if (_seller != null) {
      map['seller'] = _seller.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannel> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveChannelDataActiveChannel.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannel].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelDataActiveChannel, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      codePointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      tokenPointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      currencyCodePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: currencyCodePointer,
          get: (root) => root.currencyCode,
          set: (root, value) =>
              root.copyWith(currencyCode: value as CurrencyCode),
        ),
      defaultTaxZonePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultTaxZonePointer,
          get: (root) => root.defaultTaxZone,
          set: (root, value) => root.copyWith(
            defaultTaxZone:
                value as GetActiveChannelDataActiveChannelDefaultTaxZone?,
          ),
        ),
      defaultShippingZonePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultShippingZonePointer,
          get: (root) => root.defaultShippingZone,
          set: (root, value) => root.copyWith(
            defaultShippingZone:
                value as GetActiveChannelDataActiveChannelDefaultShippingZone?,
          ),
        ),
      defaultLanguageCodePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultLanguageCodePointer,
          get: (root) => root.defaultLanguageCode,
          set: (root, value) =>
              root.copyWith(defaultLanguageCode: value as LanguageCode),
        ),
      availableLanguageCodesPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: availableLanguageCodesPointer,
          get: (root) => root.availableLanguageCodes,
          set: (root, value) => root.copyWith(
            availableLanguageCodes: value as List<LanguageCode>?,
          ),
        ),
      defaultCurrencyCodePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultCurrencyCodePointer,
          get: (root) => root.defaultCurrencyCode,
          set: (root, value) =>
              root.copyWith(defaultCurrencyCode: value as CurrencyCode),
        ),
      availableCurrencyCodesPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: availableCurrencyCodesPointer,
          get: (root) => root.availableCurrencyCodes,
          set: (root, value) => root.copyWith(
            availableCurrencyCodes: value as List<CurrencyCode>,
          ),
        ),
      trackInventoryPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: trackInventoryPointer,
          get: (root) => root.trackInventory,
          set: (root, value) => root.copyWith(trackInventory: value as bool?),
        ),
      outOfStockThresholdPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: outOfStockThresholdPointer,
          get: (root) => root.outOfStockThreshold,
          set: (root, value) =>
              root.copyWith(outOfStockThreshold: value as int?),
        ),
      pricesIncludeTaxPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: pricesIncludeTaxPointer,
          get: (root) => root.pricesIncludeTax,
          set: (root, value) => root.copyWith(pricesIncludeTax: value as bool),
        ),
      sellerPointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: sellerPointer,
        get: (root) => root.seller,
        set: (root, value) => root.copyWith(
          seller: value as GetActiveChannelDataActiveChannelSeller?,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelCopyWith {
  GetActiveChannelDataActiveChannel call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? code,
    String? token,
    CurrencyCode? currencyCode,
    GetActiveChannelDataActiveChannelDefaultTaxZone? defaultTaxZone,
    GetActiveChannelDataActiveChannelDefaultShippingZone? defaultShippingZone,
    LanguageCode? defaultLanguageCode,
    List<LanguageCode>? availableLanguageCodes,
    CurrencyCode? defaultCurrencyCode,
    List<CurrencyCode>? availableCurrencyCodes,
    bool? trackInventory,
    int? outOfStockThreshold,
    bool? pricesIncludeTax,
    GetActiveChannelDataActiveChannelSeller? seller,
  });
}

final class _GetActiveChannelDataActiveChannelCopyWith
    implements GetActiveChannelDataActiveChannelCopyWith {
  const _GetActiveChannelDataActiveChannelCopyWith(this._value);

  final GetActiveChannelDataActiveChannel _value;

  @override
  GetActiveChannelDataActiveChannel call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? code,
    Object? token,
    Object? currencyCode,
    Object? defaultTaxZone = _sentinel,
    Object? defaultShippingZone = _sentinel,
    Object? defaultLanguageCode,
    Object? availableLanguageCodes = _sentinel,
    Object? defaultCurrencyCode,
    Object? availableCurrencyCodes,
    Object? trackInventory = _sentinel,
    Object? outOfStockThreshold = _sentinel,
    Object? pricesIncludeTax,
    Object? seller = _sentinel,
  }) {
    _value;
    return GetActiveChannelDataActiveChannel.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      code: code == null ? _value.code : code as String,
      token: token == null ? _value.token : token as String,
      currencyCode: currencyCode == null
          ? _value.currencyCode
          : currencyCode as CurrencyCode,
      defaultTaxZone: _zorphyCopyWithIdentical(defaultTaxZone, _sentinel)
          ? _value.defaultTaxZone
          : defaultTaxZone as GetActiveChannelDataActiveChannelDefaultTaxZone?,
      defaultShippingZone:
          _zorphyCopyWithIdentical(defaultShippingZone, _sentinel)
          ? _value.defaultShippingZone
          : defaultShippingZone
                as GetActiveChannelDataActiveChannelDefaultShippingZone?,
      defaultLanguageCode: defaultLanguageCode == null
          ? _value.defaultLanguageCode
          : defaultLanguageCode as LanguageCode,
      availableLanguageCodes:
          _zorphyCopyWithIdentical(availableLanguageCodes, _sentinel)
          ? _value.availableLanguageCodes
          : availableLanguageCodes as List<LanguageCode>?,
      defaultCurrencyCode: defaultCurrencyCode == null
          ? _value.defaultCurrencyCode
          : defaultCurrencyCode as CurrencyCode,
      availableCurrencyCodes: availableCurrencyCodes == null
          ? _value.availableCurrencyCodes
          : availableCurrencyCodes as List<CurrencyCode>,
      trackInventory: _zorphyCopyWithIdentical(trackInventory, _sentinel)
          ? _value.trackInventory
          : trackInventory as bool?,
      outOfStockThreshold:
          _zorphyCopyWithIdentical(outOfStockThreshold, _sentinel)
          ? _value.outOfStockThreshold
          : outOfStockThreshold as int?,
      pricesIncludeTax: pricesIncludeTax == null
          ? _value.pricesIncludeTax
          : pricesIncludeTax as bool,
      seller: _zorphyCopyWithIdentical(seller, _sentinel)
          ? _value.seller
          : seller as GetActiveChannelDataActiveChannelSeller?,
    );
  }
}

class GetActiveChannelDataActiveChannelMockData {
  GetActiveChannelDataActiveChannelMockData._();

  static GetActiveChannelDataActiveChannel single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataActiveChannelMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelDataActiveChannel.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      code: 'code-${seed}',
      token: 'token-${seed}',
      currencyCode: CurrencyCode.values[seed % CurrencyCode.values.length],
      defaultTaxZone:
          GetActiveChannelDataActiveChannelDefaultTaxZoneMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      defaultShippingZone:
          GetActiveChannelDataActiveChannelDefaultShippingZoneMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      defaultLanguageCode:
          LanguageCode.values[seed % LanguageCode.values.length],
      availableLanguageCodes: [
        LanguageCode.values[seed % LanguageCode.values.length],
      ],
      defaultCurrencyCode:
          CurrencyCode.values[seed % CurrencyCode.values.length],
      availableCurrencyCodes: [
        CurrencyCode.values[seed % CurrencyCode.values.length],
      ],
      trackInventory: (seed + 417) % 2 == 0,
      outOfStockThreshold: seed % 97 + 442,
      pricesIncludeTax: (seed + 85) % 2 == 0,
      seller: GetActiveChannelDataActiveChannelSellerMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetActiveChannelDataActiveChannel? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannel> list({int count = 10}) {
    return List<GetActiveChannelDataActiveChannel>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class GetActiveChannelDataActiveChannelDefaultTaxZone
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetActiveChannelDataActiveChannelDefaultTaxZoneLenses lenses =
      GetActiveChannelDataActiveChannelDefaultTaxZoneLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultTaxZone
  >
  descriptor = _GetActiveChannelDataActiveChannelDefaultTaxZoneDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelDefaultTaxZone &&
        this.id == other.id &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([id, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultTaxZone(id: ${id}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZone>
  fromWire(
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
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultTaxZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZone',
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
        if (!<String>{'id', 'name', 'createdAt', 'updatedAt'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultTaxZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZone',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelDefaultTaxZone>(
      GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted(
        id: _id!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultTaxZone',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZone>
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultTaxZone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith {
  GetActiveChannelDataActiveChannelDefaultTaxZone call({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith
    implements GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith(this._value);

  final GetActiveChannelDataActiveChannelDefaultTaxZone _value;

  @override
  GetActiveChannelDataActiveChannelDefaultTaxZone call({
    Object? id,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneMockData {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMockData._();

  static GetActiveChannelDataActiveChannelDefaultTaxZone single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetActiveChannelDataActiveChannelDefaultTaxZone? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelDefaultTaxZone> list({
    int count = 10,
  }) {
    return List<GetActiveChannelDataActiveChannelDefaultTaxZone>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class GetActiveChannelDataActiveChannelDefaultShippingZone
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetActiveChannelDataActiveChannelDefaultShippingZoneLenses
  lenses = GetActiveChannelDataActiveChannelDefaultShippingZoneLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultShippingZone
  >
  descriptor =
      _GetActiveChannelDataActiveChannelDefaultShippingZoneDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelDefaultShippingZone &&
        this.id == other.id &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([id, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultShippingZone(id: ${id}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZone
  >
  fromWire(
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
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultShippingZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultShippingZone',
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
        if (!<String>{'id', 'name', 'createdAt', 'updatedAt'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultShippingZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultShippingZone',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelDefaultShippingZone>(
      GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted(
        id: _id!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultShippingZone',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZone
  >
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultShippingZone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith {
  GetActiveChannelDataActiveChannelDefaultShippingZone call({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith
    implements GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith(
    this._value,
  );

  final GetActiveChannelDataActiveChannelDefaultShippingZone _value;

  @override
  GetActiveChannelDataActiveChannelDefaultShippingZone call({
    Object? id,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneMockData {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMockData._();

  static GetActiveChannelDataActiveChannelDefaultShippingZone single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetActiveChannelDataActiveChannelDefaultShippingZone? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelDefaultShippingZone> list({
    int count = 10,
  }) {
    return List<GetActiveChannelDataActiveChannelDefaultShippingZone>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class GetActiveChannelDataActiveChannelSeller
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelDataActiveChannelSeller.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String name;

  static const GetActiveChannelDataActiveChannelSellerLenses lenses =
      GetActiveChannelDataActiveChannelSellerLenses();

  static const ZorphyValueDescriptor<GetActiveChannelDataActiveChannelSeller>
  descriptor = _GetActiveChannelDataActiveChannelSellerDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String namePointer = '/name';

  GetActiveChannelDataActiveChannelSellerCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelSellerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelSeller &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, createdAt, updatedAt, name]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelSeller(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, name: ${name})';

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelSeller> fromWire(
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
      return BoundaryErr<GetActiveChannelDataActiveChannelSeller>(
        targetType: 'GetActiveChannelDataActiveChannelSeller',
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
        if (!<String>{'id', 'createdAt', 'updatedAt', 'name'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannelSeller>(
        targetType: 'GetActiveChannelDataActiveChannelSeller',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelSeller>(
      GetActiveChannelDataActiveChannelSeller.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelSeller',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelSeller> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveChannelDataActiveChannelSeller.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelSeller].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      namePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelSellerCopyWith {
  GetActiveChannelDataActiveChannelSeller call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
  });
}

final class _GetActiveChannelDataActiveChannelSellerCopyWith
    implements GetActiveChannelDataActiveChannelSellerCopyWith {
  const _GetActiveChannelDataActiveChannelSellerCopyWith(this._value);

  final GetActiveChannelDataActiveChannelSeller _value;

  @override
  GetActiveChannelDataActiveChannelSeller call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? name,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelSeller.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetActiveChannelDataActiveChannelSellerMockData {
  GetActiveChannelDataActiveChannelSellerMockData._();

  static GetActiveChannelDataActiveChannelSeller single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetActiveChannelDataActiveChannelSeller.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      name: 'name-${seed}',
    );
  }

  static GetActiveChannelDataActiveChannelSeller? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelSeller> list({int count = 10}) {
    return List<GetActiveChannelDataActiveChannelSeller>.generate(
      count,
      (index) => single(seed: index),
    );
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [GetActiveChannelData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataLenses {
  const GetActiveChannelDataLenses();

  ZorphyLens<GetActiveChannelData, GetActiveChannelDataActiveChannel>
  get activeChannel =>
      const ZorphyLens<GetActiveChannelData, GetActiveChannelDataActiveChannel>(
        path: GetActiveChannelData.activeChannelPointer,
        get: _getActiveChannel,
        set: _setActiveChannel,
      );

  static GetActiveChannelDataActiveChannel _getActiveChannel(
    GetActiveChannelData root,
  ) => root.activeChannel;

  static GetActiveChannelData _setActiveChannel(
    GetActiveChannelData root,
    GetActiveChannelDataActiveChannel value,
  ) => root.copyWith(activeChannel: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannel] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannel.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelLenses {
  const GetActiveChannelDataActiveChannelLenses();

  ZorphyLens<GetActiveChannelDataActiveChannel, String> get id =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, String>(
        path: GetActiveChannelDataActiveChannel.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveChannelDataActiveChannel root) => root.id;

  static GetActiveChannelDataActiveChannel _setId(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, DateTime> get createdAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, DateTime>(
        path: GetActiveChannelDataActiveChannel.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannel root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannel _setCreatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, DateTime> get updatedAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, DateTime>(
        path: GetActiveChannelDataActiveChannel.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannel root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannel _setUpdatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, String> get code =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, String>(
        path: GetActiveChannelDataActiveChannel.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetActiveChannelDataActiveChannel root) => root.code;

  static GetActiveChannelDataActiveChannel _setCode(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, String> get token =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, String>(
        path: GetActiveChannelDataActiveChannel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(GetActiveChannelDataActiveChannel root) => root.token;

  static GetActiveChannelDataActiveChannel _setToken(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(token: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>
  get currencyCode =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>(
        path: GetActiveChannelDataActiveChannel.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static CurrencyCode _getCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.currencyCode;

  static GetActiveChannelDataActiveChannel _setCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultTaxZone?
  >
  get defaultTaxZone =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultTaxZone?
      >(
        path: GetActiveChannelDataActiveChannel.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static GetActiveChannelDataActiveChannelDefaultTaxZone? _getDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultTaxZone;

  static GetActiveChannelDataActiveChannel _setDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultTaxZone? value,
  ) => root.copyWith(defaultTaxZone: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultShippingZone?
  >
  get defaultShippingZone =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultShippingZone?
      >(
        path: GetActiveChannelDataActiveChannel.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static GetActiveChannelDataActiveChannelDefaultShippingZone?
  _getDefaultShippingZone(GetActiveChannelDataActiveChannel root) =>
      root.defaultShippingZone;

  static GetActiveChannelDataActiveChannel _setDefaultShippingZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultShippingZone? value,
  ) => root.copyWith(defaultShippingZone: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, LanguageCode>
  get defaultLanguageCode =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, LanguageCode>(
        path: GetActiveChannelDataActiveChannel.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static LanguageCode _getDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultLanguageCode;

  static GetActiveChannelDataActiveChannel _setDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
    LanguageCode value,
  ) => root.copyWith(defaultLanguageCode: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, List<LanguageCode>?>
  get availableLanguageCodes =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, List<LanguageCode>?>(
        path: GetActiveChannelDataActiveChannel.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static List<LanguageCode>? _getAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableLanguageCodes;

  static GetActiveChannelDataActiveChannel _setAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>
  get defaultCurrencyCode =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>(
        path: GetActiveChannelDataActiveChannel.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static CurrencyCode _getDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultCurrencyCode;

  static GetActiveChannelDataActiveChannel _setDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(defaultCurrencyCode: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, List<CurrencyCode>>
  get availableCurrencyCodes =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, List<CurrencyCode>>(
        path: GetActiveChannelDataActiveChannel.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static List<CurrencyCode> _getAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableCurrencyCodes;

  static GetActiveChannelDataActiveChannel _setAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, bool?> get trackInventory =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, bool?>(
        path: GetActiveChannelDataActiveChannel.trackInventoryPointer,
        get: _getTrackInventory,
        set: _setTrackInventory,
      );

  static bool? _getTrackInventory(GetActiveChannelDataActiveChannel root) =>
      root.trackInventory;

  static GetActiveChannelDataActiveChannel _setTrackInventory(
    GetActiveChannelDataActiveChannel root,
    bool? value,
  ) => root.copyWith(trackInventory: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, int?> get outOfStockThreshold =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, int?>(
        path: GetActiveChannelDataActiveChannel.outOfStockThresholdPointer,
        get: _getOutOfStockThreshold,
        set: _setOutOfStockThreshold,
      );

  static int? _getOutOfStockThreshold(GetActiveChannelDataActiveChannel root) =>
      root.outOfStockThreshold;

  static GetActiveChannelDataActiveChannel _setOutOfStockThreshold(
    GetActiveChannelDataActiveChannel root,
    int? value,
  ) => root.copyWith(outOfStockThreshold: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, bool> get pricesIncludeTax =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, bool>(
        path: GetActiveChannelDataActiveChannel.pricesIncludeTaxPointer,
        get: _getPricesIncludeTax,
        set: _setPricesIncludeTax,
      );

  static bool _getPricesIncludeTax(GetActiveChannelDataActiveChannel root) =>
      root.pricesIncludeTax;

  static GetActiveChannelDataActiveChannel _setPricesIncludeTax(
    GetActiveChannelDataActiveChannel root,
    bool value,
  ) => root.copyWith(pricesIncludeTax: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelSeller?
  >
  get seller =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelSeller?
      >(
        path: GetActiveChannelDataActiveChannel.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static GetActiveChannelDataActiveChannelSeller? _getSeller(
    GetActiveChannelDataActiveChannel root,
  ) => root.seller;

  static GetActiveChannelDataActiveChannel _setSeller(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelSeller? value,
  ) => root.copyWith(seller: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultTaxZone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultTaxZone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultTaxZoneLenses {
  const GetActiveChannelDataActiveChannelDefaultTaxZoneLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String> get id =>
      const ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveChannelDataActiveChannelDefaultTaxZone root) =>
      root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String>
  get name =>
      const ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultShippingZone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultShippingZone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultShippingZoneLenses {
  const GetActiveChannelDataActiveChannelDefaultShippingZoneLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, String>
  get id =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, String>
  get name =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelSeller] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelSeller.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelSellerLenses {
  const GetActiveChannelDataActiveChannelSellerLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, String> get id =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, String>(
        path: GetActiveChannelDataActiveChannelSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveChannelDataActiveChannelSeller root) => root.id;

  static GetActiveChannelDataActiveChannelSeller _setId(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime> get createdAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime>(
        path: GetActiveChannelDataActiveChannelSeller.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannelSeller _setCreatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime> get updatedAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime>(
        path: GetActiveChannelDataActiveChannelSeller.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannelSeller _setUpdatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, String> get name =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, String>(
        path: GetActiveChannelDataActiveChannelSeller.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetActiveChannelDataActiveChannelSeller root) =>
      root.name;

  static GetActiveChannelDataActiveChannelSeller _setName(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetActiveChannelData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataFields.all`.
abstract final class GetActiveChannelDataFields {
  static const ZorphyField<
    GetActiveChannelData,
    GetActiveChannelDataActiveChannel
  >
  activeChannel =
      ZorphyField<GetActiveChannelData, GetActiveChannelDataActiveChannel>(
        name: 'activeChannel',
        jsonKey: 'activeChannel',
        pointer: GetActiveChannelData.activeChannelPointer,
        get: _getActiveChannel,
        set: _setActiveChannel,
      );

  static final List<ZorphyField<GetActiveChannelData, Object?>> all =
      List.unmodifiable([activeChannel.asObject]);

  static GetActiveChannelDataActiveChannel _getActiveChannel(
    GetActiveChannelData root,
  ) => root.activeChannel;

  static GetActiveChannelData _setActiveChannel(
    GetActiveChannelData root,
    GetActiveChannelDataActiveChannel value,
  ) => root.copyWith(activeChannel: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannel] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelFields.all`.
abstract final class GetActiveChannelDataActiveChannelFields {
  static const ZorphyField<GetActiveChannelDataActiveChannel, String> id =
      ZorphyField<GetActiveChannelDataActiveChannel, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannel.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, DateTime>
  createdAt = ZorphyField<GetActiveChannelDataActiveChannel, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetActiveChannelDataActiveChannel.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, DateTime>
  updatedAt = ZorphyField<GetActiveChannelDataActiveChannel, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetActiveChannelDataActiveChannel.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, String> code =
      ZorphyField<GetActiveChannelDataActiveChannel, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetActiveChannelDataActiveChannel.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, String> token =
      ZorphyField<GetActiveChannelDataActiveChannel, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: GetActiveChannelDataActiveChannel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>
  currencyCode = ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>(
    name: 'currencyCode',
    jsonKey: 'currencyCode',
    pointer: GetActiveChannelDataActiveChannel.currencyCodePointer,
    get: _getCurrencyCode,
    set: _setCurrencyCode,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultTaxZone?
  >
  defaultTaxZone =
      ZorphyField<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultTaxZone?
      >(
        name: 'defaultTaxZone',
        jsonKey: 'defaultTaxZone',
        pointer: GetActiveChannelDataActiveChannel.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultShippingZone?
  >
  defaultShippingZone =
      ZorphyField<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultShippingZone?
      >(
        name: 'defaultShippingZone',
        jsonKey: 'defaultShippingZone',
        pointer: GetActiveChannelDataActiveChannel.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, LanguageCode>
  defaultLanguageCode =
      ZorphyField<GetActiveChannelDataActiveChannel, LanguageCode>(
        name: 'defaultLanguageCode',
        jsonKey: 'defaultLanguageCode',
        pointer: GetActiveChannelDataActiveChannel.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    List<LanguageCode>?
  >
  availableLanguageCodes =
      ZorphyField<GetActiveChannelDataActiveChannel, List<LanguageCode>?>(
        name: 'availableLanguageCodes',
        jsonKey: 'availableLanguageCodes',
        pointer:
            GetActiveChannelDataActiveChannel.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>
  defaultCurrencyCode =
      ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>(
        name: 'defaultCurrencyCode',
        jsonKey: 'defaultCurrencyCode',
        pointer: GetActiveChannelDataActiveChannel.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    List<CurrencyCode>
  >
  availableCurrencyCodes =
      ZorphyField<GetActiveChannelDataActiveChannel, List<CurrencyCode>>(
        name: 'availableCurrencyCodes',
        jsonKey: 'availableCurrencyCodes',
        pointer:
            GetActiveChannelDataActiveChannel.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, bool?>
  trackInventory = ZorphyField<GetActiveChannelDataActiveChannel, bool?>(
    name: 'trackInventory',
    jsonKey: 'trackInventory',
    pointer: GetActiveChannelDataActiveChannel.trackInventoryPointer,
    get: _getTrackInventory,
    set: _setTrackInventory,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, int?>
  outOfStockThreshold = ZorphyField<GetActiveChannelDataActiveChannel, int?>(
    name: 'outOfStockThreshold',
    jsonKey: 'outOfStockThreshold',
    pointer: GetActiveChannelDataActiveChannel.outOfStockThresholdPointer,
    get: _getOutOfStockThreshold,
    set: _setOutOfStockThreshold,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, bool>
  pricesIncludeTax = ZorphyField<GetActiveChannelDataActiveChannel, bool>(
    name: 'pricesIncludeTax',
    jsonKey: 'pricesIncludeTax',
    pointer: GetActiveChannelDataActiveChannel.pricesIncludeTaxPointer,
    get: _getPricesIncludeTax,
    set: _setPricesIncludeTax,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelSeller?
  >
  seller =
      ZorphyField<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelSeller?
      >(
        name: 'seller',
        jsonKey: 'seller',
        pointer: GetActiveChannelDataActiveChannel.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static final List<ZorphyField<GetActiveChannelDataActiveChannel, Object?>>
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    code.asObject,
    token.asObject,
    currencyCode.asObject,
    defaultTaxZone.asObject,
    defaultShippingZone.asObject,
    defaultLanguageCode.asObject,
    availableLanguageCodes.asObject,
    defaultCurrencyCode.asObject,
    availableCurrencyCodes.asObject,
    trackInventory.asObject,
    outOfStockThreshold.asObject,
    pricesIncludeTax.asObject,
    seller.asObject,
  ]);

  static String _getId(GetActiveChannelDataActiveChannel root) => root.id;

  static GetActiveChannelDataActiveChannel _setId(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannel root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannel _setCreatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannel root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannel _setUpdatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getCode(GetActiveChannelDataActiveChannel root) => root.code;

  static GetActiveChannelDataActiveChannel _setCode(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(code: value);

  static String _getToken(GetActiveChannelDataActiveChannel root) => root.token;

  static GetActiveChannelDataActiveChannel _setToken(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(token: value);

  static CurrencyCode _getCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.currencyCode;

  static GetActiveChannelDataActiveChannel _setCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  static GetActiveChannelDataActiveChannelDefaultTaxZone? _getDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultTaxZone;

  static GetActiveChannelDataActiveChannel _setDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultTaxZone? value,
  ) => root.copyWith(defaultTaxZone: value);

  static GetActiveChannelDataActiveChannelDefaultShippingZone?
  _getDefaultShippingZone(GetActiveChannelDataActiveChannel root) =>
      root.defaultShippingZone;

  static GetActiveChannelDataActiveChannel _setDefaultShippingZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultShippingZone? value,
  ) => root.copyWith(defaultShippingZone: value);

  static LanguageCode _getDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultLanguageCode;

  static GetActiveChannelDataActiveChannel _setDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
    LanguageCode value,
  ) => root.copyWith(defaultLanguageCode: value);

  static List<LanguageCode>? _getAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableLanguageCodes;

  static GetActiveChannelDataActiveChannel _setAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  static CurrencyCode _getDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultCurrencyCode;

  static GetActiveChannelDataActiveChannel _setDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(defaultCurrencyCode: value);

  static List<CurrencyCode> _getAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableCurrencyCodes;

  static GetActiveChannelDataActiveChannel _setAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  static bool? _getTrackInventory(GetActiveChannelDataActiveChannel root) =>
      root.trackInventory;

  static GetActiveChannelDataActiveChannel _setTrackInventory(
    GetActiveChannelDataActiveChannel root,
    bool? value,
  ) => root.copyWith(trackInventory: value);

  static int? _getOutOfStockThreshold(GetActiveChannelDataActiveChannel root) =>
      root.outOfStockThreshold;

  static GetActiveChannelDataActiveChannel _setOutOfStockThreshold(
    GetActiveChannelDataActiveChannel root,
    int? value,
  ) => root.copyWith(outOfStockThreshold: value);

  static bool _getPricesIncludeTax(GetActiveChannelDataActiveChannel root) =>
      root.pricesIncludeTax;

  static GetActiveChannelDataActiveChannel _setPricesIncludeTax(
    GetActiveChannelDataActiveChannel root,
    bool value,
  ) => root.copyWith(pricesIncludeTax: value);

  static GetActiveChannelDataActiveChannelSeller? _getSeller(
    GetActiveChannelDataActiveChannel root,
  ) => root.seller;

  static GetActiveChannelDataActiveChannel _setSeller(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelSeller? value,
  ) => root.copyWith(seller: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultTaxZone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultTaxZoneFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultTaxZoneFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    String
  >
  id = ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetActiveChannelDataActiveChannelDefaultTaxZone.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    String
  >
  name = ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetActiveChannelDataActiveChannelDefaultTaxZone.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    DateTime
  >
  createdAt =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZone.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    DateTime
  >
  updatedAt =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZone.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(GetActiveChannelDataActiveChannelDefaultTaxZone root) =>
      root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultShippingZone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultShippingZoneFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultShippingZoneFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    String
  >
  id =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultShippingZone, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    String
  >
  name =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultShippingZone, String>(
        name: 'name',
        jsonKey: 'name',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZone
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZone
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelSeller] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelSellerFields.all`.
abstract final class GetActiveChannelDataActiveChannelSellerFields {
  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, String> id =
      ZorphyField<GetActiveChannelDataActiveChannelSeller, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannelSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>
  createdAt = ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetActiveChannelDataActiveChannelSeller.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>
  updatedAt = ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetActiveChannelDataActiveChannelSeller.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, String>
  name = ZorphyField<GetActiveChannelDataActiveChannelSeller, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetActiveChannelDataActiveChannelSeller.namePointer,
    get: _getName,
    set: _setName,
  );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelSeller, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    name.asObject,
  ]);

  static String _getId(GetActiveChannelDataActiveChannelSeller root) => root.id;

  static GetActiveChannelDataActiveChannelSeller _setId(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannelSeller _setCreatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannelSeller _setUpdatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getName(GetActiveChannelDataActiveChannelSeller root) =>
      root.name;

  static GetActiveChannelDataActiveChannelSeller _setName(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(name: value);
}

/// The reflection-free value descriptor for [GetActiveChannelData] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataDescriptor
    implements ZorphyValueDescriptor<GetActiveChannelData> {
  const _GetActiveChannelDataDescriptor._();

  String get typeName {
    return 'GetActiveChannelData';
  }

  List<Field<GetActiveChannelData, Object?>> get fields {
    return [
      Field<GetActiveChannelData, Object?>(
        'activeChannel',
        (entity) => entity.activeChannel,
        (entity, value) => entity.copyWith(
          activeChannel: value as GetActiveChannelDataActiveChannel,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveChannelData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelData.fromWire(raw, mode: mode);
  }

  Field<GetActiveChannelData, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannel] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDescriptor
    implements ZorphyValueDescriptor<GetActiveChannelDataActiveChannel> {
  const _GetActiveChannelDataActiveChannelDescriptor._();

  String get typeName {
    return 'GetActiveChannelDataActiveChannel';
  }

  List<Field<GetActiveChannelDataActiveChannel, Object?>> get fields {
    return [
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'defaultTaxZone',
        (entity) => entity.defaultTaxZone,
        (entity, value) => entity.copyWith(
          defaultTaxZone:
              value as GetActiveChannelDataActiveChannelDefaultTaxZone?,
        ),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'defaultShippingZone',
        (entity) => entity.defaultShippingZone,
        (entity, value) => entity.copyWith(
          defaultShippingZone:
              value as GetActiveChannelDataActiveChannelDefaultShippingZone?,
        ),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'defaultLanguageCode',
        (entity) => entity.defaultLanguageCode,
        (entity, value) =>
            entity.copyWith(defaultLanguageCode: value as LanguageCode),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'availableLanguageCodes',
        (entity) => entity.availableLanguageCodes,
        (entity, value) => entity.copyWith(
          availableLanguageCodes: value as List<LanguageCode>?,
        ),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'defaultCurrencyCode',
        (entity) => entity.defaultCurrencyCode,
        (entity, value) =>
            entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'availableCurrencyCodes',
        (entity) => entity.availableCurrencyCodes,
        (entity, value) => entity.copyWith(
          availableCurrencyCodes: value as List<CurrencyCode>,
        ),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'trackInventory',
        (entity) => entity.trackInventory,
        (entity, value) => entity.copyWith(trackInventory: value as bool?),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'outOfStockThreshold',
        (entity) => entity.outOfStockThreshold,
        (entity, value) => entity.copyWith(outOfStockThreshold: value as int?),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'pricesIncludeTax',
        (entity) => entity.pricesIncludeTax,
        (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
      ),
      Field<GetActiveChannelDataActiveChannel, Object?>(
        'seller',
        (entity) => entity.seller,
        (entity, value) => entity.copyWith(
          seller: value as GetActiveChannelDataActiveChannelSeller?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveChannelDataActiveChannel entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannel> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannel.fromWire(raw, mode: mode);
  }

  Field<GetActiveChannelDataActiveChannel, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultTaxZone] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultTaxZoneDescriptor
    implements
        ZorphyValueDescriptor<GetActiveChannelDataActiveChannelDefaultTaxZone> {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneDescriptor._();

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultTaxZone';
  }

  List<Field<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>>
  get fields {
    return [
      Field<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultTaxZone entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZone>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromWire(
      raw,
      mode: mode,
    );
  }

  Field<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultShippingZone] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultShippingZoneDescriptor
    implements
        ZorphyValueDescriptor<
          GetActiveChannelDataActiveChannelDefaultShippingZone
        > {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneDescriptor._();

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultShippingZone';
  }

  List<Field<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>>
  get fields {
    return [
      Field<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultShippingZone entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultShippingZone>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromWire(
      raw,
      mode: mode,
    );
  }

  Field<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>?
  fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelSeller] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelSellerDescriptor
    implements ZorphyValueDescriptor<GetActiveChannelDataActiveChannelSeller> {
  const _GetActiveChannelDataActiveChannelSellerDescriptor._();

  String get typeName {
    return 'GetActiveChannelDataActiveChannelSeller';
  }

  List<Field<GetActiveChannelDataActiveChannelSeller, Object?>> get fields {
    return [
      Field<GetActiveChannelDataActiveChannelSeller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<GetActiveChannelDataActiveChannelSeller, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<GetActiveChannelDataActiveChannelSeller, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      Field<GetActiveChannelDataActiveChannelSeller, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveChannelDataActiveChannelSeller entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelSeller> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelSeller.fromWire(raw, mode: mode);
  }

  Field<GetActiveChannelDataActiveChannelSeller, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
