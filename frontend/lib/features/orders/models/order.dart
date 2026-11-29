import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/customers/models/customer_design.dart';
import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:dayaa/features/orders/models/line_management.dart';
import 'package:dayaa/features/orders/models/order_flow.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/stock_effect.dart';
import 'package:dayaa/features/orders/models/transition_field.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

/// A job of work: bags printed for a customer and got to them.
///
/// **Every money field is a `String`.** `'330.00'` as the server sent it — a `double` stops
/// being the number the catalogue printed the moment it is parsed, and these are added together.
///
/// **The address fields are the order's own snapshot, not the live map.** `cityName` is what the
/// order said on the day; renaming the city later must not rewrite it. That is why this model
/// has a `cityName` at all instead of a nested `City`.
@freezed
abstract class Order with _$Order {
  const factory Order({
    required int id,

    /// Plain digits — `'7'`. Said out loud on the phone, so it carries no letter prefix the
    /// way a customer's `C7` or a product's `P7` does.
    required String code,

    @JsonKey(unknownEnumValue: OrderStatus.unknown) required OrderStatus status,

    /// The Arabic the server chose. Rendered as-is, so a status this build does not know still
    /// reads correctly — see [OrderStatus.unknown].
    @JsonKey(name: 'status_label') required String statusLabel,

    /// The Arabic for the road this order walks — «المسار المعتاد» أو «بدون تصميم وطباعة».
    ///
    /// **Carried so a short progress bar can be explained rather than look truncated.** An order
    /// made entirely of ready-made goods has five steps where every other order has seven, and a
    /// bar that simply drew two fewer boxes would read as a rendering fault. The rules
    /// themselves are not here and never should be: `availableTransitions` and `progress` arrive
    /// already resolved, and which orders take the short road is read off their lines by the
    /// server — see `ResolveOrderFlow`.
    ///
    /// The label rather than the wire value, for the reason [statusLabel] gives: a road this
    /// build has never heard of still reads correctly.
    @JsonKey(name: 'production_flow_label') @Default('') String productionFlowLabel,

    /// The road itself, beside its label — read for one thing only: which bench the lines
    /// already on the order belong to, so «تعديل الطلبية» can refuse a وسيط product added
    /// beside ours before the server does. See [OrderFlow.isOrderedAlone].
    @JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown)
    @Default(OrderFlow.unknown)
    OrderFlow productionFlow,

    /// Whether the order is finished — no move of any kind is left.
    ///
    /// **Not the same as [isClosed], and «تم الاستلام» is why.** The customer has the bags, so
    /// nothing about the order may be edited; but the money it went out to collect has not been
    /// agreed yet, so it still has one move to make.
    @JsonKey(name: 'is_final') required bool isFinal,

    /// Whether the order itself is closed to editing.
    @JsonKey(name: 'is_closed') @Default(false) bool isClosed,

    /// «مستعجلة» — what the customer asked for, not how long the order has waited.
    ///
    /// **A field the server carries, never a judgement made here.** Deriving it from
    /// [placedAt] was the alternative, and it answers a different question: an order's age
    /// measures *our* delay, while this records the customer's demand. A rush job taken and
    /// delivered the same morning would never reach any threshold, and an order stuck a
    /// fortnight waiting for the customer to approve artwork is not urgent at all.
    ///
    /// Defaulted for the reason [paidAmount] is: an order from a build of the API that
    /// predates the column was never marked, and false is exactly what that means.
    @JsonKey(name: 'is_urgent') @Default(false) bool isUrgent,

    /// `normal` or `instant` — a booking or a counter sale (INSTANT-ORDERS-PLAN.md §2). Kept as
    /// the wire string, with [orderTypeLabel] beside it, so a type this build has never heard of
    /// still reads correctly.
    @JsonKey(name: 'order_type') @Default('normal') String orderType,
    @JsonKey(name: 'order_type_label') @Default('') String orderTypeLabel,

    /// An instant order still «جديدة» past the company's late threshold (§4). Only a flag:
    /// nothing is cancelled automatically.
    @JsonKey(name: 'is_late') @Default(false) bool isLate,

    /// Whether «رسالة الجاهزية» is a question this order has reached at all.
    ///
    /// **The server's answer, not a comparison made here.** It is true from the moment the order
    /// has *been* «جاهزة» and stays true afterwards — through delivery and past it — because
    /// «هل أُبلِغ أصلاً؟» is asked long after the parcel has gone. A list of statuses written in
    /// Dart would be a second copy of the state machine, and the copy that is forgotten the day
    /// a status is added after «جاهزة».
    ///
    /// Defaulted false, so an order from a build of the API that predates this reads as «السؤال
    /// لا ينطبق» and the section is simply not drawn.
    @JsonKey(name: 'ready_message_applies') @Default(false) bool readyMessageApplies,

    /// Whether somebody has said the customer was told.
    ///
    /// **A record of work done outside this app** — the message goes out on WhatsApp or by
    /// telephone — so nothing here observes it and nothing derives it. See [readyMessageSentBy].
    @JsonKey(name: 'is_ready_message_sent') @Default(false) bool isReadyMessageSent,

    @JsonKey(name: 'ready_message_sent_at') DateTime? readyMessageSentAt,

    /// Who said so. **Null on a list row** — the server sends the name with the full order only,
    /// because no card shows it and a page of twenty would be a query per row.
    @JsonKey(name: 'ready_message_sent_by') OrderActor? readyMessageSentBy,

    /// What «نسخ الرسالة» copies, **written by the server** in the admin's wording from
    /// «رسائل الزبائن». Null before dispatch.
    @JsonKey(name: 'ready_message_text') String? readyMessageText,

    // ── رسالة الراجع ──────────────────────────────────────────────────────────────────────
    //
    // The return-side twin: the order stands in «راجع لدى المندوب» or «راجع لدى شركة التوصيل»
    // and somebody has to ask the customer what went wrong. The server clears the mark on every
    // new return, so it always describes the return the order is in now.

    /// Whether the order is in a return that asks for a message. The server's answer.
    @JsonKey(name: 'return_message_applies') @Default(false) bool returnMessageApplies,

    @JsonKey(name: 'is_return_message_sent') @Default(false) bool isReturnMessageSent,

    @JsonKey(name: 'return_message_sent_at') DateTime? returnMessageSentAt,

    /// Null on a list row, like [readyMessageSentBy].
    @JsonKey(name: 'return_message_sent_by') OrderActor? returnMessageSentBy,

    /// What «نسخ رسالة الراجع» copies — one text for the courier, another for the carrier.
    @JsonKey(name: 'return_message_text') String? returnMessageText,

    // ── رسالة المورد ──────────────────────────────────────────────────────────────────────
    //
    // The vendor-side twin, on an outsourced order in «جديدة», «قيد التصميم» or «قيد التصنيع»:
    // what to make, how many and in which colours, sent to the vendor. The server clears the
    // mark on every entry into «قيد التصميم», because a corrected design goes out again.

    /// Whether the order still has something to tell its vendor. The server's answer.
    @JsonKey(name: 'vendor_message_applies') @Default(false) bool vendorMessageApplies,

    @JsonKey(name: 'is_vendor_message_sent') @Default(false) bool isVendorMessageSent,

    @JsonKey(name: 'vendor_message_sent_at') DateTime? vendorMessageSentAt,

    /// Null on a list row, like [readyMessageSentBy].
    @JsonKey(name: 'vendor_message_sent_by') OrderActor? vendorMessageSentBy,

    /// What «نسخ رسالة المورد» copies, written by the server: the admin's frame around the
    /// order's lines and colours. Null on a list row and outside the window.
    @JsonKey(name: 'vendor_message_text') String? vendorMessageText,

    /// What «نسخ رسالة المندوب» copies, written by the server: the invoice number, the courier's
    /// phone and the parcel code, in the admin's wording. Null until a courier is known and once
    /// the order is closed — the button hides on a null. Copy only; nothing records a send.
    @JsonKey(name: 'courier_message_text') String? courierMessageText,

    // ── العربون ──────────────────────────────────────────────────────────────────────────
    //
    // **The arrangement, the claim, and the confirmation — three different facts.** What was
    // agreed is not money that has moved ([paidAmount] is where a real deposit shows up); the
    // claim is somebody saying it arrived so the work can start; and the confirmation is a
    // second person ticking that it actually did. Nothing in the app derives any of them.

    /// What عربون was asked of the customer, and how it was to be paid. All three null on an
    /// order nobody asked a deposit of, which is most of them.
    @JsonKey(name: 'deposit_expected_amount') String? depositExpectedAmount,
    @JsonKey(name: 'deposit_expected_method') String? depositExpectedMethod,
    @JsonKey(name: 'deposit_expected_method_label') String? depositExpectedMethodLabel,

    /// When the order was *said* to have been paid. Cleared if the claim is walked back.
    @JsonKey(name: 'deposit_paid_at') DateTime? depositPaidAt,

    /// An employee's tick that the money really landed — **a statement, not arithmetic.** It
    /// gates nothing: an order at false prints, ships and settles exactly like one at true, and
    /// no rule here may start reading it. See ORDER-DEPOSIT.md.
    @JsonKey(name: 'is_deposit_received') @Default(false) bool isDepositReceived,

    @JsonKey(name: 'deposit_confirmed_at') DateTime? depositConfirmedAt,

    /// Whether **this** reader may tick it — and the only thing the switch is ever gated on.
    ///
    /// The server folds two facts into it: the `orders.deposit.confirm` grant, and the rule that
    /// whoever moved the order to «عربون مدفوع» may not confirm it themselves. The second is not
    /// a question this app can answer — on a list row it never learns who made the claim — so
    /// deriving it here would be a second, wrong opinion.
    ///
    /// **Defaults to false, not true.** A build talking to an API that predates this greys the
    /// switch, which is the safe way round.
    @JsonKey(name: 'can_confirm_deposit') @Default(false) bool canConfirmDeposit,

    /// A deposit declared paid that nobody has confirmed — the accountant's queue.
    @JsonKey(name: 'awaits_deposit_confirmation')
    @Default(false)
    bool awaitsDepositConfirmation,

    /// Who said it was paid, and who confirmed it. **Null on a list row** — the server sends
    /// the names with the full order only, exactly as it does for [readyMessageSentBy].
    @JsonKey(name: 'deposit_claimed_by') OrderActor? depositClaimedBy,
    @JsonKey(name: 'deposit_confirmed_by') OrderActor? depositConfirmedBy,

    /// Whether the customer left part of this order behind.
    ///
    /// Derived on the server from the lines, which the list already loads, so it costs nothing
    /// and arrives on **both** the list and the detail payloads. Nullable rather than defaulted
    /// false: it is absent from any payload that did not load the lines, and «لم يُسأل» is not
    /// «لا».
    @JsonKey(name: 'is_partially_delivered') bool? isPartiallyDelivered,

    /// The moves this order may make, **already narrowed to what the signed-in user may do.**
    /// The screen draws exactly these buttons and no others, which is what stops it offering an
    /// action the server would refuse.
    @JsonKey(name: 'available_transitions')
    @Default(<OrderTransition>[])
    List<OrderTransition> availableTransitions,

    @JsonKey(name: 'customer_id') required int customerId,
    @JsonKey(name: 'city_id') required int cityId,
    @JsonKey(name: 'design_source') required String designSource,
    @JsonKey(name: 'city_name') required String cityName,
    @JsonKey(name: 'fulfilment_type_label') required String fulfilmentTypeLabel,
    @JsonKey(name: 'is_office_pickup') required bool isOfficePickup,
    @JsonKey(name: 'design_source_label') required String designSourceLabel,

    @JsonKey(name: 'items_total') required String itemsTotal,
    /// «أجرة التصميم» — what the customer pays for the design. `'0.00'` for a reader without
    /// `orders.design_fee`: employees never see it on a screen. Docs/orders/ORDER-DESIGN-FEE.md.
    @JsonKey(name: 'design_fee') required String designFee,

    /// The design line the customer is charged, for the invoice and the copied message only —
    /// sent to every reader, because the customer pays it whoever prints the invoice. Null
    /// from a server older than the split, where [designFee] was that line.
    @JsonKey(name: 'invoice_design_fee') String? invoiceDesignFee,

    /// «تلقائية» — filled from «أجرة المصمم» when a ticket was approved, and nobody has set it
    /// since. Only sent to whoever reads [designFee].
    @JsonKey(name: 'design_fee_is_auto') @Default(false) bool designFeeIsAuto,
    @JsonKey(name: 'delivery_price') required String deliveryPrice,

    /// Who pays the courier: `recipient` (at the door, the default) or `us`.
    ///
    /// Defaulted for an order from a server that predates the column — every one of those
    /// left delivery on the recipient. Docs/orders/DELIVERY-PAYER.md.
    @JsonKey(name: 'delivery_paid_by') @Default('recipient') String deliveryPaidBy,
    @JsonKey(name: 'delivery_paid_by_label') @Default('المستلم') String deliveryPaidByLabel,

    /// What delivery costs us: `'0.00'` while the recipient pays; the city's rate, then what
    /// the carrier really kept, when we do. Already inside [grossProfit].
    @JsonKey(name: 'delivery_cost') @Default('0.00') String deliveryCost,
    required String discount,

    /// A charge added to the order that no line on it describes — «تغليف خاص»، «نقل».
    ///
    /// **Beside the discount and never folded into it.** A total is read as «هذا ما أُضيف وهذا
    /// ما خُصم», and one net figure explains neither. `'0.00'` when nothing is charged, and
    /// defaulted for the reason [paidAmount] is: an order from a server that predates the
    /// column was never charged, and zero is exactly what such a server means.
    @JsonKey(name: 'additional_cost') @Default('0.00') String additionalCost,

    /// Which of the five categories it was booked under. Null on an order with no charge.
    ///
    /// `unknownEnumValue` rather than a `String`, now that the sheet draws all five: a sixth
    /// category added on the server after this build shipped parses as
    /// [AdditionalCostReason.unknown] and the order still prints the label the server sent
    /// beside it, instead of failing to parse at all.
    @JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown)
    AdditionalCostReason? additionalCostReason,

