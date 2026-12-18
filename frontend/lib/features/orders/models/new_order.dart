import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'new_order.freezed.dart';
part 'new_order.g.dart';

/// An order about to be taken — what the form collected, in the shape the API accepts.
///
/// Separate from [Order] for the same reason [NewProduct] is separate from a product: an order
/// has a number, a status, a timeline and five computed totals, none of which exist yet. Making
/// the form fill a half-empty `Order` would leave every reader downstream guessing which of its
/// fields are real.
///
/// **No total is on it.** `items_total`, `delivery_price` and `grand_total` are derived by the
/// server — from the lines and from the destination city — and a client that could post them
/// could post any number it liked. The money fields here are the ones a *person* decides: the
/// design fee, the discount and the charge going the other way, and each is guarded on the
/// server.
///
/// **The customer is set once and never changes.** `customer_id` is read on create and ignored
/// on update, because an order does not move between customers — which is exactly why this form
/// is opened from inside a customer rather than asking for one.
///
/// **`fromJson` is generated and never called — do not "tidy it away".** Without it the
/// generator stops treating the nested lines as serializable and emits Dart objects where the
/// wire needs maps; see the same note on [NewProduct].
@freezed
abstract class NewOrder with _$NewOrder {
  const factory NewOrder({
    @JsonKey(name: 'customer_id') required int customerId,
    @JsonKey(name: 'city_id') required int cityId,

    /// `none` · `customer` · `in_house`. Whose work the artwork was, which is the one thing
    /// about a design that may move money.
    @JsonKey(name: 'design_source') required String designSource,

    /// At least one, or the server refuses the order — `OrderNeedsAtLeastOneItem`.
    required List<NewOrderItem> items,

    /// Which of the customer's shops this is for. Omitted from the body when absent, because
    /// «this customer has no branch in it» is different from «null».
    @JsonKey(name: 'customer_shop_id', includeIfNull: false) int? customerShopId,

    /// Required by the *city*, not by this model: a city marked as needing one refuses an order
    /// without it, and the server's sentence says so.
    @JsonKey(name: 'region_id', includeIfNull: false) int? regionId,

    /// Only counted when [designSource] is `in_house`. Sent as a decimal string, never a number.
    @JsonKey(name: 'design_fee', includeIfNull: false) String? designFee,

    /// The artwork, chosen from the customer's library — ids, never files. Attached inside the
    /// same transaction that takes the order, so a design belonging to somebody else refuses
    /// the order rather than leaving one behind without the file it was taken for.
    ///
    /// Omitted when empty: «بدون تصميم» sends no key at all.
    @JsonKey(name: 'design_ids', includeIfNull: false) List<int>? designIds,

    /// Colours typed in the form for chosen designs: `{design_id, print_colors}` per design.
    /// The server fills an uncoloured library design with them, or keeps them on this order's
    /// copy only. See PRINT-COLORS.md §9.
    @JsonKey(name: 'design_colors', includeIfNull: false) List<Map<String, dynamic>>? designColors,

    /// Guarded by `orders.discount` on the server. The field is hidden in the app for staff
    /// without the grant; that is the suggestion, and the refusal is the rule.
    @JsonKey(includeIfNull: false) String? discount,

    /// What the customer is being charged on top of the products — «تغليف خاص»، «نقل». Guarded
    /// by `orders.additional_cost` on the server, its own grant rather than the discount's:
    /// the two are money moving in opposite directions.
    ///
    /// **Omitted when nobody typed one**, the same rule the discount follows and for the same
    /// reason — the grant is enforced on the value being above zero, so a charge of nothing has
    /// to be no key at all. Absent here means «لا تكلفة إضافية», which is what a new order says
    /// when it is not charging; on an *edit* the same silence means «اتركها كما هي», which is
    /// why [UpdateOrderInvoice] sends a cleared box as `'0.00'` and this does not.
    @JsonKey(name: 'additional_cost', includeIfNull: false) String? additionalCost,

    /// Which of the five categories the charge goes under. **Required by the server the moment
    /// there is an amount**, because this is the axis the money is read along afterwards —
    /// «كم حصّلنا مقابل التغليف هذا الربع؟». Travels as the code, never as the Arabic on the
    /// chip.
    @JsonKey(name: 'additional_cost_reason', includeIfNull: false)
    AdditionalCostReason? additionalCostReason,

    /// What was actually done, in the clerk's words — and required under «أخرى», the one
    /// category that carries no information on its own.
    @JsonKey(name: 'additional_cost_note', includeIfNull: false) String? additionalCostNote,

    /// Who will make it. **Required by the server for an order whose lines are all وسيط**, and
    /// refused as a 422 on `vendor_id` when missing — the road is read off the lines, so the app
    /// cannot be told by a field rule and has to look at the products itself. See
    /// `vendorRequirementFor`. Accepted on any order the server takes.
    @JsonKey(name: 'vendor_id', includeIfNull: false) int? vendorId,

    /// `us` when we pay the courier — free delivery for the customer, and the fee becomes the
    /// order's own cost. **Omitted otherwise**: absent is the recipient, the server's default.
    @JsonKey(name: 'delivery_paid_by', includeIfNull: false) String? deliveryPaidBy,

    /// «طلبية تعويض» — the customer pays nothing for these goods. **Omitted unless true**, with
    /// its reason, its words (required under «أخرى») and, optionally, the order it makes good.
    /// Needs `orders.compensation`. Docs/orders/ORDER-COMPENSATION.md.
    @JsonKey(name: 'is_compensation', includeIfNull: false) bool? isCompensation,
    @JsonKey(name: 'compensation_reason', includeIfNull: false) String? compensationReason,
    @JsonKey(name: 'compensation_note', includeIfNull: false) String? compensationNote,
    @JsonKey(name: 'compensates_order_id', includeIfNull: false) int? compensatesOrderId,

    @JsonKey(name: 'recipient_name', includeIfNull: false) String? recipientName,
    @JsonKey(name: 'recipient_phone', includeIfNull: false) String? recipientPhone,
    @JsonKey(name: 'address_details', includeIfNull: false) String? addressDetails,
    @JsonKey(includeIfNull: false) String? notes,

    /// «مستعجلة» — said at the counter, when the order is agreed.
    ///
    /// Omitted from the body when absent rather than sent as false, so this model follows the
    /// same rule the server does: a key that never arrived means «لم يُذكر». On the way in the
    /// server reads that as «ليست مستعجلة»; on an edit it means «اتركها كما هي».
    @JsonKey(name: 'is_urgent', includeIfNull: false) bool? isUrgent,

    /// The bundle this order is taken into. Omitted unless set, so a plain order sends exactly
    /// the body it always did.
    @JsonKey(name: 'order_bundle_id', includeIfNull: false) int? orderBundleId,
  }) = _NewOrder;

