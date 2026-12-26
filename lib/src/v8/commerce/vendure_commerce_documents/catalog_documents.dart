// Catalog documents (product/collection/facet/search) — part of the vendure_commerce_documents library.
part of '../vendure_commerce_documents.dart';

const String productOptionFragment = r'''
fragment ProductOption on ProductOption {
  __typename
  createdAt
  updatedAt
  id
  languageCode
  code
  name
  groupId
  group {
    id
    name
    code
  }
  translations {
    id
    languageCode
    name
    createdAt
    updatedAt
  }

}

''';
const String taxRateFragment = r'''
fragment TaxRate on TaxRate {
  __typename
  id
  name
  enabled
  value
  category {
    id
    name
    isDefault
  }
  zone {
    id
    name
  }
  customerGroup {
    id
    name
  }

}

''';
const String collectionFragment =
    assetFragment +
    r'''
fragment Collection on Collection {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  name
  slug
  breadcrumbs {
    id
    name
    slug
  }
  position
  description
  featuredAsset {
    ...Asset
  }
  assets {
    ...Asset
  }
  
  parentId
  
  filters {
    code
    args{
      name
      value
    }
  }
  translations {
    createdAt
    updatedAt
    id
    languageCode
    name
    slug
    description
  }

}

''';
const String getCollectionsQuery =
    collectionFragment +
    r'''
    query GetCollections($options: CollectionListOptions) {
      collections(options:$options) {
        items{
            ...Collection
        }
        totalItems
      }
    }
''';
const String facetFragment =
    facetValueFragment +
    r'''
    fragment Facet on Facet {
      __typename
      id
      createdAt
      updatedAt
      languageCode
      code
      name
      values {
        ...FacetValue
      }
      valueList{
        items{
        ...FacetValue
        }
        totalItems
      }
      translations {
        id
        languageCode
        name
        createdAt
        updatedAt
      }

}

''';
const String getFacetQuery =
    facetFragment +
    r'''
  query getFacet($id: ID!) {
        facet(id: $id) {
            ...Facet
        }
    }
    ''';
const String getFacetsQuery =
    facetFragment +
    r'''
query getFacets($options: FacetListOptions) {
  facets(options: $options) {
    items {
      ...Facet
    }
    totalItems
  }
}
''';
const String productOptionGroupFragment = r'''
fragment ProductOptionGroup on ProductOptionGroup {
  __typename
  id
  createdAt
  updatedAt
  options{
    ...ProductOption
  }
  languageCode
  code
  name
  translations {
    id
    languageCode
    name
    createdAt
    updatedAt
  }

}

''';
const String taxCategoryFragment = r'''
fragment TaxCategory on TaxCategory {
  __typename
  id
  createdAt
  updatedAt
  name
  isDefault

}

''';
const String productVariantFragment =
    productOptionFragment +
    facetValueFragment +
    assetFragment +
    taxCategoryFragment +
    r'''
fragment ProductVariant on ProductVariant {
  __typename
  assets {
    ...Asset
  }
  createdAt
  currencyCode
  id
  product {
    id
  }
  productId
  updatedAt
  languageCode
  sku
  name
  featuredAsset {
    ...Asset
  }
  price
  currencyCode
  priceWithTax
  stockLevel
  taxCategory {
    ...TaxCategory
  }
  options {
    ...ProductOption
  }
  facetValues {
    ...FacetValue
  }
  translations {
    createdAt
    id
    languageCode
    name
    updatedAt
  }

}

''';
const String productFragment =
    productVariantFragment +
    productOptionGroupFragment +
    r'''
fragment Product on Product {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  name
  slug
  description
  enabled
  featuredAsset {
    ...Asset
  }
  assets {
    ...Asset
  }
  variants {
    ...ProductVariant
  }
  variantList {
  totalItems
    items{
      ...ProductVariant
    }
  }
  optionGroups {
    ...ProductOptionGroup
  }
  facetValues {
    ...FacetValue
  }
  translations {
    createdAt
    updatedAt
    id
    languageCode
    name
    slug
    description
  }

}

''';
const String getProductByIdQuery =
    productFragment +
    r'''
query getProductById($id: ID!) {
  product(id: $id) {
    ...Product
  }
}
''';
const String getProductBySlugQuery =
    productFragment +
    r'''
query getProductBySlug($slug: String!) {
  product(slug: $slug) {
    ...Product
  }
}
''';
const String getProductsQuery =
    productFragment +
    r'''
query GetProducts($options: ProductListOptions) {
  products(options: $options) {
    items {
    ...Product
    }
    totalItems
  }
}
''';
const String searchResultFragment = r'''
    fragment SearchResult on SearchResult{
        sku
        slug
        productId
        productName
        productAsset{
            id
            preview
            focalPoint{
                x
                y
            }
        }
        productVariantId
        productVariantName
        productVariantAsset{
            id
            preview
            focalPoint{
                x
                y
            }
        }
        price {
          __typename
          ... on PriceRange {
            min
            max
          }
          ... on SinglePrice {
            value
          }
        }
        priceWithTax {
          __typename
          ... on PriceRange {
            min
            max
          }
          ... on SinglePrice {
            value
          }
        }
        currencyCode
        description
        facetIds
        facetValueIds
        collectionIds
        score
        inStock
    }
    ''';
const String searchCatalogQuery =
    collectionFragment +
    searchResultFragment +
    facetValueFragment +
    r'''
query SearchCatalog($input: SearchInput!) {
  search(input: $input) {
    items {
        ...SearchResult
    }
    totalItems
    facetValues {
      facetValue {
        ...FacetValue
      }
      count
    }
    collections {
      collection{
        ...Collection
      }
      count
    }
  }
}
''';
const String productSummaryFragment = r'''
fragment ProductSummary on Product {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  name
  slug
  description
  enabled
  variantList {
    totalItems
  }
}

''';
const String getProductsSummaryQuery =
    productSummaryFragment +
    r'''
query GetProductsSummary($options: ProductListOptions) {
  products(options: $options) {
    items {
      ...ProductSummary
    }
    totalItems
  }
}
''';
const String collectionSummaryFragment = r'''
fragment CollectionSummary on Collection {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  name
  slug
  description
  position
  parentId
  breadcrumbs {
    id
    name
    slug
  }
  translations {
    createdAt
    updatedAt
    id
    languageCode
    name
    slug
    description
  }
}

''';
const String getCollectionsSummaryQuery =
    collectionSummaryFragment +
    r'''
query GetCollectionsSummary($options: CollectionListOptions) {
  collections(options: $options) {
    items {
      ...CollectionSummary
    }
    totalItems
  }
}
''';
const String facetSummaryFragment = r'''
fragment FacetSummary on Facet {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  code
  name
  translations {
    id
    languageCode
    name
    createdAt
    updatedAt
  }
}

''';
const String getFacetsSummaryQuery =
    facetSummaryFragment +
    r'''
query GetFacetsSummary($options: FacetListOptions) {
  facets(options: $options) {
    items {
      ...FacetSummary
    }
    totalItems
  }
}
''';