    /// The server's own Arabic for that category — «تغليف خاص». Rendered as-is, never mapped
    /// from the code here: a second copy of that list is the one that drifts.
    @JsonKey(name: 'additional_cost_reason_label') String? additionalCostReasonLabel,

    /// What was actually done, in the clerk's words. The detail, never the classification.
    @JsonKey(name: 'additional_cost_note') String? additionalCostNote,

    /// «طلبية تعويض» — the goods go out free: [grandTotal] is `0.00` while [itemsTotal] still
    /// says what they are worth. Docs/orders/ORDER-COMPENSATION.md.
    @JsonKey(name: 'is_compensation') @Default(false) bool isCompensation,

    /// Why, as a code (`print_defect`…) and in the server's Arabic — rendered as-is.
    @JsonKey(name: 'compensation_reason') String? compensationReason,
    @JsonKey(name: 'compensation_reason_label') String? compensationReasonLabel,
    @JsonKey(name: 'compensation_note') String? compensationNote,

    /// The order this one makes good, when one was named — «تعويض عن #…».
    @JsonKey(name: 'compensates_order_id') int? compensatesOrderId,
    @JsonKey(name: 'compensates_order_code') String? compensatesOrderCode,

    /// The compensation orders made for this one — «عُوِّضت بالطلبية #…». Order screen only.
    @JsonKey(name: 'compensated_by') @Default(<SharedParcelOrder>[]) List<SharedParcelOrder> compensatedBy,

    @JsonKey(name: 'grand_total') required String grandTotal,

    /// **The numbers the screen puts side by side**, every one the server's arithmetic —
    /// including the subtraction. `remainingAmount` is not `grandTotal - paidAmount` computed
    /// here: that would be a second answer to one question, and this one is made of doubles.
    ///
    /// `paidAmount` is the sum of the order's ledger. It is the *entries* that are the truth;
    /// this is what they add up to, which is why nothing in the app ever writes it.
    ///
    /// Defaulted so an order fetched from a build of the API that predates payments still
    /// parses — the honest value for it is zero.
    @JsonKey(name: 'paid_amount') @Default('0.00') String paidAmount,

    /// What was closed without being collected — the difference somebody decided not to chase.
    ///
    /// **Beside `paidAmount`, never inside it**, so that number goes on meaning cash. Defaulted
    /// for the same reason its neighbour is: an order from a server that predates write-offs has
    /// had nothing written off, and zero is exactly what such a server means.
    @JsonKey(name: 'written_off_amount') @Default('0.00') String writtenOffAmount,