  factory NewOrder.fromJson(Map<String, dynamic> json) => _$NewOrderFromJson(json);
}

/// One line, before the server has priced it.
@freezed
abstract class NewOrderItem with _$NewOrderItem {
  const factory NewOrderItem({
    @JsonKey(name: 'product_id') required int productId,
    @JsonKey(name: 'product_variant_id') required int productVariantId,

    /// A decimal string, already in ASCII digits — `'300'`, not `'٣٠٠'`.
    required String quantity,

    /// **Honoured only for a product the catalogue prices «حسب الطلب»**, and ignored otherwise:
    /// for a listed product the catalogue's rate wins, which is what stops a posted number
    /// undercutting an agreed price. Omitted when the app has no business naming one.
    @JsonKey(name: 'unit_price', includeIfNull: false) String? unitPrice,

    /// What the vendor charges for one unit of a وسيط line, typed for this order. **Honoured
    /// only on such a line**, and refused by the server from anybody without
    /// `products.view_cost` — so it is omitted unless the form drew the box.
    @JsonKey(name: 'unit_cost', includeIfNull: false) String? unitCost,

    @JsonKey(includeIfNull: false) String? notes,

    /// The order the clerk put the lines in, kept so the invoice reads the way it was written.
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
  }) = _NewOrderItem;

  factory NewOrderItem.fromJson(Map<String, dynamic> json) => _$NewOrderItemFromJson(json);
}
