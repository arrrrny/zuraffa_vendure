/// Exact bridges between Vendure's `Money` scalar and `ZfaMoney`.
///
/// Vendure's `Money` is an integer count of the currency's **minor unit**
/// (cents for USD, yen for JPY, fils for KWD, …) with no currency attached;
/// the generated entity vocabulary maps it to `double` because that is the
/// bare numeric wire type. These helpers keep the integer semantics at the
/// boundary: the ISO-4217 exponent is never applied as a multiplier, so a
/// 0-decimal (`JPY`) or 3-decimal (`KWD`) amount is not silently mis-scaled by
/// the 2-decimal default.
library;

import 'package:zuraffa_core/zuraffa_core.dart';

/// Converts Vendure's minor-unit `Money` number to an exact [ZfaMoney].
///
/// [rawMinorUnits] must be a whole number of minor units: a fractional or
/// non-finite value is an [ArgumentError] instead of a silently truncated
/// amount (Vendure never sends a fraction of a minor unit). [currencyCode] is
/// trimmed and upper-cased, and the amount is kept exactly as received for
/// every ISO-4217 exponent (0 for `JPY`, 2 for `USD`, 3 for `KWD`, 4 for
/// `CLF`).
ZfaMoney vendureMoneyToZfaMoney(num rawMinorUnits, String currencyCode) {
  final code = currencyCode.trim().toUpperCase();
  if (code.isEmpty) {
    throw ArgumentError.value(
      currencyCode,
      'currencyCode',
      'must not be empty',
    );
  }
  final int minorUnits;
  if (rawMinorUnits is int) {
    minorUnits = rawMinorUnits;
  } else if (rawMinorUnits is double &&
      rawMinorUnits.isFinite &&
      rawMinorUnits == rawMinorUnits.truncateToDouble()) {
    minorUnits = rawMinorUnits.toInt();
  } else {
    throw ArgumentError.value(
      rawMinorUnits,
      'rawMinorUnits',
      'Vendure Money is a whole number of minor units',
    );
  }
  return ZfaMoney(amountMinor: minorUnits, currencyCode: code);
}

/// Converts exact money back to Vendure's integer minor-unit `Money`.
///
/// The generated `Money` fields are typed `double`; a caller assigning this
/// into one converts deliberately with `.toDouble()`, which is the only place
/// the exact integer becomes a floating-point number.
int zfaMoneyToVendureMinor(ZfaMoney money) => money.amountMinor;
