// GraphQL documents the commerce operation catalog executes.
//
// Flattened from the pre-#29 generated operation tree: the commerce layer
// owns its documents, so a v8 consumer imports nothing from the removed
// legacy datasource tree. Kept as const strings so a document composes by
// concatenation exactly as the generated originals did.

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

const String addItemToOrderMutation =
    orderFragment +
    r'''
mutation AddItemToOrder($productVariantId: ID!, $quantity: Int!) {
  addItemToOrder(productVariantId: $productVariantId, quantity: $quantity) {
    ... on Order {
      ...Order
    }
    ... on InsufficientStockError {
      __typename
      quantityAvailable
      order {
        ...Order
      }
      errorCode
      message
    }
    ... on NegativeQuantityError {
      __typename
      errorCode
      message
    }
    ... on OrderLimitError {
    __typename
      errorCode
      message
      maxItems
    }
    ... on OrderModificationError {
    __typename
      errorCode
      message
    }
  }
}
''';

const String addPaymentToOrderMutation =
    orderFragment +
    r'''
mutation AddPaymentToOrder($input: PaymentInput!) {
  addPaymentToOrder(input: $input) {
    ... on Order {
        ...Order
    }
    ... on OrderPaymentStateError {
      errorCode
      message
    }
    ... on IneligiblePaymentMethodError {
      eligibilityCheckerMessage
      errorCode
      message
    }
    ... on PaymentDeclinedError {
      message
      paymentErrorMessage
      errorCode
    }
    ... on PaymentFailedError {
      message
      paymentErrorMessage
      errorCode
    }
    ... on OrderStateTransitionError {
      errorCode
      message
      transitionError
      fromState
      toState
    }
    ... on NoActiveOrderError {
      errorCode
      message
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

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

const String adjustOrderLineMutation =
    orderFragment +
    r'''
