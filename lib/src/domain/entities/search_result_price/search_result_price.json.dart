// Checked-in codec - hand-maintained: json_serializable is no longer wired
// into this package (zorphy v3 owns the colocated .g.dart extension), so this
// file cannot be regenerated; edit it together with the union class it serves.

part of 'search_result_price.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceRange _$PriceRangeFromJson(Map<String, dynamic> json) => PriceRange(
  max: (json['max'] as num?)?.toDouble(),
  min: (json['min'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PriceRangeToJson(PriceRange instance) =>
    <String, dynamic>{'max': ?instance.max, 'min': ?instance.min};

SinglePrice _$SinglePriceFromJson(Map<String, dynamic> json) =>
    SinglePrice(value: (json['value'] as num?)?.toDouble());

Map<String, dynamic> _$SinglePriceToJson(SinglePrice instance) =>
    <String, dynamic>{'value': ?instance.value};
