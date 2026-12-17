import 'package:zorphy_annotation/zorphy_annotation.dart';

import './ineligible_shipping_method_error.dart';
import './no_active_order_error.dart';
import './order.dart';
import './order_modification_error.dart';
part 'set_order_shipping_method_result.zorphy.dart';

@ZorphyUnion()
abstract class $SetOrderShippingMethodResult {}

@ZorphyValue()
abstract class $SetOrderShippingMethodResult$IneligibleShippingMethodError
    implements $SetOrderShippingMethodResult {
  $IneligibleShippingMethodError get ineligibleShippingMethodError;
}

@ZorphyValue()
abstract class $SetOrderShippingMethodResult$NoActiveOrderError
    implements $SetOrderShippingMethodResult {
  $NoActiveOrderError get noActiveOrderError;
}

@ZorphyValue()
abstract class $SetOrderShippingMethodResult$Order
    implements $SetOrderShippingMethodResult {
  $Order get order;
}

@ZorphyValue()
abstract class $SetOrderShippingMethodResult$OrderModificationError
    implements $SetOrderShippingMethodResult {
  $OrderModificationError get orderModificationError;
}

ZorphyBoundaryResult<SetOrderShippingMethodResult>
decodeSetOrderShippingMethodResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'IneligibleShippingMethodError':
      return IneligibleShippingMethodError.fromWire(wire).fold(
        (value) => BoundaryOk<SetOrderShippingMethodResult>(
          SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
            ineligibleShippingMethodError: value,
          ),
        ),
        (error) => BoundaryErr<SetOrderShippingMethodResult>(
          targetType: 'SetOrderShippingMethodResult',
          violations: error.violations,
        ),
      );
    case 'NoActiveOrderError':
      return NoActiveOrderError.fromWire(wire).fold(
        (value) => BoundaryOk<SetOrderShippingMethodResult>(
          SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
            noActiveOrderError: value,
          ),
        ),
        (error) => BoundaryErr<SetOrderShippingMethodResult>(
          targetType: 'SetOrderShippingMethodResult',
          violations: error.violations,
        ),
      );
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<SetOrderShippingMethodResult>(
          SetOrderShippingMethodResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<SetOrderShippingMethodResult>(
          targetType: 'SetOrderShippingMethodResult',
          violations: error.violations,
        ),
      );
    case 'OrderModificationError':
      return OrderModificationError.fromWire(wire).fold(
        (value) => BoundaryOk<SetOrderShippingMethodResult>(
          SetOrderShippingMethodResultOrderModificationError.fromTrusted(
            orderModificationError: value,
          ),
        ),
        (error) => BoundaryErr<SetOrderShippingMethodResult>(
          targetType: 'SetOrderShippingMethodResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<SetOrderShippingMethodResult>(
        targetType: 'SetOrderShippingMethodResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of SetOrderShippingMethodResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
