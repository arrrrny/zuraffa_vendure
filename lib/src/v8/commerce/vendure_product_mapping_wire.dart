part of 'vendure_product_mapping.dart';

/// A JSON object under a selection, with typed field readers that raise a
/// boundary [AppFailure] naming the JSON pointer instead of a cast error.
final class _Wire {
  _Wire(this.map, this.path);

  final Map<String, Object?> map;
  final String path;

  String string(String key) {
    final value = map[key];
    if (value is String) return value;
    throw _violation(key, 'String', value);
  }

  double number(String key) {
    final value = map[key];
    if (value is num) return value.toDouble();
    throw _violation(key, 'double', value);
  }

  int integer(String key) {
    final value = map[key];
    if (value is int) return value;
    if (value is num && value == value.truncateToDouble()) return value.toInt();
    throw _violation(key, 'int', value);
  }

  bool boolean(String key) {
    final value = map[key];
    if (value is bool) return value;
    throw _violation(key, 'bool', value);
  }

  DateTime dateTime(String key) {
    final value = map[key];
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw _violation(key, 'DateTime', value);
  }

  Map<String, Object?> object(String key) {
    final value = optionalObject(key);
    if (value == null) throw _violation(key, 'Map', value);
    return value;
  }

  Map<String, Object?>? optionalObject(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is Map<String, Object?>) return value;
    if (value is Map) {
      return value.map((field, item) => MapEntry('$field', item));
    }
    throw _violation(key, 'Map', value);
  }

  List<Map<String, Object?>> objects(String key) {
    final value = map[key];
    if (value is! List) throw _violation(key, 'List', value);
    return <Map<String, Object?>>[
      for (final item in value)
        if (item is Map<String, Object?>)
          item
        else if (item is Map)
          item.map((field, entry) => MapEntry('$field', entry))
        else
          throw _violation(key, 'List<Map>', item),
    ];
  }

  LanguageCode languageCode(String key) =>
      _languageCode(string(key), '$path/$key');

  Never _violation(String key, String expected, Object? actual) =>
      throw _boundary('$path/$key', expected, actual);
}

Never _boundary(String path, String expected, Object? actual) =>
    throw AppFailure.unexpected(
      message:
          'Boundary decode failed at $path: expected $expected, '
          'got ${actual.runtimeType}',
      code: 'vendure.boundary',
    );

LanguageCode _languageCode(String raw, String path) {
  try {
    return LanguageCode.fromWire(raw);
  } on ArgumentError {
    throw _boundary(path, 'LanguageCode', raw);
  }
}
