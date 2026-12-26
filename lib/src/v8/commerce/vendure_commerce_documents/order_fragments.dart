// Order fragments (order/lines/fulfilment/refund/payment/promotion/shipping) — part of the vendure_commerce_documents library.
part of '../vendure_commerce_documents.dart';

const String fulfillmentFragment = r'''
fragment Fulfillment on Fulfillment {
  __typename
  id
  lines {
    fulfillmentId
    orderLineId
    quantity
  }
  state
  method
  trackingCode

}

''';
const String historyFragment = r'''
fragment HistoryEntryList on HistoryEntryList {
  __typename
  items {
    ...HistoryEntry
  }
  totalItems
}

fragment HistoryEntry on HistoryEntry {
  __typename
  id
  createdAt
  updatedAt
  type
  data
}

''';
const String orderAddressFragment = r'''
fragment OrderAddress on OrderAddress {
  __typename
  fullName
  company
  streetLine1
  streetLine2
  city
  province
  postalCode
  country
  countryCode
  phoneNumber

}

''';
const String assetFragment = r'''
fragment Asset on Asset {
  __typename
  createdAt
  updatedAt
  id
  name
  type
  fileSize
  mimeType
  width
  height
  source
  preview
  focalPoint {
    x
    y
  }
  tags {
    id
    value
    createdAt
    updatedAt
  }

}

''';
const String fulfillmentLineFragment = r'''
fragment FulfillmentLine on FulfillmentLine {
  __typename
  orderLineId
  quantity
  fulfillmentId
  fulfillment{
    state
    method
    trackingCode
  }
}

''';
const String facetValueFragment = r'''
fragment FacetValue on FacetValue {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  facet{
    id
    createdAt
    updatedAt
    languageCode
    code
    name
  }
  facetId
  name
  code
  translations {
    id
    languageCode
    name
    createdAt
    updatedAt
  }

}

''';
const String orderLineProductVariantFragment =
    productOptionFragment +
    facetValueFragment +
    taxRateFragment +
    r'''
fragment OrderLineProductVariant on ProductVariant {
  __typename
  id
  createdAt
  updatedAt
  product {
    id
  }
  featuredAsset {
    ...Asset
  }
  assets {
    ...Asset
  }
  facetValues {
    ...FacetValue
  }

  options{
    ...ProductOption
  }
  productId
  languageCode
  sku
  name
  price
  currencyCode
  priceWithTax
  stockLevel
  taxRateApplied {
    ...TaxRate
  }
  taxCategory {
    createdAt
    updatedAt
    id
    name
    isDefault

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
const String orderLineFragment =
    assetFragment +
    orderLineProductVariantFragment +
    fulfillmentLineFragment +
    r'''
fragment OrderLine on OrderLine {
  __typename
  id
  createdAt
  updatedAt
  productVariant {
    ...OrderLineProductVariant
  }
  featuredAsset {
    ...Asset
  }
  unitPrice
  unitPriceWithTax
  unitPriceChangeSinceAdded
  unitPriceWithTaxChangeSinceAdded
  discountedUnitPrice
  discountedUnitPriceWithTax
  proratedUnitPrice
  proratedUnitPriceWithTax
  quantity
  orderPlacedQuantity
  taxRate
  linePrice
  linePriceWithTax
  discountedLinePrice
  discountedLinePriceWithTax
  proratedLinePrice
  proratedLinePriceWithTax
  lineTax
  discounts {
    ...Discount
  }
  taxLines {
    description
    taxRate
  }
  fulfillmentLines {
    ...FulfillmentLine
  }

}

''';
const String refundFragment = r'''
fragment Refund on Refund {
  __typename
  createdAt
  updatedAt
  id
  items
  shipping
  adjustment
  total
  method
  state
  transactionId
  reason
  lines {
    orderLineId
    quantity
    refundId
  }
  paymentId
  metadata

}

''';
const String paymentFragment =
    refundFragment +
    r'''
fragment Payment on Payment {
  __typename
  createdAt
  updatedAt
  id
  method
  amount
  state
  transactionId
  errorMessage
  metadata
  refunds{
    ...Refund
  }

}

''';
const String promotionFragment = r'''
fragment Promotion on Promotion {
  __typename
  id
  createdAt
  updatedAt
  startsAt
  endsAt
  couponCode
  perCustomerUsageLimit
  usageLimit
  name
  description
  enabled
  conditions {
    code
    args{
      name
      value
    }
  }
  actions {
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
    description
  }

}

''';
const String discountFragment = r'''
fragment Discount on Discount {
  __typename
  adjustmentSource
  type
  description
  amount
  amountWithTax
}

''';
const String shippingMethodFragment = r'''
fragment ShippingMethod on ShippingMethod {
  __typename
  id
  createdAt
  updatedAt
  languageCode
  code
  name
  description
  fulfillmentHandlerCode
  checker {
    code
    args{
      name
      value
    }
  }
  calculator {
    code
    args{
      name
      value
    }
  }
  translations {
    id
    languageCode
    name
    description
    createdAt
    updatedAt
  }

}

''';
const String shippingLineFragment =
    discountFragment +
    shippingMethodFragment +
    r'''
fragment ShippingLine on ShippingLine {
  __typename
  id
  price
  priceWithTax
  discountedPrice
  discountedPriceWithTax
  discounts{
    ...Discount
  }
  shippingMethod {
    ...ShippingMethod
  }

}

''';
const String surchargeFragment = r'''
fragment Surcharge on Surcharge {
  __typename
    id
    description
    sku
    taxLines{
      description
      taxRate
    }
    price
    priceWithTax
    taxRate
    
}

''';
const String orderFragment =
    promotionFragment +
    paymentFragment +
    fulfillmentFragment +
    shippingLineFragment +
    orderAddressFragment +
    surchargeFragment +
    orderLineFragment +
    historyFragment +
    r'''
fragment Order on Order {
  __typename
  id
  type
  orderPlacedAt
  code
  state
  active
  createdAt
  updatedAt

  shippingAddress {
    ...OrderAddress
  }
  billingAddress {
    ...OrderAddress
  }
  lines {
    ...OrderLine
  }
  surcharges {
    ...Surcharge
  }
  discounts {
    ...Discount
  }
  couponCodes
  promotions {
    ...Promotion
  }
  payments {
    ...Payment
  }
  fulfillments {
    ...Fulfillment
  }
  history {
    ...HistoryEntryList
  }
  totalQuantity
  subTotal
  subTotalWithTax
  currencyCode
  shippingLines {
    ...ShippingLine
  }
  shipping
  shippingWithTax
  total
  totalWithTax
  taxSummary {
    description
    taxRate
    taxBase
    taxTotal
  }

}

''';
