// Order operations (admin mutations + order/payment queries) — part of the vendure_commerce_documents library.
part of '../vendure_commerce_documents.dart';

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
const String getActiveOrderQuery =
    orderFragment +
    r'''
query GetActiveOrder {
  activeOrder {
    ...Order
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