    /// What the customer paid **to the courier** for delivery, remitted to the carrier rather
    /// than to us.
    ///
    /// **Never part of any cash total, and that is the whole reason it is its own column.** It
    /// never reached the drawer, so adding it to `paidAmount` would put money in «كم قبضنا
    /// اليوم؟» that went into a courier's pocket. It is here because without it the payments
    /// card is arithmetic that does not add up: an order of 120 showing 100 paid and nothing
    /// outstanding reads as a bug.
    ///
    /// Defaulted like its two neighbours: an order from a server that predates the carrier
    /// integration had nothing settled at one, and zero is what such a server means.
    @JsonKey(name: 'carrier_settled_amount') @Default('0.00') String carrierSettledAmount,

    /// What the customer paid beyond the order — 100 handed over on 99 — and is owed back until
    /// it is refunded or kept. **Never part of `paidAmount`**, so the sale stays what it cost.
    /// Defaulted like its neighbours, for a server that predates it.
    @JsonKey(name: 'excess_amount') @Default('0.00') String excessAmount,

    /// ما دفعه الزبون فوق الطلبية وصار إيراداً — «الزائد» بجانب «المدفوع». على شاشة الطلبية وحدها:
    /// صفوفُ القائمة لا تحمله، فيُقرأ صفراً هناك.
    @JsonKey(name: 'excess_revenue_amount') @Default('0.00') String excessRevenueAmount,

    /// What is still owed — the invoice less what was collected **and** what was forgiven.
    /// **Negative on an overpaid order**, so «زائد ٥٠» can be said rather than floored away.
    @JsonKey(name: 'remaining_amount') @Default('0.00') String remainingAmount,