mutation AdjustOrderLine($orderLineId: ID!, $quantity: Int!) {
  adjustOrderLine(orderLineId: $orderLineId, quantity: $quantity) {
    ... on Order {
        ...Order
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String applyCouponCodeMutation =
    orderFragment +
    r'''
mutation ApplyCouponCode($couponCode: String!) {
  applyCouponCode(couponCode: $couponCode) {
    ... on Order {
        ...Order
    }

    ... on CouponCodeExpiredError {
      errorCode
      message
      couponCode
    }

    ... on CouponCodeInvalidError {
      errorCode
      message
      couponCode
    }

    ... on CouponCodeLimitError {
      errorCode
      message
      limit
      couponCode
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String authenticateMutation = r'''
      mutation Authenticate($username: String!, $password: String!) {
        authenticate(input: {
          native: {
            username: $username,
            password: $password
          }
        }) {
          __typename
          ... on CurrentUser {
            id
            identifier
            channels {
              id
              token
              code
            }
          }
          ... on ErrorResult {
            message
            errorCode
          }
        }
      }
    ''';

const String createCustomerAddressMutation =
    addressFragment +
    r'''
mutation CreateCustomerAddress($input: CreateAddressInput!) {
  createCustomerAddress(input: $input) {
    ...Address
    }
}
''';

const String deleteCustomerAddressMutation = r'''
mutation DeleteCustomerAddress($id: ID!) {
  deleteCustomerAddress(id: $id) {
    ... on Success {
      success
    }
  }
}
''';

// Region.parent is a recursive interface selection and is deliberately
// omitted; parentId (a scalar) carries the hierarchy without recursion.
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

const String customerFragment = r'''
fragment Customer on Customer {
  __typename
  id
  createdAt
  updatedAt
  title
  firstName
  lastName
  phoneNumber
  emailAddress
}
''';

const String getActiveCustomerQuery =
    customerFragment +
    r'''
query GetActiveCustomer {
  activeCustomer {
    ...Customer
  }
}
''';

const String getActiveOrderQuery =
    orderFragment +
    r'''
query GetActiveOrder {
  activeOrder {
    ...Order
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

const String getCurrentUserQuery = r'''
query getCurrentUser {
  me {
    id
    identifier
    channels {
      id
      token
      code
    }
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

const String getNextOrderStatesQuery = r'''
query GetNextOrderStates {
  nextOrderStates
}
''';

const String getOrderByCodeQuery =
    orderFragment +
    r'''
query GetOrderByCode($code: String!) {
  orderByCode(code: $code) {
    ...Order
  }
}
''';

const String getPaymentMethodsQuery = r'''
query GetPaymentMethods {
  eligiblePaymentMethods {
    id
    code
    name
    description
    isEligible
    eligibilityMessage
    customFields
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

const String loginMutation = r'''
mutation Login($username: String!, $password: String!, $rememberMe: Boolean) {
  login(username: $username, password: $password, rememberMe: $rememberMe) {
    ... on CurrentUser {
      id
      identifier
      channels {
        id
        token
        code
      }
    }
    ... on InvalidCredentialsError {
      errorCode
      message
    }
    ... on NotVerifiedError {
      errorCode
      message
    }

    ... on NativeAuthStrategyError {
      errorCode
      message
    }
  }
}
''';

const String logoutMutation = r'''
mutation Logout {
  logout{
    success
  }
}
''';

const String refreshCustomerVerificationMutation = r'''
mutation RefreshCustomerVerification($emailAddress: String!) {
  refreshCustomerVerification(emailAddress: $emailAddress) {
    ... on Success {
      success
    }
    ... on NativeAuthStrategyError {
      errorCode
      message
    }
  }
}
''';

const String registerCustomerAccountMutation = r'''
mutation RegisterCustomerAccount($input: RegisterCustomerInput!) {
  registerCustomerAccount(input: $input) {
    ... on Success {
      success
    }
    ... on MissingPasswordError {
      errorCode
      message
    }

    ... on PasswordValidationError {
      errorCode
      message
      validationErrorMessage
    }

    ... on NativeAuthStrategyError {
      errorCode
      message
    }
  }
}
''';

const String removeAllOrderLinesMutation =
    orderFragment +
    r'''
mutation RemoveAllOrderLines {
  removeAllOrderLines {
    ... on Order {
        ...Order
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String removeCouponCodeMutation =
    orderFragment +
    r'''
    mutation RemoveCouponCode($couponCode: String!) {
        removeCouponCode(couponCode: $couponCode) {
            ...Order
        }
    }
    ''';

const String removeOrderLineMutation =
    orderFragment +
    r'''
mutation RemoveOrderLine($orderLineId: ID!) {
  removeOrderLine(orderLineId: $orderLineId) {
    ... on Order {
        ...Order
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String requestPasswordResetMutation = r'''
mutation RequestPasswordReset($emailAddress: String!) {
  requestPasswordReset(emailAddress: $emailAddress) {
    ... on Success {
      success
    }

    ... on NativeAuthStrategyError {
      errorCode
      message
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String requestUpdateCustomerEmailAddressMutation = r'''
mutation RequestUpdateCustomerEmailAddress($password: String!, $newEmailAddress: String!) {
  requestUpdateCustomerEmailAddress(password: $password, newEmailAddress: $newEmailAddress) {
    ... on Success {
      success
    }

    ... on InvalidCredentialsError{
        errorCode
        message
        authenticationError
    }

    ... on EmailAddressConflictError {
      errorCode
      message
    }

    ...on NativeAuthStrategyError {
        errorCode
        message
    }

    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String resetPasswordMutation = r'''
mutation ResetPassword($token: String!, $password: String!) {
  resetPassword(token: $token, password: $password) {
    ...on CurrentUser {
      id
      identifier
      channels {
        id
        token
        code
      }
    }

    ... on PasswordResetTokenInvalidError {
      errorCode
      message
    }

    ... on PasswordResetTokenExpiredError {
      errorCode
      message
    }

    ...on PasswordValidationFailedError {
      errorCode
      message
      validationErrorMessage
    }

    ...on NativeAuthStrategyError {
      errorCode
      message
    }

    ...on NotVerifiedError {
      errorCode
      message
    }

    ...on ErrorResult {
      errorCode
      message
    }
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

const String setCustomerForOrderMutation =
    orderFragment +
    r'''
mutation SetCustomerForOrder($input: CreateCustomerInput!) {
  setCustomerForOrder(input: $input) {
    ... on Order{
        ...Order
    }
    ... on SetCustomerForOrderResult {
      ... on AlreadyLoggedInError {
        errorCode
        message
      }
      ... on EmailAddressConflictError {
        errorCode
        message
      }
      ... on GuestCheckoutError {
        errorCode
        errorDetail
        message
      }
      ... on NoActiveOrderError {
        errorCode
        message
      }
      ... on GuestCheckoutError {
        errorCode
        errorDetail
        message
      }

    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setOrderBillingAddressMutation =
    orderFragment +
    r'''
mutation SetOrderBillingAddress($input: CreateAddressInput!) {
  setOrderBillingAddress(input: $input) {
    ...on Order{
        ...Order
    }
    ...on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setOrderShippingAddressMutation =
    orderFragment +
    r'''
mutation SetOrderShippingAddress($input: CreateAddressInput!) {
  setOrderShippingAddress(input: $input) {
    ...on Order{
        ...Order
    }
    ...on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setOrderShippingMethodMutation =
    orderFragment +
    r'''
mutation SetOrderShippingMethod($shippingMethodId:[ID!]!) {
    setOrderShippingMethod(shippingMethodId: $shippingMethodId) {
        ...on Order {
            ...Order
        }
        ...on OrderModificationError {
            errorCode
            message
        }
        ...on IneligibleShippingMethodError {
            errorCode
            message
        }
        ...on NoActiveOrderError {
            errorCode
            message
        }
    }
}
''';

const String transitionOrderToStateMutation =
    orderFragment +
    r'''
    mutation TransitionOrderToState($state: String!) {
        transitionOrderToState(state: $state) {
            ...on Order {
                ...Order
            }

            ...on OrderStateTransitionError {
                errorCode
                message
                transitionError
                fromState
                toState
            }
        }
    }
    ''';

const String updateCustomerAddressMutation =
    addressFragment +
    r'''
mutation UpdateCustomerAddress($input: UpdateAddressInput!) {
  updateCustomerAddress(input: $input) {
    ...Address
    }
}
''';

const String updateCustomerEmailAddressMutation = r'''
mutation UpdateCustomerEmailAddress($token:String!) {
  updateCustomerEmailAddress(token: $token) {
    ... on Success {
      success
    }

    ... on IdentifierChangeTokenInvalidError {
      errorCode
      message
    }

    ... on IdentifierChangeTokenExpiredError {
      errorCode
      message
    }

    ...on NativeAuthStrategyError {
      errorCode
      message
    }

    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String updateCustomerMutation =
    customerFragment +
    r'''
mutation UpdateCustomer($input: UpdateCustomerInput!) {
  updateCustomer(input: $input) {
    ... on Customer {
        ...Customer
    }
  }
}
''';

const String updateCustomerPasswordMutation = r'''
mutation UpdateCustomerPassword($currentPassword: String!, $newPassword: String!) {
  updateCustomerPassword(currentPassword: $currentPassword, newPassword: $newPassword) {
    ...on Success {
      success
    }

    ... on InvalidCredentialsError {
      errorCode
      message
      authenticationError
    }

    ... on PasswordValidationError {
      errorCode
      message
      validationErrorMessage
    }

    ... on NativeAuthStrategyError {
      errorCode
      message
    }

    ... on ErrorResult {
      errorCode
      message
    }

  }
}
''';

const String verifyCustomerAccountMutation = r'''
mutation VerifyCustomerAccount($token: String!, $password: String) {
  verifyCustomerAccount(token: $token, password: $password) {
    ... on CurrentUser {
        id
        identifier
        channels{
            id
            token
            code
        }
    }
    ... on VerificationTokenInvalidError {
      errorCode
      message
    }

    ... on VerificationTokenExpiredError {
      errorCode
      message
    }

    ...on MissingPasswordError {
      errorCode
      message
    }

    ... on PasswordValidationError {
      errorCode
      message
      validationErrorMessage
    }

    ... on PasswordAlreadySetError {
      errorCode
      message
    }

    ... on NativeAuthStrategyError {
      errorCode
      message
    }

    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

// ---- lean list documents ------------------------------------------------
//
// The full-entity fragments above satisfy every `fromWire` decoder, but a
// list query built from them is deep enough for a Vendure server to reject
// with HTTP 500 `Query is too complex`. These list selections carry only the
// fields a list renders; the matching mapping in
// `vendure_catalog_mapping.dart` turns them into domain entities with the
// unselected relations empty. Deep expansions stay on the detail operations
// (`getProductByIdQuery`, `getProductBySlugQuery`, `getFacetQuery`,
// `getActiveOrderQuery`, `getOrderByCodeQuery`).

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

// ---- bounded cart documents --------------------------------------------
//
// The full-entity `orderFragment` above satisfies the deep detail reads, but
// a cart mutation built from it is rejected by a Vendure server with HTTP 500
// `Query is too complex` (arrrrny/zuraffa_vendure#51) and cannot decode a
// non-empty cart at all: `OrderLine` requires a nested `Order`, so
// `Order.fromWire` recurses through `lines -> order -> lines`. These cart
// selections carry only the fields `vendure_order_mapping.dart` maps onto the
// domain entities; every relation they do not select is mapped to its empty
// value. Deep reads stay on the detail operations (`getActiveOrderQuery`,
// `getOrderByCodeQuery`, `getCustomerOrderHistoryQuery`).

const String cartDiscountFragment = r'''
fragment CartDiscount on Discount {
  __typename
  adjustmentSource
  type
  description
  amount
  amountWithTax
}

''';

const String cartOrderLineFragment = r'''
fragment CartOrderLine on OrderLine {
  __typename
  id
  quantity
  unitPrice
  unitPriceWithTax
  discountedUnitPrice
  discountedUnitPriceWithTax
  proratedUnitPrice
  linePrice
  linePriceWithTax
  discountedLinePrice
  discountedLinePriceWithTax
  proratedLinePrice
  lineTax
  taxRate
  productVariant {
    __typename
    id
    name
    sku
    price
    priceWithTax
    currencyCode
    featuredAsset {
      __typename
      id
      preview
    }
  }
  discounts {
    ...CartDiscount
  }
  taxLines {
    description
    taxRate
  }
}

''';

const String cartShippingLineFragment = r'''
fragment CartShippingLine on ShippingLine {
  __typename
  id
  price
  priceWithTax
  discountedPrice
  discountedPriceWithTax
  discounts {
    ...CartDiscount
  }
  shippingMethod {
    __typename
    id
    code
    name
  }
}

''';

const String cartOrderFragment =
    cartDiscountFragment +
    cartOrderLineFragment +
    cartShippingLineFragment +
    r'''
fragment CartOrder on Order {
  __typename
  id
  code
  state
  active
  type
  createdAt
  updatedAt
  currencyCode
  couponCodes
  totalQuantity
  subTotal
  subTotalWithTax
  shipping
  shippingWithTax
  total
  totalWithTax
  discounts {
    ...CartDiscount
  }
  taxSummary {
    description
    taxRate
    taxBase
    taxTotal
  }
  lines {
    ...CartOrderLine
  }
  shippingLines {
    ...CartShippingLine
  }
}

''';

const String addItemToOrderCartMutation =
    cartOrderFragment +
    r'''
mutation AddItemToOrder($productVariantId: ID!, $quantity: Int!) {
  addItemToOrder(productVariantId: $productVariantId, quantity: $quantity) {
    ... on Order {
      ...CartOrder
    }
    ... on InsufficientStockError {
      __typename
      errorCode
      message
    }
    ... on NegativeQuantityError {
      __typename
      errorCode
      message
    }
    ... on OrderLimitError {
      __typename
      errorCode
      message
    }
    ... on OrderModificationError {
      __typename
      errorCode
      message
    }
  }
}
''';

const String addPaymentToOrderCartMutation =
    cartOrderFragment +
    r'''
mutation AddPaymentToOrder($input: PaymentInput!) {
  addPaymentToOrder(input: $input) {
    ... on Order {
      ...CartOrder
    }
    ... on OrderPaymentStateError {
      errorCode
      message
    }
    ... on IneligiblePaymentMethodError {
      errorCode
      message
    }
    ... on PaymentDeclinedError {
      message
      errorCode
    }
    ... on PaymentFailedError {
      message
      errorCode
    }
    ... on OrderStateTransitionError {
      errorCode
      message
    }
    ... on NoActiveOrderError {
      errorCode
      message
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String adjustOrderLineCartMutation =
    cartOrderFragment +
    r'''
mutation AdjustOrderLine($orderLineId: ID!, $quantity: Int!) {
  adjustOrderLine(orderLineId: $orderLineId, quantity: $quantity) {
    ... on Order {
      ...CartOrder
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String applyCouponCodeCartMutation =
    cartOrderFragment +
    r'''
mutation ApplyCouponCode($couponCode: String!) {
  applyCouponCode(couponCode: $couponCode) {
    ... on Order {
      ...CartOrder
    }

    ... on CouponCodeExpiredError {
      errorCode
      message
    }

    ... on CouponCodeInvalidError {
      errorCode
      message
    }

    ... on CouponCodeLimitError {
      errorCode
      message
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String removeAllOrderLinesCartMutation =
    cartOrderFragment +
    r'''
mutation RemoveAllOrderLines {
  removeAllOrderLines {
    ... on Order {
      ...CartOrder
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String removeCouponCodeCartMutation =
    cartOrderFragment +
    r'''
mutation RemoveCouponCode($couponCode: String!) {
  removeCouponCode(couponCode: $couponCode) {
    ...CartOrder
  }
}
''';

const String removeOrderLineCartMutation =
    cartOrderFragment +
    r'''
mutation RemoveOrderLine($orderLineId: ID!) {
  removeOrderLine(orderLineId: $orderLineId) {
    ... on Order {
      ...CartOrder
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setCustomerForOrderCartMutation =
    cartOrderFragment +
    r'''
mutation SetCustomerForOrder($input: CreateCustomerInput!) {
  setCustomerForOrder(input: $input) {
    ... on Order{
      ...CartOrder
    }
    ... on SetCustomerForOrderResult {
      ... on AlreadyLoggedInError {
        errorCode
        message
      }
      ... on EmailAddressConflictError {
        errorCode
        message
      }
      ... on GuestCheckoutError {
        errorCode
        message
      }
      ... on NoActiveOrderError {
        errorCode
        message
      }
    }
    ... on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setOrderBillingAddressCartMutation =
    cartOrderFragment +
    r'''
mutation SetOrderBillingAddress($input: CreateAddressInput!) {
  setOrderBillingAddress(input: $input) {
    ...on Order{
      ...CartOrder
    }
    ...on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setOrderShippingAddressCartMutation =
    cartOrderFragment +
    r'''
mutation SetOrderShippingAddress($input: CreateAddressInput!) {
  setOrderShippingAddress(input: $input) {
    ...on Order{
      ...CartOrder
    }
    ...on ErrorResult {
      errorCode
      message
    }
  }
}
''';

const String setOrderShippingMethodCartMutation =
    cartOrderFragment +
    r'''
mutation SetOrderShippingMethod($shippingMethodId:[ID!]!) {
  setOrderShippingMethod(shippingMethodId: $shippingMethodId) {
    ...on Order {
      ...CartOrder
    }
    ...on OrderModificationError {
      errorCode
      message
    }
    ...on IneligibleShippingMethodError {
      errorCode
      message
    }
    ...on NoActiveOrderError {
      errorCode
      message
    }
  }
}
''';

const String transitionOrderToStateCartMutation =
    cartOrderFragment +
    r'''
mutation TransitionOrderToState($state: String!) {
  transitionOrderToState(state: $state) {
    ...on Order {
      ...CartOrder
    }

    ...on OrderStateTransitionError {
      errorCode
      message
    }
  }
}
''';
// ---- admin registry -------------------------------------------------------
//
// The Admin API operations the config registry calls. They are generated from
// tool/fixtures/vendure-admin-api.graphql (the Admin API slice) exactly like
// the shop documents above, so a consumer calls a typed operation instead of
// authoring a GraphQL document.

/// Every field the v7 playground read off one URL endpoint.
///
/// The selection is the v7 `GetAllUrlEndpoints` query verbatim: the template
/// union (with the product-template regexes), the parser tree, the request /
/// response / payload types, the timeout and the boundary fields. A field the
/// server stops declaring is a compile-time error at the generated boundary,
/// never a runtime "400 on every server".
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

/// The Vendure channels a server serves.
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

/// Every URL endpoint of the server.
const String getAllUrlEndpointsQuery =
    urlEndpointFragment +
    r'''
query GetAllUrlEndpoints {
  getAllUrlEndpoints {
    ...UrlEndpoint
  }
}
''';

/// One URL endpoint by id.
const String getUrlEndpointQuery =
    urlEndpointFragment +
    r'''
query GetUrlEndpoint($id: ID!) {
  getUrlEndpoint(id: $id) {
    ...UrlEndpoint
  }
}
''';

/// Updates one URL endpoint by id.
const String updateUrlEndpointMutation =
    urlEndpointFragment +
    r'''
mutation UpdateUrlEndpoint($id: ID!, $input: UpdateUrlEndpointInput!) {
  updateUrlEndpoint(id: $id, input: $input) {
    ...UrlEndpoint
  }
}
''';
