// Pins the admin selection set and the decoded shape behind it: a field
// dropped from a selection does not fail to compile, the generated entity
// simply loses it, so both the document text and the decoded entity are
// asserted here.
import 'package:test/test.dart';
import 'package:vendure/src/domain/entities/operations/get_all_url_endpoints_operation.dart';
import 'package:vendure/src/v8/commerce/vendure_commerce_documents.dart';

/// The `{ … }` block that [opener] starts, braces balanced.
String _block(String source, String opener) {
  final start = source.indexOf(opener);
  expect(start, isNonNegative, reason: '$opener is selected');
  var depth = 0;
  for (var i = start + opener.length - 1; i < source.length; i++) {
    switch (source[i]) {
      case '{':
        depth++;
      case '}':
        depth--;
        if (depth == 0) return source.substring(start, i + 1);
    }
  }
  fail('$opener is not closed');
}

/// The names selected directly in [block], with every nested selection set and
/// fragment-condition line removed first, so a field nested in another type
/// cannot satisfy an assertion about this one.
Set<String> _directSelections(String block) {
  var flat = block.substring(block.indexOf('{') + 1, block.length - 1);
  while (flat.contains('{')) {
    flat = flat.replaceAll(RegExp(r'\{[^{}]*\}'), '');
  }
  return RegExp(
    r'^\s*([A-Za-z_][A-Za-z0-9_]*)',
    multiLine: true,
  ).allMatches(flat).map((match) => match.group(1)!).toSet();
}

void main() {
  test('the endpoint fragment selects every v7 field', () {
    final fragment = _block(
      urlEndpointFragment,
      'fragment UrlEndpoint on UrlEndpoint {',
    );
    expect(
      _directSelections(fragment),
      containsAll(<String>[
        'id',
        'name',
        'urlPattern',
        'pathPatterns',
        'version',
        'channel',
        'parsers',
        'requestType',
        'responseType',
        'payloadType',
        'timeout',
        'template',
        'urlCleaner',
        'pageType',
        'priority',
        'patternType',
        'spaceEncoding',
        'isParsedOnClient',
        'requiresHtml',
        'clientType',
        'userAgent',
        'body',
        'headers',
        'cookies',
        'countryCode',
        'channelSlug',
        'channels',
        'createdAt',
        'updatedAt',
      ]),
    );

    final template = _block(fragment, 'template {');
    expect(
      _directSelections(template),
      containsAll(<String>['id', 'type', 'channelConfig']),
    );
    expect(
      _directSelections(_block(template, '... on ProductUrlTemplate {')),
      containsAll(<String>[
        'skuRegex',
        'slugRegex',
        'productIdRegex',
        'identifierRegex',
        'categorySlugRegex',
      ]),
    );
    expect(
      _directSelections(_block(template, 'channelConfig {')),
      containsAll(<String>['id', 'website', 'displayName']),
    );
  });

  test('the template decodes the ProductUrlTemplate fields', () {
    final template = GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromWire(
      <String, Object?>{
        'id': 'template-1',
        'type': 'product',
        'channelConfig': <String, Object?>{
          'id': 'config-1',
          'website': 'eu',
          'displayName': 'EU',
        },
        'skuRegex': r'^sku-(.+)$',
        'slugRegex': r'^slug-(.+)$',
        'productIdRegex': r'^product-(.+)$',
        'identifierRegex': r'^identifier-(.+)$',
        'categorySlugRegex': r'^category-(.+)$',
      },
    ).getOrThrow();

    expect(template.skuRegex, r'^sku-(.+)$');
    expect(template.slugRegex, r'^slug-(.+)$');
    expect(template.productIdRegex, r'^product-(.+)$');
    expect(template.identifierRegex, r'^identifier-(.+)$');
    expect(template.categorySlugRegex, r'^category-(.+)$');
    expect(template.channelConfig?.website, 'eu');
  });

  test('the channel list document asks for the channels root field', () {
    final channels = _block(getChannelListQuery, 'channels {');
    expect(
      _directSelections(channels),
      containsAll(<String>['items', 'totalItems']),
    );
    expect(
      _directSelections(_block(channels, 'items {')),
      containsAll(<String>['id', 'code', 'token', 'defaultLanguageCode']),
    );
  });

  test('every admin document carries the fragment it decodes with', () {
    for (final document in <String>[
      getAllUrlEndpointsQuery,
      getUrlEndpointQuery,
      updateUrlEndpointMutation,
    ]) {
      expect(document, contains('fragment UrlEndpoint on UrlEndpoint'));
    }
  });
}