    @JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown)
    @Default(PaymentStatus.unpaid)
    PaymentStatus paymentStatus,

    @JsonKey(name: 'payment_status_label') @Default('') String paymentStatusLabel,

    /// An order that finished without its money accounted for.
    ///
    /// Settling writes no ledger entry — nothing records a payment except the person who took
    /// it — so this is the gap being surfaced rather than papered over with an entry nobody
    /// made. The screen warns; somebody records what was collected; the warning goes.
    @JsonKey(name: 'has_unrecorded_money') @Default(false) bool hasUnrecordedMoney,

    /// What actually came back for the order, when it was not what the invoice said.
    ///
    /// Null on every settlement that went to plan, deliberately: a number here always means the
    /// two disagreed.
    @JsonKey(name: 'collected_amount') String? collectedAmount,

    Customer? customer,
    @JsonKey(name: 'region_id') int? regionId,
    @JsonKey(name: 'customer_shop_id') int? customerShopId,
    @JsonKey(name: 'region_name') String? regionName,

    /// The branch, snapshotted like the city — a customer renaming one must not rewrite where
    /// an old order said it was going.
    @JsonKey(name: 'customer_shop_name') String? customerShopName,
    @JsonKey(name: 'recipient_name') String? recipientName,
    @JsonKey(name: 'recipient_phone') String? recipientPhone,
    @JsonKey(name: 'address_details') String? addressDetails,
    String? notes,

    @JsonKey(name: 'shipping_company') String? shippingCompany,
    @JsonKey(name: 'tracking_number') String? trackingNumber,

    /// The carrier's own code for the parcel this order went out in — «كود النورس».
    ///
    /// **Not [trackingNumber], and never a substitute for it.** That one is a box somebody types
    /// into; this one is what Nawris called the parcel, and it is the number said out loud when
    /// a customer rings about a delivery. Null on every order that never went to a carrier, and
    /// on one whose parcel is still waiting for its code — the server omits the key rather than
    /// sending an empty one, so null here means «no code», never «code unknown».
    @JsonKey(name: 'nawris_parcel') NawrisParcelRef? nawrisParcel,
    /// The number the man holding the parcel can be reached on — what «جاري التوصيل» asks for
    /// and what `OrderResource` publishes. It was read from `courier_name`, a key the server has
    /// never sent, so it parsed as null on every order ever fetched.
    @JsonKey(name: 'courier_phone') String? courierPhone,

    @JsonKey(name: 'cancellation_reason') String? cancellationReason,

    /// Where «تراجع عن الإلغاء» would put this order back, or null when the undo is not on
    /// offer at all — the order is not cancelled, this user lacks the grant, or the server
    /// cannot tell what it was cancelled from.
    ///
    /// **A status rather than a flag, because the button names its destination.** The undo has
    /// nothing to choose: the server reads the order's own timeline and puts it back exactly
    /// where the cancellation took it from, so the screen's job is to say where that is before
    /// somebody taps rather than after. Sent only with a single order, never on a list — see
    /// `OrderResource` for why the list does not pay for the timeline read.
    @JsonKey(name: 'reinstate_to', unknownEnumValue: OrderStatus.unknown)
    OrderStatus? reinstateTo,

    /// The Arabic the server chose for [reinstateTo]. Rendered as-is, for the reason
    /// [statusLabel] gives: a status this build has never heard of still reads correctly.
    @JsonKey(name: 'reinstate_to_label') String? reinstateToLabel,

    /// Whether «تراجع عن التسوية» is on offer — settled, and this user holds the grant. A flag
    /// rather than a status: the undo always lands on «تم الاستلام».
    @JsonKey(name: 'can_unsettle') @Default(false) bool canUnsettle,

    /// Where «تراجع عن التسليم» would put this order back, or null when it is not on offer — not
    /// delivered, no grant, a partial delivery, or a timeline that does not say. A delivery Nawris
    /// reported still carries it; the server refuses that one with the reason.
    @JsonKey(name: 'undo_delivery_to', unknownEnumValue: OrderStatus.unknown)
    OrderStatus? undoDeliveryTo,

    /// The Arabic the server chose for [undoDeliveryTo], rendered as-is.
    @JsonKey(name: 'undo_delivery_to_label') String? undoDeliveryToLabel,

    /// The journey, in the domain's own order — see [OrderProgress].
    @Default(OrderProgress.unknown) OrderProgress progress,

    /// Whether products may still be added, removed or have their quantity changed. Open until
    /// the press starts, closed from «قيد الطباعة» onwards.
    @JsonKey(name: 'items_are_editable') @Default(false) bool itemsAreEditable,

    /// "Manage order lines", described by the server: whether it opens, why not, and every box
    /// of every line with its label, unit, value and lock. Null unless the reader holds
    /// `orders.edit_fully` and the payload is a single order. See [LineManagement].
    @JsonKey(name: 'manage_lines') LineManagement? manageLines,

    /// The latest line changes made through "Manage order lines", newest first. Null on a list
    /// row, which does not carry them.
    @JsonKey(name: 'line_edits') List<OrderLineEdit>? lineEdits,

    /// Whether saving the lines moves stock as well — true from «جاهزة للطباعة» until the
    /// press, where the shelf has already been drawn. A removed product goes back on the shelf,
    /// an added one comes off it, so the screen asks the grant for that move and a weight for a
    /// line stocked by the kilo. See Docs/orders/ORDER-LINES-ADD-REMOVE.md.
    @JsonKey(name: 'item_edits_move_stock') @Default(false) bool itemEditsMoveStock,

    /// Whether the lines must stay on the bench they are on — ours, or a vendor's. True once
    /// work has started, when the order can no longer change road, so «إضافة منتج» greys the
    /// other bench out rather than letting the clerk build an edit the server refuses. False in
    /// «جديدة», where swapping every product for the other bench's is a legitimate edit. The
    /// server's answer — see `ResolveOrderFlow::benchIsFixed()`.
    @JsonKey(name: 'bench_is_fixed') @Default(false) bool benchIsFixed,

    /// Whether another version of the artwork may be attached.
    ///
    /// **A different line from [itemsAreEditable], and the app keeps no copy of either.** The
    /// press runs against an approved file, so the artwork settles when printing starts;
    /// changing it means sending the order back to «قيد التصميم», which is a move somebody
    /// makes on purpose.
    @JsonKey(name: 'designs_are_editable') @Default(false) bool designsAreEditable,

    /// Whether where it is going may still be changed.
    ///
    /// **A third line, later than both of the others.** The lines close when the bags exist and
    /// the artwork closes when the press starts, but an address stays correctable right up to
    /// the moment somebody is driving to it — «جاري التوصيل» is the one open status that
    /// refuses, because there the label has already left and only the label is real.
    @JsonKey(name: 'destination_is_editable') @Default(false) bool destinationIsEditable,

    /// Whether the discount may still be changed.
    ///
    /// **The last line of all, and the only one past «تم الاستلام».** Open in every status
    /// but «إلغاء تام» and «مرفوض»; on a delivered or settled order it is the only thing the
    /// server accepts. Absent on an archived order, so it reads `false` there.
    @JsonKey(name: 'discount_is_editable') @Default(false) bool discountIsEditable,

    /// Whether «التوصيل على» may still be switched, for this reader — open until the courier
    /// has collected, «جاري التوصيل» included.
    @JsonKey(name: 'can_change_delivery_payer') @Default(false) bool canChangeDeliveryPayer,

    /// What switching to the other side would do, in the server's words — printed above the
    /// button so nobody switches without knowing what moves and what is not certain.
    @JsonKey(name: 'delivery_payer_warnings') @Default(<String>[]) List<String> deliveryPayerWarnings,

    /// Whether «طلبية تعويض» may still be switched on or off, for this reader — while the lines
    /// are open, and only with `orders.compensation`.
    @JsonKey(name: 'can_change_compensation') @Default(false) bool canChangeCompensation,

    /// Whether «أجرة التصميم» may be set, for this reader — while the order is open, and only
    /// with `orders.design_fee`.
    @JsonKey(name: 'can_set_design_fee') @Default(false) bool canSetDesignFee,

    /// Present on the list endpoint.
    @JsonKey(name: 'items_count') int? itemsCount,

    /// Present when one order was fetched.
    List<OrderItem>? items,
    List<OrderDesign>? designs,
    List<OrderTransitionRecord>? transitions,

    /// What this order cost to produce, and what is left of the invoice after it.
    ///
    /// **Both null until the order has reached «جاهزة»** — nothing is costed before stock
    /// leaves a shelf, and «لم يُحتسب بعد» is not «صفر». [grossProfit] is derived by the server
    /// from the two figures beside it and never stored, so the app reads it rather than
    /// subtracting: which total the margin is taken against is a rule, and rules live in one
    /// place.
    @JsonKey(name: 'total_cogs') String? totalCogs,
    @JsonKey(name: 'gross_profit') String? grossProfit,

    /// The وسيط lines that went past «جاهزة» without a vendor cost — taken before that box was
    /// required — and so leave [grossProfit] unknown until somebody records one. Only sent to a
    /// holder of `products.view_cost`; empty for everybody else. See OUTSOURCED-PRODUCTS.md §6.2.
    @JsonKey(name: 'lines_awaiting_vendor_cost') @Default(<int>[]) List<int> linesAwaitingVendorCost,

    /// Which shelf this run came off, and when — both null until the order reaches «جاهزة», and
    /// never rewritten after. That is later than it used to be, and deliberately: an order's
    /// lines are frozen by «جاهزة» but still editable through «قيد الطباعة», so stock now leaves
    /// the warehouse against quantities nobody can still change underneath it.
    @JsonKey(name: 'fulfillment_warehouse_id') int? fulfillmentWarehouseId,
    @JsonKey(name: 'stock_deducted_at') DateTime? stockDeductedAt,

    /// Who is making it, for an order a vendor executes. Null on everything we make ourselves.
    @JsonKey(name: 'vendor_id') int? vendorId,

    /// The vendor's name **as this order said it**, snapshotted the way [cityName] is. A vendor
    /// renamed since keeps its new name everywhere except here, which is the point of storing
    /// it — show this, never a lookup.
    @JsonKey(name: 'vendor_name') String? vendorName,

    /// When the job went out to the vendor. Null until it does, and forever on an order that
    /// never walks the وسيط road.
    @JsonKey(name: 'manufacturing_started_at') DateTime? manufacturingStartedAt,

    /// What the parcel weighs, in kilograms — the lines' own scale readings added up by the
    /// server.
    ///
    /// **The order has no weight of its own any more.** It once carried a `weight_kg` somebody
    /// typed on the way into «جاهزة»; nothing was computed from it and it could disagree with the
    /// lines under it, so it went. This is built back out of what the warehouse actually
    /// recorded per line.
    ///
    /// **Null is «لا يوجد وزن», never «صفر»** — and it covers two cases the screen does not need
    /// to tell apart: nothing on the order comes off a shelf counted by the kilo, or something
    /// does and it has not been weighed yet. Either way there is no weight to print, and a
    /// half-summed one under «الوزن» would be read as the whole parcel's.
    ///
    /// **Sent on the list as well as the detail**, so [OrderCard] states it beside the money
    /// without opening the order. It was absent from the list once, when weighing a page meant
    /// fetching the lines an order at a time; the list eager-loads the shelf behind each line
    /// now and the figure costs it nothing.
    @JsonKey(name: 'total_weight') String? totalWeight,

    @JsonKey(name: 'placed_at') DateTime? placedAt,
    @JsonKey(name: 'delivered_at') DateTime? deliveredAt,
    @JsonKey(name: 'settled_at') DateTime? settledAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,

    /// When the order was archived, or null while it is still in the shop.
    ///
    /// **On every list row, and it is what makes both lists correct themselves for free.**
    /// [PagedCubit.belongs] already existed and [PagedCubit.replace] already drops a row that
    /// stopped belonging, so الطلبيات refusing `deletedAt != null` and الأرشيف refusing
    /// `deletedAt == null` is the whole of the patching — no request either way. See §٨ of
    /// ORDER-DELETE-AND-ARCHIVE.md.
    ///
    /// **«حذف» is not «إلغاء تام», and the difference is on the shelf.** A cancellation says the
    /// order happened and ended; an archive says it should never have been written — so a
    /// restore draws the stock again, where «تراجع عن الإلغاء» deliberately does not. That is
    /// [cancellationReason] versus this, and neither implies the other: an order can be
    /// cancelled *and* archived.
    ///
    /// Absent is «حيّة». An older server, or a payload trimmed on the way, must not read as a
    /// deleted order — the safe reading of a missing stamp is that nothing was deleted.
    @JsonKey(name: 'deleted_at') DateTime? deletedAt,

    /// What deleting this order — or restoring it — would do to the warehouse, in the server's
    /// own Arabic. Null on every list row; see [StockEffect] for why it is built only for an
    /// order somebody actually opened, and why not one word of it is written in Dart.
    @JsonKey(name: 'stock_effect') StockEffect? stockEffect,

    /// Who took the order. Null on the list — the server sends it with the full order only —
    /// and for an order raised by a seeder or a console command.
    ///
    /// Read by «ملاحظات الطلبية»: the order's own note is the one note with no transition
    /// behind it, and this is the closest thing anybody recorded about who wrote it.
    @JsonKey(name: 'created_by') OrderActor? createdBy,
  }) = _Order;

  const Order._();

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

  /// Whether anything at all can be done to this order right now.
  ///
  /// Read from the server's own list rather than from [isFinal]: a user may be looking at an
  /// open order and hold none of its permissions, and «لا توجد إجراءات» is the honest thing to
  /// say to them.
  bool get hasActions => availableTransitions.isNotEmpty;

  /// A counter sale rather than a booking — edited on its own screen, never the order form.
  bool get isInstant => orderType == 'instant';

  /// Whether this order lives in الأرشيف rather than in the shop.
  ///
  /// A name for `deletedAt != null` because it is asked in four places — both lists' `belongs`,
  /// the dial deciding between «حذف» and «استعادة», and the header — and «مؤرشفة» is the word
  /// the workshop uses. Nothing else follows from it in Dart: a trashed order arrives with no
  /// `available_transitions` and no `progress` at all, so the card and the bar stop offering
  /// moves without being told to. See §٦.
  bool get isArchived => deletedAt != null;

  /// Whether this screen may offer to undo the cancellation.
  ///
  /// Read from the server's own answer rather than from [isFinal] and a permission check here,
  /// exactly as [hasActions] is: the three conditions — cancelled, granted, and a timeline that
  /// records where it was cancelled from — are the server's, and a copy of them in Dart is the
  /// copy that drifts.
  bool get canReinstate => reinstateTo != null;

  /// Whether this screen may offer to take back the delivery — the server's answer, as
  /// [canReinstate] is.
  bool get canUndoDelivery => undoDeliveryTo != null;

  /// Whether «تعديل النواقص» has anything to do on this order right now.
  ///
  /// **Only while the order is standing in «نواقص»**, which is the status the sheet exists for:
  /// the job is parked because the stock is not there, and the number is argued about until it
  /// is. Every other status has its own way of asking — the move into «بانتظار التجهيز» asks what
  /// arrived, and entering «نواقص» asks what is short — so an arm on the dial elsewhere would be
  /// a third door to a room with two.
  bool get shortagesAreEditable => status == OrderStatus.shortage;

  /// Every file this order is printed from, in the order the clerk attached them.
  ///
  /// **What tells one printed order from another is what is being printed on it**, and every
  /// line of every one of them was showing the same catalogue photograph of a white bag. The
  /// file was already on the payload — the screen simply drew the other picture.
  ///
  /// **A list, because an order is not always one picture.** «التصميم الأول» and «الثاني» on the
  /// same job are the logo and the back of the bag as often as they are a draft and its
  /// correction. The table cannot tell the two apart, but *when* they were added can: versions
  /// attached together are faces of one job, and a version added later replaces what came
  /// before it — see [OrderDesignVersions.current], which is where this list starts. The ones
  /// that survive the filters below are all shown, side by side, in the order they were sent.
  /// Ascending, which is that order: see the numbering in `AttachOrderDesigns`.
  ///
  /// **A replaced version never survives** (2026-10-28): the press was shown the draft beside
  /// its correction and could not tell which one to print.
  ///
  /// Three more things drop a version, and none of them is a special case in a screen:
  ///
  /// - **A كيس سادة carries no design at all.** Nothing is printed, so there is nothing to show
  ///   but the product, which is exactly what it showed before.
  /// - **A PDF is not drawn.** [DesignKind] arrives decided by the server for this one reason —
  ///   so nothing here tries to paint a print file into a thumbnail — and a photograph of the
  ///   bags is a better answer than a grey square.
  /// - **A payload that never loaded the file** behind the version, and a version with no
  ///   [CustomerDesign.fileUrl] has no picture in it.
  ///
  /// **And a rejected version never survives.** The versions are a conversation, and one the
  /// customer turned down is precisely not what the shop is printing: showing it would put the
  /// refused artwork on the screen the press works from.
  List<CustomerDesign> get artworks {
    final versions = designs;

    if (versions == null || versions.isEmpty) return const [];

    final drawable =
        versions.current
            .where((version) => version.design?.kind == DesignKind.image)
            .where((version) => (version.design?.fileUrl ?? '').isNotEmpty)
            .toList()
          // Faces of one version share its number; they are written in order, so the id keeps
          // the front before the back (DESIGN-VERSION-IMAGES.md).
          ..sort((a, b) {
            final byVersion = a.version.compareTo(b.version);

            return byVersion != 0 ? byVersion : a.id.compareTo(b.id);
          });

    return [for (final version in drawable) version.design!];
  }

  /// The single file a screen draws when it has room for one, or null when there is none.
  ///
  /// **The last of [artworks], which is the newest.** A screen with one square asks «ما الذي
  /// يُطبع الآن؟», and the last word in the conversation is the answer.
  CustomerDesign? get artwork => artworks.isEmpty ? null : artworks.last;

  /// Whether anything is still owed on this order.
  ///
  /// Read from [paymentStatus] rather than by comparing the two money strings: they are decimal
  /// text on purpose, and a `double.parse` here to answer a yes/no question would be the one
  /// place in the app that turned money into floating point.
  bool get isOutstanding =>
      paymentStatus == PaymentStatus.unpaid || paymentStatus == PaymentStatus.partiallyPaid;

  /// Whether the ledger holds nothing at all against this order.
  ///
  /// Parsed rather than compared to `'0.00'`: the server pads money to two places today, and a
  /// string comparison is one migration away from reading `'0.000'` as a payment. A figure it
  /// cannot read counts as *paid*, because the sentence this feeds — «أُكِّد استلام العربون ولم
  /// تُسجَّل دفعة عليه» — is an accusation, and the safer mistake is not making it.
  bool get hasNoRecordedPayment => (double.tryParse(paidAmount) ?? 1) == 0;

  /// Whether a عربون with money in it was asked for on this order.
  ///
  /// **صفر ليس عرباناً.** طلبيةٌ ابتلع خصمُها فاتورتَها تمشي طريق العربون كأي طلبية — «عربون
  /// مدفوع» هي قائمة شغل المخزن، ولا بدّ لكلّ طلبية من طريقٍ إليها — فتُركن عليه بـ`0.00`. لكن
  /// لا مال هناك يراه أحد في حساب: الخادم يردّ `can_confirm_deposit` كاذبة، ورسمُ بطاقةٍ
  /// عنوانها «العربون 0» فوق مفتاحٍ لا يُضغط شرحٌ لشيءٍ لم يحدث.
  ///
  /// Parsed rather than compared to `'0.00'`, for the reason [hasNoRecordedPayment] gives — and
  /// a figure it cannot read counts as a real عربون, so the card is shown rather than a fact
  /// hidden.
  bool get asksForADeposit =>
      depositExpectedAmount != null && (double.tryParse(depositExpectedAmount!) ?? 1) > 0;

  /// Whether any line of this order came up short.
  ///
  /// **Read off the lines, and true long after «نواقص» is behind the order.** The chase outlives
  /// the status: an order moves on while somebody is still out buying the sacks, and «هل كان
  /// عليها نواقص؟» is asked then. False on a list payload that carried no lines, which is «not
  /// asked» rather than «no» — and drawing nothing there is right, since there is nowhere to
  /// tap through to either.
  bool get hasShortages => items?.any((item) => item.hasShortage) ?? false;

  /// A discount worth showing a line for. `'0.00'` is not one.
  bool get hasDiscount => discount != '0.00';

  /// A charge worth showing a line for. `'0.00'` is not one.
  bool get hasAdditionalCost => additionalCost != '0.00';

  /// What the charge was for, as one line — «تغليف خاص — علبة كرتون مزدوجة».
  ///
  /// **The server's own Arabic for the category**, exactly as `status_label` is, joined to the
  /// note by [AdditionalCostReason.caption] — the one place that rule lives, shared with the
  /// form that says the same sentence before an order exists.
  String? get additionalCostCaption => hasAdditionalCost
      ? AdditionalCostReason.caption(
          label: additionalCostReasonLabel,
          needsNote: additionalCostReason?.needsNote ?? false,
          note: additionalCostNote,
        )
      : null;

  /// The weight as one line — «12.5 كجم» — or null on an order with none to state.
  ///
  /// Trimmed like every other quantity the app draws: the three decimals are the column's
  /// padding, not a precision anybody weighed to. See [totalWeight] for what null means.
  String? get weightLabel =>
      totalWeight == null ? null : '${groupedDecimal(totalWeight!)} كجم';

  /// Only charged when we did the design, so the server sends `'0.00'` otherwise — and to a
  /// reader without `orders.design_fee`, who never sees the line.
  bool get hasDesignFee => designFee != '0.00';

  /// The design line on the invoice and in the copied message.
  String get invoiceFee => invoiceDesignFee ?? designFee;

  bool get hasInvoiceDesignFee => invoiceFee != '0.00';

  /// A delivery that was actually charged for. An office pickup is `'0.00'`, and so is a
  /// delivery we did not bill — neither is a line on the customer's copy.
  bool get hasDeliveryPrice => deliveryPrice != '0.00';

  /// Whether we pay the courier for this order — the customer gets free delivery.
  bool get wePayDelivery => deliveryPaidBy == 'us';

  /// The name to put on the delivery line — the recipient when there is one, else the customer.
  String? get recipient => recipientName ?? customer?.name;

  /// Where it goes, as one line: «طرابلس — سوق الجمعة».
  String get destination => regionName == null ? cityName : '$cityName — $regionName';

  /// How long ago the order was taken, in words.
  ///
  /// **Coarse on purpose.** A work queue is read for "is this today's or last week's", and a
  /// card that said «منذ ٤٧ دقيقة» would be asking the reader to do arithmetic to answer that.
  /// Anything past a week gives the date instead, because "منذ ٢٣ يوماً" is a number nobody
  /// converts back into a day.
  ///
  /// Computed here rather than sent by the server: it changes every minute the screen is open,
  /// and a string baked at request time would be wrong before it was read.
  String get placedAgo {
    final at = (placedAt ?? createdAt)?.toLocal();
    if (at == null) return '';

    final elapsed = DateTime.now().difference(at);

    if (elapsed.isNegative || elapsed.inMinutes < 1) return 'الآن';
    if (elapsed.inMinutes < 60) return 'منذ ${elapsed.inMinutes} دقيقة';
    if (elapsed.inHours < 24) return 'منذ ${elapsed.inHours} ساعة';
    if (elapsed.inDays == 1) return 'أمس';
    if (elapsed.inDays < 7) return 'قبل ${elapsed.inDays} أيام';

    // Past a week «منذ» stops helping — nobody counts in twelfths of a month — so the date
    // itself takes over, in the one shape this app writes dates in.
    return at.dayLabel;
  }
}

