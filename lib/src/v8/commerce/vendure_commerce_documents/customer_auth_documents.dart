// Customer and auth documents — part of the vendure_commerce_documents library.
part of '../vendure_commerce_documents.dart';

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
              permissions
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
const String getCurrentUserQuery = r'''
query getCurrentUser {
  me {
    id
    identifier
    channels {
      id
      token
      code
      permissions
    }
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
        permissions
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
    __typename
    ... on CurrentUser {
      id
      identifier
      channels {
        id
        token
        code
        permissions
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

    ... on PasswordValidationError {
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
            permissions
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
