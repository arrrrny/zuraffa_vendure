// Pins the admin documents to the fields the v7 playground read: a field
// dropped from the selection is a compile-time failure at the generated
// boundary, never a runtime "400 on every server".
import 'package:test/test.dart';
import 'package:vendure/src/v8/commerce/vendure_commerce_documents.dart';

void main() {
  test('the endpoint fragment selects every v7 field', () {
    for (final field in <String>[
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
    ]) {
      expect(
        urlEndpointFragment,
        contains(field),
        reason: '$field is selected',
      );
    }
    expect(urlEndpointFragment, contains('... on ProductUrlTemplate'));
    expect(urlEndpointFragment, contains('channelConfig'));
    expect(urlEndpointFragment, contains('skuRegex'));
  });

  test('the channel list document asks for the channels root field', () {
    expect(getChannelListQuery, contains('channels {'));
    expect(getChannelListQuery, contains('token'));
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
