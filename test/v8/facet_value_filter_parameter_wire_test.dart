// FacetValueFilterParameter wire round-trip: the null-safe toWire/fromWire
// pair must round-trip a filter with nested and/or lists and null optionals
// without throwing — the 8.0.0-dev.63 null-unsafe regression (fixed by PR #65,
// published in 8.0.0-dev.64).
import 'package:test/test.dart';
import 'package:vendure/src/domain/entities/types/facet_value_filter_parameter.dart';

/// Deep equality for the wire maps/lists (Dart's Map == is identity).
bool _deepEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.keys.length != b.keys.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key)) return false;
      if (!_deepEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

void main() {
  group('FacetValueFilterParameter wire round-trip', () {
    test('null and/or and null optionals encode and re-decode cleanly', () {
      final original = FacetValueFilterParameter.fromTrusted();
      final wire = original.toWire();
      final back = FacetValueFilterParameter.fromWire(wire).getOrThrow();
      expect(_deepEquals(back.toWire(), wire), isTrue);
    });

    test('nested and/or lists round-trip, including null optionals', () {
      final original = FacetValueFilterParameter.fromTrusted(
        and: [
          FacetValueFilterParameter.fromTrusted(
            and: [FacetValueFilterParameter.fromTrusted()],
            or: [FacetValueFilterParameter.fromTrusted()],
          ),
          FacetValueFilterParameter.fromTrusted(),
        ],
        or: [
          FacetValueFilterParameter.fromTrusted(
            and: [FacetValueFilterParameter.fromTrusted()],
          ),
        ],
      );
      final wire = original.toWire();
      final back = FacetValueFilterParameter.fromWire(wire).getOrThrow();
      expect(_deepEquals(back.toWire(), wire), isTrue);
    });
  });
}
