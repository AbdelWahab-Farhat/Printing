import 'package:freezed_annotation/freezed_annotation.dart';

part 'discounted_order.freezed.dart';
part 'discounted_order.g.dart';

/// One row of «الطلبيات المخصومة»: an order behind the profit report's discount line, and what
/// was taken off it.
///
/// Money is the server's string, as everywhere on the report. Mirrors `DiscountedOrderResource`.
@freezed
abstract class DiscountedOrder with _$DiscountedOrder {
  const factory DiscountedOrder({
    required int id,
    @JsonKey(name: 'customer_name') String? customerName,

    /// The day the report counts the order on: delivery, or settlement.
    @JsonKey(name: 'recognized_on') String? recognizedOn,

    /// What the order came to before the discount.
    required String gross,
    required String discount,
    @JsonKey(name: 'grand_total') required String grandTotal,

    /// The discount as a percentage of [gross], to one decimal.
    @JsonKey(name: 'discount_share') String? discountShare,
  }) = _DiscountedOrder;

  factory DiscountedOrder.fromJson(Map<String, dynamic> json) => _$DiscountedOrderFromJson(json);
}
