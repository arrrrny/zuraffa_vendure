// Cart documents (cart fragments + cart mutations) — part of the vendure_commerce_documents library.
part of '../vendure_commerce_documents.dart';

const String cartDiscountFragment = r'''
fragment CartDiscount on Discount {
  adjustmentSource
  type
  description
  amount
  amountWithTax
}

''';
const String cartOrderLineFragment = r'''
fragment CartOrderLine on OrderLine {
  id
  quantity
  orderPlacedQuantity
  unitPrice
  unitPriceWithTax
  discountedUnitPrice
  discountedUnitPriceWithTax
  proratedUnitPrice
  proratedUnitPriceWithTax
  linePrice
  linePriceWithTax
  discountedLinePrice
  discountedLinePriceWithTax
  proratedLinePrice
  proratedLinePriceWithTax
  lineTax
  taxRate
  productVariant {
    id
    name
    sku
    price
    priceWithTax
    currencyCode
    featuredAsset {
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
  id
  price
  priceWithTax
  discountedPrice
  discountedPriceWithTax
  discounts {
    ...CartDiscount
  }
  shippingMethod {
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