/// Where the order is along the route it is meant to take.
///
/// **The order of [steps] is the server's, not this app's.** Which status follows which is the
/// one thing this app deliberately keeps no copy of — the same reason the action buttons are
/// drawn from `available_transitions`. A stepper built from a hard-coded list in Dart would be
/// the second copy that drifts.
/// What the carrier calls this order's parcel.
@freezed
abstract class NawrisParcelRef with _$NawrisParcelRef {
  const factory NawrisParcelRef({
    /// Their handle on the parcel, and what a customer is read over the phone.
    required String code,

    /// What is physically scanned at handover. Rarely shown; kept because it is the one
    /// identifier that survives a resend announced under a code nobody has seen.
    @JsonKey(name: 'bar_code') String? barCode,

    /// Whether it is still out there — read off `closed_at`, not off a status list.
    @JsonKey(name: 'is_open') @Default(false) bool isOpen,

    /// **The other orders in the same parcel** — empty for a parcel of one.
    ///
    /// What the screen reads to say «طرد مشترك مع …», and to warn that deleting, unlinking or
    /// re-sending the parcel from this order takes those with it: Nawris delivers or returns a
    /// parcel as a whole, so every carrier action on it is an action on all of them.
    @JsonKey(name: 'shared_with') @Default(<SharedParcelOrder>[]) List<SharedParcelOrder> sharedWith,

    /// **The last change to the order's money never reached Nawris** — the courier is still
    /// collecting [nawrisAsks] (ours, without their fee). The red line on the order, until a
    /// retry they accept or a correction at their end puts it right.
    @JsonKey(name: 'money_out_of_sync') @Default(false) bool moneyOutOfSync,
    @JsonKey(name: 'nawris_asks') String? nawrisAsks,

    /// Their refusal, in their words.
    @JsonKey(name: 'sync_error') String? syncError,

    /// Who Nawris has paying their fee, as far as we know — `recipient`, `us`, or null. When it
    /// differs from the order's own answer, our change did not reach them and the courier will
    /// charge as Nawris says.
    @JsonKey(name: 'nawris_payer') String? nawrisPayer,
  }) = _NawrisParcelRef;

