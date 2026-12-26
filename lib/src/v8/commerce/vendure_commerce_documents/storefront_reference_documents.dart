// Storefront reference documents (channel/country/region/address/url endpoint/shipping methods) — part of the vendure_commerce_documents library.
part of '../vendure_commerce_documents.dart';

const String countryFragment = r'''
fragment Country on Country {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  code
  type
  name
  enabled
  parent {
    id
    code
  }
  parentId
  translations {
    id
    languageCode
    name
    createdAt
    updatedAt
  }

}

''';
const String addressFragment =
    countryFragment +
    r'''
fragment Address on Address {
  __typename
  id
  createdAt
  updatedAt
  fullName
  company
  streetLine1
  streetLine2
  city
  province
  postalCode
  country {
    ...Country
  }
  phoneNumber
  defaultShippingAddress
  defaultBillingAddress

}

''';
const String regionFragment = r'''
fragment Region on Region {
  __typename
  id
  name
  code
  type
  enabled
  languageCode
  createdAt
  updatedAt
  parentId
  translations {
    id
    languageCode
    name
    createdAt
    updatedAt
  }
}

''';
const String channelFragment =
    regionFragment +
    r'''
fragment Channel on Channel {
  __typename
  id
  createdAt
  updatedAt
  code
  token
  currencyCode
  defaultTaxZone {
    id
    name
    createdAt
    updatedAt
    members {
      ...Region
    }
  }
  defaultShippingZone {
    id
    name
    createdAt
    updatedAt
    members {
      ...Region
    }
  }
  defaultLanguageCode
  availableLanguageCodes
  defaultCurrencyCode
  availableCurrencyCodes
  trackInventory
  outOfStockThreshold
  pricesIncludeTax
  seller {
    id
    createdAt
    updatedAt
    name
  }

}

''';
const String getActiveChannelQuery =
    channelFragment +
    r'''
query GetActiveChannel {
  activeChannel {
    ...Channel
  }
}
''';
const String getAvailableCountriesQuery =
    countryFragment +
    r'''
query getAvailableCountries {
  availableCountries {
    ...Country
  }
}
''';
const String getShippingMethodsQuery = r'''
query GetShippingMethods {
  eligibleShippingMethods {
    id
    price 
    priceWithTax
    code
    name
    description
    metadata
  }
}
''';
const String urlEndpointFragment = r'''
fragment UrlEndpoint on UrlEndpoint {
  id
  name
  urlPattern
  pathPatterns
  version
  channel
  priority
  patternType
  spaceEncoding
  parameterMappings
  additionalParams
  queryFormat
  maxQueryLength
  isParsedOnClient
  requiresHtml
  pageType
  useSparkUrlForParsing
  forceRefresh
  clientType
  userAgent
  globalSlots
  body
  headers
  cookies
  requestType
  responseType
  timeout
  payloadType
  urlCleaner {
    cleanerName
    whitelistParams
    blacklistParams
    appendParams
  }
  countryCode
  channelSlug
  channels {
    id
    code
  }
  parsers {
    id
    type
    parents
    selectors
    cleanerName
    multiple
    isPrivate
    unwrapOutput
    hideFields
    parserOptions
    transformationOptions
    filteringOptions
    isRequired
    range {
      start
      end
      limit
    }
    cleaningOptions {
      type
      divideBy
      multiplyBy
      rejectZero
      rejectPrefix
      rejectContains
      mapKeyValue
      extractFields
      mapKeyField
      mapValueField
      matchUrlParam
      multiple
      nth
      cleanerName
    }
  }
  template {
    id
    type
    ... on ProductUrlTemplate {
      skuRegex
      slugRegex
      productIdRegex
      identifierRegex
      categorySlugRegex
    }
    channelConfig {
      id
      website
      displayName
    }
  }
  createdAt
  updatedAt
}
''';
const String getChannelListQuery = r'''
query GetChannelList {
  channels {
    items {
      id
      code
      token
      defaultLanguageCode
      availableLanguageCodes
      defaultCurrencyCode
      availableCurrencyCodes
      pricesIncludeTax
      defaultTaxZone {
        id
        name
      }
      defaultShippingZone {
        id
        name
      }
      seller {
        id
        name
      }
    }
    totalItems
  }
}
''';
const String getAllUrlEndpointsQuery =
    urlEndpointFragment +
    r'''
query GetAllUrlEndpoints {
  getAllUrlEndpoints {
    ...UrlEndpoint
  }
}
''';
const String getUrlEndpointQuery =
    urlEndpointFragment +
    r'''
query GetUrlEndpoint($id: ID!) {
  getUrlEndpoint(id: $id) {
    ...UrlEndpoint
  }
}
''';
const String updateUrlEndpointMutation =
    urlEndpointFragment +
    r'''
mutation UpdateUrlEndpoint($id: ID!, $input: UpdateUrlEndpointInput!) {
  updateUrlEndpoint(id: $id, input: $input) {
    ...UrlEndpoint
  }
}
''';
