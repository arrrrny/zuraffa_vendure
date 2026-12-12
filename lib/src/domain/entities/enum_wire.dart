/// Decodes an enum from either its Vendure GraphQL wire value (`@JsonValue`,
/// e.g. `USD`) or its Dart name (`usd`).
///
/// zorphy 3 encodes enums by [Enum.name], while the Vendure schema and the
/// hand-written union codecs use the SCREAMING_SNAKE wire values. Accepting
/// both keeps a payload readable on either side of that mismatch until the
/// enum wire is unified (arrrrny/zorphy#1021).
E? lenientEnumDecodeNullable<E extends Enum>(
  Map<E, String> wireValues,
  Object? value,
) {
  if (value == null) return null;
  for (final entry in wireValues.entries) {
    if (entry.value == value || entry.key.name == value) return entry.key;
  }
  throw ArgumentError.value(
    value,
    'value',
    'not one of ${wireValues.values.join(', ')} or an enum name',
  );
}