  factory NawrisParcelRef.fromJson(Map<String, dynamic> json) => _$NawrisParcelRefFromJson(json);
}

/// Another order, by id and number — enough to name it and open it. Used for the orders sharing
/// a Nawris parcel, and for the links between a compensation and its original.
@freezed
abstract class SharedParcelOrder with _$SharedParcelOrder {
  const factory SharedParcelOrder({
    required int id,
    required String code,
  }) = _SharedParcelOrder;

  factory SharedParcelOrder.fromJson(Map<String, dynamic> json) =>
      _$SharedParcelOrderFromJson(json);
}

@freezed
abstract class OrderProgress with _$OrderProgress {
  const factory OrderProgress({
    @Default(<OrderStep>[]) List<OrderStep> steps,

    /// The order is somewhere real that is not on the route — a shortage, a return, a
    /// cancellation. The bar shows how far it got and stops claiming it is *on* the line.
    @JsonKey(name: 'is_detour') @Default(false) bool isDetour,
  }) = _OrderProgress;

  const OrderProgress._();

  /// Before the order has loaded, and for the list endpoint where the bar is not drawn.
  static const OrderProgress unknown = OrderProgress();

  factory OrderProgress.fromJson(Map<String, dynamic> json) => _$OrderProgressFromJson(json);

  bool get isEmpty => steps.isEmpty;
}

/// One stop on the route.
@freezed
abstract class OrderStep with _$OrderStep {
  const factory OrderStep({
    required String status,
    required String label,

    /// `done`, `current` or `upcoming`. A string rather than an enum: it is drawn, never
    /// branched on for business meaning, and a fourth state added on the server should render
    /// as neutral rather than fail to parse the order.
    required String state,
  }) = _OrderStep;

  const OrderStep._();

  factory OrderStep.fromJson(Map<String, dynamic> json) => _$OrderStepFromJson(json);

  bool get isDone => state == 'done';

  bool get isCurrent => state == 'current';
}

/// One move the order may make next, as the server offers it.
@freezed
abstract class OrderTransition with _$OrderTransition {
  const factory OrderTransition({
    @JsonKey(unknownEnumValue: OrderStatus.unknown) required OrderStatus status,
    required String label,

    /// Cancelling is the only one today. Kept beside [fields], which now carries the reason as
    /// a field of its own — this stays for the clients written before that existed.
    @JsonKey(name: 'requires_reason') @Default(false) bool requiresReason,

    /// What this move asks for, written by the server for *this* order.
    ///
    /// An order with no design step is asked for no artwork; one that already carries a version
    /// is offered another rather than made to supply one. The screen renders these and keeps no
    /// list of its own — see [TransitionField].
    @Default(<TransitionField>[]) List<TransitionField> fields,
  }) = _OrderTransition;

  const OrderTransition._();

  factory OrderTransition.fromJson(Map<String, dynamic> json) => _$OrderTransitionFromJson(json);
}

