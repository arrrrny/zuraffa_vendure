// Pins the selection the live Channel decode depends on: Channel's zones are
// decoded through Zone.fromWire, whose non-nullable `members` list must be
// selected (with every Region field Region.fromWire requires), or the whole
// activeChannel operation fails at the boundary.
import 'package:test/test.dart';
import 'package:vendure/src/v8/commerce/vendure_commerce_documents.dart';

void main() {
  test('the channel document fully selects the zones it decodes', () {
    for (final zone in <String>['defaultTaxZone', 'defaultShippingZone']) {
      final start = channelFragment.indexOf(zone);
      expect(start, isNonNegative, reason: '$zone is selected');
      final selection = channelFragment.substring(start);
      for (final field in <String>[
        'id',
        'name',
        'createdAt',
        'updatedAt',
        'members',
      ]) {
        expect(
          selection,
          contains(field),
          reason: '$zone/$field is required by Zone.fromWire',
        );
      }
    }
    expect(channelFragment, contains('fragment Region on Region'));
    for (final field in <String>[
      'code',
      'type',
      'enabled',
      'languageCode',
      'translations',
    ]) {
      expect(
        channelFragment,
        contains(field),
        reason: 'Region.$field is required by Region.fromWire',
      );
    }
  });
}