/// One line of an order, priced at what it cost on the day.
@freezed
abstract class OrderItem with _$OrderItem {
  const factory OrderItem({
    required int id,

    @JsonKey(name: 'product_id') required int productId,
    @JsonKey(name: 'product_variant_id') required int productVariantId,

    /// The snapshot, not the catalogue. A product renamed since must not rewrite this invoice.
    @JsonKey(name: 'product_name') required String productName,
    @JsonKey(name: 'variant_label') required String variantLabel,

    /// The live catalogue row behind the line, for the card that opens it.
    ///
    /// **Both null on a list payload**, which carries the lines without their products, and on a
    /// server too old to send them — so the card falls back to the snapshot above and stops
    /// advertising a picture it does not have. Never mistaken for the snapshot: a product
    /// renamed or rephotographed since shows its new face here while the invoice keeps saying
    /// what was sold.
    @JsonKey(name: 'product_code') String? productCode,
    @JsonKey(name: 'product_image') ProductImage? productImage,
    @JsonKey(name: 'pricing_unit_label') required String pricingUnitLabel,
    required String quantity,

    /// What is missing from this line, in this line's own unit. Null until somebody has counted
    /// — which is not the same as nothing being missing.
    @JsonKey(name: 'shortage_quantity') String? shortageQuantity,

    /// The same gap in the unit the **warehouse** counts — what «النواقص» chases and buys.
    ///
    /// [shortageQuantity] above is the invoice's number: it comes off [billableQuantity] and is
    /// priced per [pricingUnitLabel]. This is what will be purchased, what the shelf will
    /// receive, and what the cost layer is priced per. Neither can be computed from the other —
    /// bags weighed together have no per-bag weight — so on a line where they differ both are
    /// stated by whoever declares the shortage.
    ///
    /// Null where the two units agree, which is most lines, and means «the same number».
    @JsonKey(name: 'shortage_warehouse_quantity') String? shortageWarehouseQuantity,

    /// What the customer left on the counter, in this line's own unit.
    ///
    /// Null on every line of every order delivered whole, which is nearly all of them —
    /// «nothing recorded» rather than «nothing left», the distinction [shortageQuantity]
    /// above already makes.
    @JsonKey(name: 'undelivered_quantity') String? undeliveredQuantity,

    /// What became of it: `restocked` or `written_off`. Read off the line rather than worked
    /// out from the product's heading — re-filing a product must not rewrite a delivery
    /// recorded last March.
    @JsonKey(name: 'undelivered_disposition') String? undeliveredDisposition,

    /// The same thing in Arabic, ready to print — «أُعيد إلى المخزن» or «خسارة». Sent beside
    /// the value for the reason [pricingUnitLabel] is: the app branches on one and shows the
    /// other, and never owns the dictionary.
    @JsonKey(name: 'undelivered_disposition_label') String? undeliveredDispositionLabel,

    /// كم من المتروك وصل الرفّ فعلاً — **بوحدة المخزن**، لا بوحدة البيع التي عُدَّ بها
    /// [undeliveredQuantity] فوقه.
    ///
    /// الرقمان مختلفان كلّما اختلفت الوحدتان: «١٠٠ قطعة» تركها الزبون قد تكون «٦٫٨ كجم» على
    /// الميزان، ولا سبيل إلى اشتقاق أحدهما من الآخر — لذلك يُسأل عنه أمين المخزن ويُحفظ. اقرأه
    /// مع [stockUnitLabel].
    ///
    /// خالٍ حيث لم يرجع شيء، والمطبوع منه: تلك أكياسٌ تحمل تصميم الزبون، وصفرٌ هنا ادّعاءٌ بأن
    /// أحداً فتح الرفّ.
    @JsonKey(name: 'restocked_quantity') String? restockedQuantity,

    /// What the goods left behind cost us — **null unless they were a loss**. Bags back on the
    /// shelf cost the shop nothing, so a restocked line has no figure here at all.
    @JsonKey(name: 'delivery_loss') String? deliveryLoss,

    /// What the line is actually charged for: [quantity] less [shortageQuantity], less
    /// [undeliveredQuantity].
    ///
    /// Sent by the server rather than subtracted here, because which quantity an invoice is
    /// built on is a rule and rules live in one place — and the rule now has **two**
    /// subtrahends where it used to have one, so anything re-deriving it locally is wrong.
    /// Null only from a server too old to send it — see [pricedQuantity].
    @JsonKey(name: 'billable_quantity') String? billableQuantity,

    /// How much of the warehouse's own unit this line takes off the shelf.
    ///
    /// **Null is the ordinary case and means «نفس وحدة البيع»** — the press deducts [quantity]
    /// unchanged. A value here is the exception the scale creates: forty bags sold by the piece
    /// may weigh ten kilos together, and the shelf is counted in kilos. It is the total for the
    /// whole line, read off a scale, not a per-piece factor — a batch is weighed together, not
    /// counted.
    @JsonKey(name: 'warehouse_quantity') String? warehouseQuantity,

    /// **Null on a line nobody has priced yet**, which happens in exactly one place: a request
    /// from the app for a product the catalogue prices «حسب الطلب». The customer is never shown
    /// a price for such a product and cannot send one, so the line arrives blank and the
    /// reviewer names the figure on the move that accepts it — see `TransitionFields`.
    ///
    /// Null rather than `'0.00'` all the way down: a zero here would be a line that reads as
    /// free, and the whole point of the column being nullable is that the two are different
    /// facts. Every screen below draws [awaitingQuoteLabel] where the number would be.
    @JsonKey(name: 'unit_price') String? unitPrice,
    @JsonKey(name: 'line_total') String? lineTotal,

    /// The accrual side of [lineTotal]: what this line cost to make, split three ways and
    /// summed. **All four null until the line has reached «جاهزة»** — a line nobody has
    /// finished has no cost, which is not a cost of zero.
    @JsonKey(name: 'material_cost') String? materialCost,

    /// What that material actually cost the business, when the two are not the same number.
    ///
    /// **They differ on a printed line that bought its plain bags off an investor's shelf** at
    /// سعر السادة: [materialCost] is then what the press *paid*, which is the figure this line's
    /// own profit has to carry, and this is what the goods cost whoever financed them. Equal on
    /// every line that bought nothing, which is most of them.
    @JsonKey(name: 'material_cost_actual') String? materialCostActual,

    /// When the press bought this line's plain material off the shelf — and null on every line
    /// that did not.
    ///
    /// Set, it says the investor behind these goods has already been settled with in full: the
    /// delivery will not pay him again, and cancelling this order returns the bags to the
    /// company rather than to his deal. «استلم الزبون ما استلمش، المطبعة تتحمّل.»
    @JsonKey(name: 'stock_purchased_at') String? stockPurchasedAt,

    @JsonKey(name: 'labor_cost') String? laborCost,
    @JsonKey(name: 'overhead_cost') String? overheadCost,

    /// The three above, added up by the server. Read rather than summed here for the same reason
    /// [billableQuantity] is.
    String? cogs,

    /// The rate behind [materialCost]: what one unit off the shelf cost us.
    ///
    /// **Divided by the server, not here.** `1234.56 / 3` in Dart is `411.51999999999998`, and
    /// every other figure on this screen is a string the server chose the decimals of. Null
    /// whenever [materialCost] is.
    @JsonKey(name: 'unit_material_cost') String? unitMaterialCost,

    /// The unit [unitMaterialCost] is *per* — **the warehouse's, which need not be the one the
    /// line was sold in.** 300 bags weighed 12.5 kilos onto the order cost what those kilos
    /// cost, and «تكلفة القطعة» printed over a per-kilo rate is a wrong number, not a rounded
    /// one. Null on a payload that carries no shelf — a list, or a server too old to send it —
    /// in which case there is no per-unit figure to label either.
    @JsonKey(name: 'stock_unit_label') String? stockUnitLabel,

    /// Whether this line's shortage has to be stated twice — once for the invoice and once for
    /// the shelf.
    ///
    /// **Read, never inferred.** It depends on the stock item behind the size, two relations out
    /// and invisible to any payload the app holds; comparing [pricingUnitLabel] to
    /// [stockUnitLabel] would answer wrongly on a list payload that carries neither. Absent
    /// rather than false where the shelf was not loaded, so «the units agree» is never read out
    /// of a payload that simply never asked.
    @JsonKey(name: 'is_stocked_in_another_unit') bool? isStockedInAnotherUnit,

    /// What this line weighs in kilograms, worked out by the server — see [Order.totalWeight],
    /// which is the sum of these.
    ///
    /// **Null means there is no weight to state**, never zero: the shelf is counted in pieces,
    /// the line has not been weighed yet, or the payload did not carry the shelf at all.
    String? weight,

    /// The copy of the size's «سعر التكلفة» taken the day this order was made — what makes a
    /// later change to the catalogue leave this order alone. Null on every line we make
    /// ourselves, and **absent** for anybody without `products.view_cost`, so the screen gates
    /// on the grant rather than on the null.
    @JsonKey(name: 'unit_cost') String? unitCost,

    /// What the line cost in total, written when the vendor handed the job over («جاهزة»). Null
    /// before that: a price agreed with a vendor is not a cost incurred. Folded into [cogs] by
    /// the server, so it is read here and never added in again.
    @JsonKey(name: 'outsourcing_cost') String? outsourcingCost,

    String? notes,
  }) = _OrderItem;

  const OrderItem._();

  factory OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);

  /// Whether part of this line failed to turn up.
  ///
  /// A recorded zero is not a shortage. The server clears one to null, but a zero typed into the
  /// sheet is on screen before the round trip is — and a red «ناقص ٠» is a warning about nothing,
  /// which teaches people to stop reading warnings.
  /// Whether the shortage form must ask this line for a second figure.
  ///
  /// False on a null — a payload that did not carry the shelf cannot be read as «they differ»,
  /// and asking for a weight nobody can supply is worse than asking for one number.
  bool get needsAWarehouseShortage => isStockedInAnotherUnit ?? false;

  /// The weight to print beside the quantity — «12.5 كجم» — or null when it would add nothing.
  ///
  /// **Only on a line sold in another unit.** A line sold by the kilo already states its weight
  /// as its quantity, and «50 كجم · 50 كجم» says it twice. Trimmed like [Order.weightLabel].
  String? get weightLabel => switch ((isStockedInAnotherUnit, weight)) {
        (true, final kilos?) => '${groupedDecimal(kilos)} كجم',
        _ => null,
      };

  bool get hasShortage {
    final missing = double.tryParse(shortageQuantity ?? '') ?? 0;

    return missing > 0;
  }

  /// Whether the customer left any of this line behind.
  ///
  /// Parsed rather than compared to null, for the reason [hasShortage] is: a recorded zero is
  /// «took it all», not «left nothing».
  bool get wasPartlyLeftBehind {
    final left = double.tryParse(undeliveredQuantity ?? '') ?? 0;

    return left > 0;
  }

  /// The number the line is priced on, which is what an invoice is read for.
  ///
  /// Falls back to [quantity] rather than to zero when the server did not send a billable
  /// figure: that is a server that was charging for the whole line, and guessing otherwise would
  /// draw a free order.
  String get pricedQuantity => billableQuantity ?? quantity;

  /// Whether this line has a price at all — see [unitPrice].
  bool get isPriced => unitPrice != null;

  /// The price, for the screens an unpriced line cannot reach.
  ///
  /// **The invariant these lean on, written once here rather than as `?? '0'` scattered across
  /// six files.** A line with no price exists only on a request sitting in «بانتظار المراجعة»:
  /// the server refuses to let one leave that status, and collects the missing figures on the
  /// move that accepts it. So the partial-delivery sheet, the shortages sheet and the invoice
  /// editor — all of which live far downstream of «جديدة» — are unreachable with one.
  ///
  /// Zero is the fallback because these are *arithmetic* sites: a line drawn as worth nothing is
  /// visibly wrong to whoever is looking at it, where a thrown exception in a build would take
  /// the screen down instead. Screens that merely *display* a price use [awaitingQuoteLabel] and
  /// say the honest thing.
  String get unitPriceOrZero => unitPrice ?? '0';

  /// The line's value, under the same invariant as [unitPriceOrZero].
  String get lineTotalOrZero => lineTotal ?? '0';
}

/// One version of the artwork, and what the customer said about it.
@freezed
abstract class OrderDesign with _$OrderDesign {
  const factory OrderDesign({
    required int id,
    required int version,
    required String status,
    @JsonKey(name: 'status_label') required String statusLabel,
    @JsonKey(name: 'is_reviewed') @Default(false) bool isReviewed,

    /// The file this version points at, from the customer's library.
    ///
    /// Pointed at, never copied — so what is shown here is the same row the library shows, and
    /// `file_url` is the signed link the server minted for *this* request. Absent when the
    /// endpoint did not load the relation.
    CustomerDesign? design,

    @JsonKey(name: 'rejection_reason') String? rejectionReason,
    String? notes,

    /// «ألوان الطباعة» — **this order's copy**, taken when the version was attached, and what
    /// the press reads. Not `design.printColors`, which may have been edited since: the copy
    /// follows the library only while the order still accepts artwork.
    @JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)
    @Default(<PrintColor>[])
    List<PrintColor> printColors,

    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _OrderDesign;

  const OrderDesign._();

  factory OrderDesign.fromJson(Map<String, dynamic> json) => _$OrderDesignFromJson(json);

  bool get isApproved => status == 'approved';

  bool get isRejected => status == 'rejected';
}

/// ما يُطبع الآن من نسخ التصميم، وما سبقه — طلبُ المالك ٢٠٢٦-١٠-٢٨: «بعد ما نعدّلو يبقى حتى
/// القديم، فالمسؤول على الطباعة ما يعرفش أي منهم».
///
/// **الحاليةُ أحدثُ نسخةٍ غير مرفوضة، ومعها كلُّ نسخةٍ أُضيفت معها** — في حدود [together].
/// والمعيةُ هي الفرق كلّه: طلبيةٌ تُنشأ بتصميمين يُرفقان في اللحظة نفسها هما وجها الكيس أو الشعارُ
/// وظهره، لا مسودةٌ وتصحيحُها، فيبقيان «الحالية» كلاهما. ونسخةٌ أُضيفت بعد ذلك بساعةٍ أو بيوم تصحيحٌ،
/// فما قبلها «سابقة». على الإنتاج ٢٠٢٦-١٠-٢٨: ثلاث عشرة طلبيةً بنسختين أُرفقتا مع إنشائها في الثانية
/// نفسها، واثنتان فقط (١٤٧٠ و١٤٧٤) أُضيفت نسختُهما الثانية بعد أيام.
///
/// **والمرفوضةُ سابقةٌ دائماً**، ولا تُحتسب «أحدث»: ما رفضه العميل ليس ما يُطبع. وإن رُفضت كلُّها
/// فلا حاليةَ أصلاً — [OrderDesignVersions.current] فارغة والكلُّ في [OrderDesignVersions.previous].
///
/// الترتيبُ داخل كلٍّ منهما ترتيبُ القائمة نفسها — الخادم يرسل الأحدث أولاً.
extension OrderDesignVersions on List<OrderDesign> {
  /// كم بين نسختين لتُعدّا «أُضيفتا معاً». الإرفاقُ عند الإنشاء يقع في ثانيةٍ واحدة أو يعبر حدَّها،
  /// والتصحيحُ يأتي بعد دقائق على الأقل.
  static const together = Duration(minutes: 2);

  /// النسخُ التي تُطبع الآن.
  List<OrderDesign> get current {
    final live = where((version) => !version.isRejected).toList();

    if (live.isEmpty) return const [];

    final newest = live.reduce((a, b) => a.version >= b.version ? a : b);

    // **Rows sharing the newest number are its faces** (DESIGN-VERSION-IMAGES.md): a version
    // approved on a design ticket with three images arrives as three rows of one number, and all
    // three are what is printed — whatever their timestamps say.
    return [
      for (final version in live)
        if (identical(version, newest) ||
            version.version == newest.version ||
            _addedWith(version, newest))
          version,
    ];
  }

  /// ما سبق [current]: نسخٌ استُبدلت، والمرفوضة.
  List<OrderDesign> get previous {
    final now = current;

    return [
      for (final version in this)
        if (!now.contains(version)) version,
    ];
  }

  /// بلا وقتٍ لإحداهما لا يُحكم بالمعية: تبقى الأحدثُ وحدها حالية.
  static bool _addedWith(OrderDesign version, OrderDesign newest) {
    final at = version.createdAt;
    final newestAt = newest.createdAt;

    if (at == null || newestAt == null) return false;

    return newestAt.difference(at).abs() <= together;
  }
}

/// The member of staff behind a move.
///
/// Two fields, because two is what the timeline shows and what the API sends beside each
/// transition. Deliberately not the app's full user model: this is a name on a log line, not an
/// account somebody is about to edit, and pulling in the larger model would make the timeline
/// depend on the access feature to render a word.
@freezed
abstract class OrderActor with _$OrderActor {
  const factory OrderActor({required int id, required String name}) = _OrderActor;

  factory OrderActor.fromJson(Map<String, dynamic> json) => _$OrderActorFromJson(json);
}

/// One move the order actually made — a row on its timeline.
@freezed
abstract class OrderTransitionRecord with _$OrderTransitionRecord {
  const factory OrderTransitionRecord({
    required int id,

    /// Null exactly once per order: the row that records it being taken.
    @JsonKey(name: 'from_status_label') String? fromStatusLabel,

    /// Where the order landed, as a code — so a row can wear the status's own colour and glyph.
    ///
    /// The label beside it is what gets *printed*; this is only ever asked for the legend, and
    /// it falls back to [OrderStatus.unknown] — a status added on the server after this build
    /// shipped still reads correctly in neutral rather than failing to parse the whole order.
    @JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown)
    @Default(OrderStatus.unknown)
    OrderStatus toStatus,

    @JsonKey(name: 'to_status_label') required String toStatusLabel,

    /// What was typed when the order was moved — «العميل غيّر رأيه», «ناقص ٤٠ كيس».
    ///
    /// This is the note of a *status*, which is what «ملاحظات الطلبية» is a page of: the order's
    /// own note says what the job is, and each of these says what happened at one step of it.
    String? reason,

    /// Who moved it. Null for a move made by a console command or a seeder — the column is
    /// nullable for exactly that — and for a build of the API that did not load the relation.
    ///
    /// It is the other half of [reason]: «تم الإلغاء — العميل غيّر رأيه» is a different fact
    /// from the same sentence with a name against it, and the name is what makes the timeline
    /// answerable rather than merely readable.
    OrderActor? user,

    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _OrderTransitionRecord;

  const OrderTransitionRecord._();

  factory OrderTransitionRecord.fromJson(Map<String, dynamic> json) =>
      _$OrderTransitionRecordFromJson(json);

  bool get isOpening => fromStatusLabel == null;
}
