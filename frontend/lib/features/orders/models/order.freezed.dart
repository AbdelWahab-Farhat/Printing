// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Order {

 int get id;/// Plain digits — `'7'`. Said out loud on the phone, so it carries no letter prefix the
/// way a customer's `C7` or a product's `P7` does.
 String get code;@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus get status;/// The Arabic the server chose. Rendered as-is, so a status this build does not know still
/// reads correctly — see [OrderStatus.unknown].
@JsonKey(name: 'status_label') String get statusLabel;/// The Arabic for the road this order walks — «المسار المعتاد» أو «بدون تصميم وطباعة».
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
@JsonKey(name: 'production_flow_label') String get productionFlowLabel;/// The road itself, beside its label — read for one thing only: which bench the lines
/// already on the order belong to, so «تعديل الطلبية» can refuse a وسيط product added
/// beside ours before the server does. See [OrderFlow.isOrderedAlone].
@JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown) OrderFlow get productionFlow;/// Whether the order is finished — no move of any kind is left.
///
/// **Not the same as [isClosed], and «تم الاستلام» is why.** The customer has the bags, so
/// nothing about the order may be edited; but the money it went out to collect has not been
/// agreed yet, so it still has one move to make.
@JsonKey(name: 'is_final') bool get isFinal;/// Whether the order itself is closed to editing.
@JsonKey(name: 'is_closed') bool get isClosed;/// «مستعجلة» — what the customer asked for, not how long the order has waited.
///
/// **A field the server carries, never a judgement made here.** Deriving it from
/// [placedAt] was the alternative, and it answers a different question: an order's age
/// measures *our* delay, while this records the customer's demand. A rush job taken and
/// delivered the same morning would never reach any threshold, and an order stuck a
/// fortnight waiting for the customer to approve artwork is not urgent at all.
///
/// Defaulted for the reason [paidAmount] is: an order from a build of the API that
/// predates the column was never marked, and false is exactly what that means.
@JsonKey(name: 'is_urgent') bool get isUrgent;/// `normal` or `instant` — a booking or a counter sale (INSTANT-ORDERS-PLAN.md §2). Kept as
/// the wire string, with [orderTypeLabel] beside it, so a type this build has never heard of
/// still reads correctly.
@JsonKey(name: 'order_type') String get orderType;@JsonKey(name: 'order_type_label') String get orderTypeLabel;/// An instant order still «جديدة» past the company's late threshold (§4). Only a flag:
/// nothing is cancelled automatically.
@JsonKey(name: 'is_late') bool get isLate;/// Whether «رسالة الجاهزية» is a question this order has reached at all.
///
/// **The server's answer, not a comparison made here.** It is true from the moment the order
/// has *been* «جاهزة» and stays true afterwards — through delivery and past it — because
/// «هل أُبلِغ أصلاً؟» is asked long after the parcel has gone. A list of statuses written in
/// Dart would be a second copy of the state machine, and the copy that is forgotten the day
/// a status is added after «جاهزة».
///
/// Defaulted false, so an order from a build of the API that predates this reads as «السؤال
/// لا ينطبق» and the section is simply not drawn.
@JsonKey(name: 'ready_message_applies') bool get readyMessageApplies;/// Whether somebody has said the customer was told.
///
/// **A record of work done outside this app** — the message goes out on WhatsApp or by
/// telephone — so nothing here observes it and nothing derives it. See [readyMessageSentBy].
@JsonKey(name: 'is_ready_message_sent') bool get isReadyMessageSent;@JsonKey(name: 'ready_message_sent_at') DateTime? get readyMessageSentAt;/// Who said so. **Null on a list row** — the server sends the name with the full order only,
/// because no card shows it and a page of twenty would be a query per row.
@JsonKey(name: 'ready_message_sent_by') OrderActor? get readyMessageSentBy;/// What «نسخ الرسالة» copies, **written by the server** in the admin's wording from
/// «رسائل الزبائن». Null before dispatch.
@JsonKey(name: 'ready_message_text') String? get readyMessageText;/// Whether the order is in a return that asks for a message. The server's answer.
@JsonKey(name: 'return_message_applies') bool get returnMessageApplies;@JsonKey(name: 'is_return_message_sent') bool get isReturnMessageSent;@JsonKey(name: 'return_message_sent_at') DateTime? get returnMessageSentAt;/// Null on a list row, like [readyMessageSentBy].
@JsonKey(name: 'return_message_sent_by') OrderActor? get returnMessageSentBy;/// What «نسخ رسالة الراجع» copies — one text for the courier, another for the carrier.
@JsonKey(name: 'return_message_text') String? get returnMessageText;/// Whether the order still has something to tell its vendor. The server's answer.
@JsonKey(name: 'vendor_message_applies') bool get vendorMessageApplies;@JsonKey(name: 'is_vendor_message_sent') bool get isVendorMessageSent;@JsonKey(name: 'vendor_message_sent_at') DateTime? get vendorMessageSentAt;/// Null on a list row, like [readyMessageSentBy].
@JsonKey(name: 'vendor_message_sent_by') OrderActor? get vendorMessageSentBy;/// What «نسخ رسالة المورد» copies, written by the server: the admin's frame around the
/// order's lines and colours. Null on a list row and outside the window.
@JsonKey(name: 'vendor_message_text') String? get vendorMessageText;/// What «نسخ رسالة المندوب» copies, written by the server: the invoice number, the courier's
/// phone and the parcel code, in the admin's wording. Null until a courier is known and once
/// the order is closed — the button hides on a null. Copy only; nothing records a send.
@JsonKey(name: 'courier_message_text') String? get courierMessageText;/// What عربون was asked of the customer, and how it was to be paid. All three null on an
/// order nobody asked a deposit of, which is most of them.
@JsonKey(name: 'deposit_expected_amount') String? get depositExpectedAmount;@JsonKey(name: 'deposit_expected_method') String? get depositExpectedMethod;@JsonKey(name: 'deposit_expected_method_label') String? get depositExpectedMethodLabel;/// When the order was *said* to have been paid. Cleared if the claim is walked back.
@JsonKey(name: 'deposit_paid_at') DateTime? get depositPaidAt;/// An employee's tick that the money really landed — **a statement, not arithmetic.** It
/// gates nothing: an order at false prints, ships and settles exactly like one at true, and
/// no rule here may start reading it. See ORDER-DEPOSIT.md.
@JsonKey(name: 'is_deposit_received') bool get isDepositReceived;@JsonKey(name: 'deposit_confirmed_at') DateTime? get depositConfirmedAt;/// Whether **this** reader may tick it — and the only thing the switch is ever gated on.
///
/// The server folds two facts into it: the `orders.deposit.confirm` grant, and the rule that
/// whoever moved the order to «عربون مدفوع» may not confirm it themselves. The second is not
/// a question this app can answer — on a list row it never learns who made the claim — so
/// deriving it here would be a second, wrong opinion.
///
/// **Defaults to false, not true.** A build talking to an API that predates this greys the
/// switch, which is the safe way round.
@JsonKey(name: 'can_confirm_deposit') bool get canConfirmDeposit;/// A deposit declared paid that nobody has confirmed — the accountant's queue.
@JsonKey(name: 'awaits_deposit_confirmation') bool get awaitsDepositConfirmation;/// Who said it was paid, and who confirmed it. **Null on a list row** — the server sends
/// the names with the full order only, exactly as it does for [readyMessageSentBy].
@JsonKey(name: 'deposit_claimed_by') OrderActor? get depositClaimedBy;@JsonKey(name: 'deposit_confirmed_by') OrderActor? get depositConfirmedBy;/// Whether the customer left part of this order behind.
///
/// Derived on the server from the lines, which the list already loads, so it costs nothing
/// and arrives on **both** the list and the detail payloads. Nullable rather than defaulted
/// false: it is absent from any payload that did not load the lines, and «لم يُسأل» is not
/// «لا».
@JsonKey(name: 'is_partially_delivered') bool? get isPartiallyDelivered;/// The moves this order may make, **already narrowed to what the signed-in user may do.**
/// The screen draws exactly these buttons and no others, which is what stops it offering an
/// action the server would refuse.
@JsonKey(name: 'available_transitions') List<OrderTransition> get availableTransitions;@JsonKey(name: 'customer_id') int get customerId;@JsonKey(name: 'city_id') int get cityId;@JsonKey(name: 'design_source') String get designSource;@JsonKey(name: 'city_name') String get cityName;@JsonKey(name: 'fulfilment_type_label') String get fulfilmentTypeLabel;@JsonKey(name: 'is_office_pickup') bool get isOfficePickup;@JsonKey(name: 'design_source_label') String get designSourceLabel;@JsonKey(name: 'items_total') String get itemsTotal;/// «أجرة التصميم» — what the customer pays for the design. `'0.00'` for a reader without
/// `orders.design_fee`: employees never see it on a screen. Docs/orders/ORDER-DESIGN-FEE.md.
@JsonKey(name: 'design_fee') String get designFee;/// The design line the customer is charged, for the invoice and the copied message only —
/// sent to every reader, because the customer pays it whoever prints the invoice. Null
/// from a server older than the split, where [designFee] was that line.
@JsonKey(name: 'invoice_design_fee') String? get invoiceDesignFee;/// «تلقائية» — filled from «أجرة المصمم» when a ticket was approved, and nobody has set it
/// since. Only sent to whoever reads [designFee].
@JsonKey(name: 'design_fee_is_auto') bool get designFeeIsAuto;@JsonKey(name: 'delivery_price') String get deliveryPrice;/// Who pays the courier: `recipient` (at the door, the default) or `us`.
///
/// Defaulted for an order from a server that predates the column — every one of those
/// left delivery on the recipient. Docs/orders/DELIVERY-PAYER.md.
@JsonKey(name: 'delivery_paid_by') String get deliveryPaidBy;@JsonKey(name: 'delivery_paid_by_label') String get deliveryPaidByLabel;/// What delivery costs us: `'0.00'` while the recipient pays; the city's rate, then what
/// the carrier really kept, when we do. Already inside [grossProfit].
@JsonKey(name: 'delivery_cost') String get deliveryCost; String get discount;/// A charge added to the order that no line on it describes — «تغليف خاص»، «نقل».
///
/// **Beside the discount and never folded into it.** A total is read as «هذا ما أُضيف وهذا
/// ما خُصم», and one net figure explains neither. `'0.00'` when nothing is charged, and
/// defaulted for the reason [paidAmount] is: an order from a server that predates the
/// column was never charged, and zero is exactly what such a server means.
@JsonKey(name: 'additional_cost') String get additionalCost;/// Which of the five categories it was booked under. Null on an order with no charge.
///
/// `unknownEnumValue` rather than a `String`, now that the sheet draws all five: a sixth
/// category added on the server after this build shipped parses as
/// [AdditionalCostReason.unknown] and the order still prints the label the server sent
/// beside it, instead of failing to parse at all.
@JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown) AdditionalCostReason? get additionalCostReason;/// The server's own Arabic for that category — «تغليف خاص». Rendered as-is, never mapped
/// from the code here: a second copy of that list is the one that drifts.
@JsonKey(name: 'additional_cost_reason_label') String? get additionalCostReasonLabel;/// What was actually done, in the clerk's words. The detail, never the classification.
@JsonKey(name: 'additional_cost_note') String? get additionalCostNote;/// «طلبية تعويض» — the goods go out free: [grandTotal] is `0.00` while [itemsTotal] still
/// says what they are worth. Docs/orders/ORDER-COMPENSATION.md.
@JsonKey(name: 'is_compensation') bool get isCompensation;/// Why, as a code (`print_defect`…) and in the server's Arabic — rendered as-is.
@JsonKey(name: 'compensation_reason') String? get compensationReason;@JsonKey(name: 'compensation_reason_label') String? get compensationReasonLabel;@JsonKey(name: 'compensation_note') String? get compensationNote;/// The order this one makes good, when one was named — «تعويض عن #…».
@JsonKey(name: 'compensates_order_id') int? get compensatesOrderId;@JsonKey(name: 'compensates_order_code') String? get compensatesOrderCode;/// The compensation orders made for this one — «عُوِّضت بالطلبية #…». Order screen only.
@JsonKey(name: 'compensated_by') List<SharedParcelOrder> get compensatedBy;@JsonKey(name: 'grand_total') String get grandTotal;/// **The numbers the screen puts side by side**, every one the server's arithmetic —
/// including the subtraction. `remainingAmount` is not `grandTotal - paidAmount` computed
/// here: that would be a second answer to one question, and this one is made of doubles.
///
/// `paidAmount` is the sum of the order's ledger. It is the *entries* that are the truth;
/// this is what they add up to, which is why nothing in the app ever writes it.
///
/// Defaulted so an order fetched from a build of the API that predates payments still
/// parses — the honest value for it is zero.
@JsonKey(name: 'paid_amount') String get paidAmount;/// What was closed without being collected — the difference somebody decided not to chase.
///
/// **Beside `paidAmount`, never inside it**, so that number goes on meaning cash. Defaulted
/// for the same reason its neighbour is: an order from a server that predates write-offs has
/// had nothing written off, and zero is exactly what such a server means.
@JsonKey(name: 'written_off_amount') String get writtenOffAmount;/// What the customer paid **to the courier** for delivery, remitted to the carrier rather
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
@JsonKey(name: 'carrier_settled_amount') String get carrierSettledAmount;/// What the customer paid beyond the order — 100 handed over on 99 — and is owed back until
/// it is refunded or kept. **Never part of `paidAmount`**, so the sale stays what it cost.
/// Defaulted like its neighbours, for a server that predates it.
@JsonKey(name: 'excess_amount') String get excessAmount;/// ما دفعه الزبون فوق الطلبية وصار إيراداً — «الزائد» بجانب «المدفوع». على شاشة الطلبية وحدها:
/// صفوفُ القائمة لا تحمله، فيُقرأ صفراً هناك.
@JsonKey(name: 'excess_revenue_amount') String get excessRevenueAmount;/// What is still owed — the invoice less what was collected **and** what was forgiven.
/// **Negative on an overpaid order**, so «زائد ٥٠» can be said rather than floored away.
@JsonKey(name: 'remaining_amount') String get remainingAmount;@JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown) PaymentStatus get paymentStatus;@JsonKey(name: 'payment_status_label') String get paymentStatusLabel;/// An order that finished without its money accounted for.
///
/// Settling writes no ledger entry — nothing records a payment except the person who took
/// it — so this is the gap being surfaced rather than papered over with an entry nobody
/// made. The screen warns; somebody records what was collected; the warning goes.
@JsonKey(name: 'has_unrecorded_money') bool get hasUnrecordedMoney;/// What actually came back for the order, when it was not what the invoice said.
///
/// Null on every settlement that went to plan, deliberately: a number here always means the
/// two disagreed.
@JsonKey(name: 'collected_amount') String? get collectedAmount; Customer? get customer;@JsonKey(name: 'region_id') int? get regionId;@JsonKey(name: 'customer_shop_id') int? get customerShopId;@JsonKey(name: 'region_name') String? get regionName;/// The branch, snapshotted like the city — a customer renaming one must not rewrite where
/// an old order said it was going.
@JsonKey(name: 'customer_shop_name') String? get customerShopName;@JsonKey(name: 'recipient_name') String? get recipientName;@JsonKey(name: 'recipient_phone') String? get recipientPhone;@JsonKey(name: 'address_details') String? get addressDetails; String? get notes;@JsonKey(name: 'shipping_company') String? get shippingCompany;@JsonKey(name: 'tracking_number') String? get trackingNumber;/// The carrier's own code for the parcel this order went out in — «كود النورس».
///
/// **Not [trackingNumber], and never a substitute for it.** That one is a box somebody types
/// into; this one is what Nawris called the parcel, and it is the number said out loud when
/// a customer rings about a delivery. Null on every order that never went to a carrier, and
/// on one whose parcel is still waiting for its code — the server omits the key rather than
/// sending an empty one, so null here means «no code», never «code unknown».
@JsonKey(name: 'nawris_parcel') NawrisParcelRef? get nawrisParcel;/// The number the man holding the parcel can be reached on — what «جاري التوصيل» asks for
/// and what `OrderResource` publishes. It was read from `courier_name`, a key the server has
/// never sent, so it parsed as null on every order ever fetched.
@JsonKey(name: 'courier_phone') String? get courierPhone;@JsonKey(name: 'cancellation_reason') String? get cancellationReason;/// Where «تراجع عن الحالة» would take this order, one step back — or null when it is not on
/// offer: this user lacks `orders.status.undo`, or the timeline is not in hand.
///
/// **A status rather than a flag, because the button names its destination** («تراجع إلى
/// «X»»). The undo has nothing to choose: the server reads the order's own timeline. What it
/// reverses, asks and refuses is not here — it comes from `GET /orders/{id}/undo-status`
/// when the button is tapped, because that needs the carrier and the shortages.
@JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown) OrderStatus? get undoStatusTo;/// The Arabic the server chose for [undoStatusTo]. Rendered as-is, for the reason
/// [statusLabel] gives: a status this build has never heard of still reads correctly.
@JsonKey(name: 'undo_status_to_label') String? get undoStatusToLabel;/// The journey, in the domain's own order — see [OrderProgress].
 OrderProgress get progress;/// Whether products may still be added, removed or have their quantity changed. Open until
/// the press starts, closed from «قيد الطباعة» onwards.
@JsonKey(name: 'items_are_editable') bool get itemsAreEditable;/// "Manage order lines", described by the server: whether it opens, why not, and every box
/// of every line with its label, unit, value and lock. Null unless the reader holds
/// `orders.edit_fully` and the payload is a single order. See [LineManagement].
@JsonKey(name: 'manage_lines') LineManagement? get manageLines;/// The latest line changes made through "Manage order lines", newest first. Null on a list
/// row, which does not carry them.
@JsonKey(name: 'line_edits') List<OrderLineEdit>? get lineEdits;/// Whether saving the lines moves stock as well — true from «جاهزة للطباعة» until the
/// press, where the shelf has already been drawn. A removed product goes back on the shelf,
/// an added one comes off it, so the screen asks the grant for that move and a weight for a
/// line stocked by the kilo. See Docs/orders/ORDER-LINES-ADD-REMOVE.md.
@JsonKey(name: 'item_edits_move_stock') bool get itemEditsMoveStock;/// Whether the lines must stay on the bench they are on — ours, or a vendor's. True once
/// work has started, when the order can no longer change road, so «إضافة منتج» greys the
/// other bench out rather than letting the clerk build an edit the server refuses. False in
/// «جديدة», where swapping every product for the other bench's is a legitimate edit. The
/// server's answer — see `ResolveOrderFlow::benchIsFixed()`.
@JsonKey(name: 'bench_is_fixed') bool get benchIsFixed;/// Whether another version of the artwork may be attached.
///
/// **A different line from [itemsAreEditable], and the app keeps no copy of either.** The
/// press runs against an approved file, so the artwork settles when printing starts;
/// changing it means sending the order back to «قيد التصميم», which is a move somebody
/// makes on purpose.
@JsonKey(name: 'designs_are_editable') bool get designsAreEditable;/// Whether where it is going may still be changed.
///
/// **A third line, later than both of the others.** The lines close when the bags exist and
/// the artwork closes when the press starts, but an address stays correctable right up to
/// the moment somebody is driving to it — «جاري التوصيل» is the one open status that
/// refuses, because there the label has already left and only the label is real.
@JsonKey(name: 'destination_is_editable') bool get destinationIsEditable;/// Whether the discount may still be changed.
///
/// **The last line of all, and the only one past «تم الاستلام».** Open in every status
/// but «إلغاء تام» and «مرفوض»; on a delivered or settled order it is the only thing the
/// server accepts. Absent on an archived order, so it reads `false` there.
@JsonKey(name: 'discount_is_editable') bool get discountIsEditable;/// Whether «التوصيل على» may still be switched, for this reader — open until the courier
/// has collected, «جاري التوصيل» included.
@JsonKey(name: 'can_change_delivery_payer') bool get canChangeDeliveryPayer;/// What switching to the other side would do, in the server's words — printed above the
/// button so nobody switches without knowing what moves and what is not certain.
@JsonKey(name: 'delivery_payer_warnings') List<String> get deliveryPayerWarnings;/// Whether «طلبية تعويض» may still be switched on or off, for this reader — while the lines
/// are open, and only with `orders.compensation`.
@JsonKey(name: 'can_change_compensation') bool get canChangeCompensation;/// Whether «أجرة التصميم» may be set, for this reader — while the order is open, and only
/// with `orders.design_fee`.
@JsonKey(name: 'can_set_design_fee') bool get canSetDesignFee;/// Present on the list endpoint.
@JsonKey(name: 'items_count') int? get itemsCount;/// Present when one order was fetched.
 List<OrderItem>? get items; List<OrderDesign>? get designs; List<OrderTransitionRecord>? get transitions;/// What this order cost to produce, and what is left of the invoice after it.
///
/// **Both null until the order has reached «جاهزة»** — nothing is costed before stock
/// leaves a shelf, and «لم يُحتسب بعد» is not «صفر». [grossProfit] is derived by the server
/// from the two figures beside it and never stored, so the app reads it rather than
/// subtracting: which total the margin is taken against is a rule, and rules live in one
/// place.
@JsonKey(name: 'total_cogs') String? get totalCogs;@JsonKey(name: 'gross_profit') String? get grossProfit;/// The وسيط lines that went past «جاهزة» without a vendor cost — taken before that box was
/// required — and so leave [grossProfit] unknown until somebody records one. Only sent to a
/// holder of `products.view_cost`; empty for everybody else. See OUTSOURCED-PRODUCTS.md §6.2.
@JsonKey(name: 'lines_awaiting_vendor_cost') List<int> get linesAwaitingVendorCost;/// Which shelf this run came off, and when — both null until the order reaches «جاهزة», and
/// never rewritten after. That is later than it used to be, and deliberately: an order's
/// lines are frozen by «جاهزة» but still editable through «قيد الطباعة», so stock now leaves
/// the warehouse against quantities nobody can still change underneath it.
@JsonKey(name: 'fulfillment_warehouse_id') int? get fulfillmentWarehouseId;@JsonKey(name: 'stock_deducted_at') DateTime? get stockDeductedAt;/// Who is making it, for an order a vendor executes. Null on everything we make ourselves.
@JsonKey(name: 'vendor_id') int? get vendorId;/// The vendor's name **as this order said it**, snapshotted the way [cityName] is. A vendor
/// renamed since keeps its new name everywhere except here, which is the point of storing
/// it — show this, never a lookup.
@JsonKey(name: 'vendor_name') String? get vendorName;/// When the job went out to the vendor. Null until it does, and forever on an order that
/// never walks the وسيط road.
@JsonKey(name: 'manufacturing_started_at') DateTime? get manufacturingStartedAt;/// What the parcel weighs, in kilograms — the lines' own scale readings added up by the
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
@JsonKey(name: 'total_weight') String? get totalWeight;@JsonKey(name: 'placed_at') DateTime? get placedAt;@JsonKey(name: 'delivered_at') DateTime? get deliveredAt;@JsonKey(name: 'settled_at') DateTime? get settledAt;@JsonKey(name: 'created_at') DateTime? get createdAt;/// When the order was archived, or null while it is still in the shop.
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
@JsonKey(name: 'deleted_at') DateTime? get deletedAt;/// What deleting this order — or restoring it — would do to the warehouse, in the server's
/// own Arabic. Null on every list row; see [StockEffect] for why it is built only for an
/// order somebody actually opened, and why not one word of it is written in Dart.
@JsonKey(name: 'stock_effect') StockEffect? get stockEffect;/// Who took the order. Null on the list — the server sends it with the full order only —
/// and for an order raised by a seeder or a console command.
///
/// Read by «ملاحظات الطلبية»: the order's own note is the one note with no transition
/// behind it, and this is the closest thing anybody recorded about who wrote it.
@JsonKey(name: 'created_by') OrderActor? get createdBy;/// The bundle this order travels in, or null. The key can be missing on some endpoints,
/// which reads the same as null.
 OrderBundleRef? get bundle;/// Where this order sits in the **active** print schedule, or null. The key is sent only by
/// the order lists and the bundle; elsewhere it is missing, which reads the same.
@JsonKey(name: 'print_schedule') PrintScheduleTag? get printSchedule;/// What the press would make for this order, as decimal strings: printed lines only, shortage
/// excluded. Sent only by the print schedule's candidates list; elsewhere missing, which
/// reads the same as null.
@JsonKey(name: 'print_bags') String? get printBags;@JsonKey(name: 'print_kilos') String? get printKilos;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);

  /// Serializes this Order to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Order;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusLabel, _this.statusLabel) || other.statusLabel == _this.statusLabel)&&(identical(other.productionFlowLabel, _this.productionFlowLabel) || other.productionFlowLabel == _this.productionFlowLabel)&&(identical(other.productionFlow, _this.productionFlow) || other.productionFlow == _this.productionFlow)&&(identical(other.isFinal, _this.isFinal) || other.isFinal == _this.isFinal)&&(identical(other.isClosed, _this.isClosed) || other.isClosed == _this.isClosed)&&(identical(other.isUrgent, _this.isUrgent) || other.isUrgent == _this.isUrgent)&&(identical(other.orderType, _this.orderType) || other.orderType == _this.orderType)&&(identical(other.orderTypeLabel, _this.orderTypeLabel) || other.orderTypeLabel == _this.orderTypeLabel)&&(identical(other.isLate, _this.isLate) || other.isLate == _this.isLate)&&(identical(other.readyMessageApplies, _this.readyMessageApplies) || other.readyMessageApplies == _this.readyMessageApplies)&&(identical(other.isReadyMessageSent, _this.isReadyMessageSent) || other.isReadyMessageSent == _this.isReadyMessageSent)&&(identical(other.readyMessageSentAt, _this.readyMessageSentAt) || other.readyMessageSentAt == _this.readyMessageSentAt)&&(identical(other.readyMessageSentBy, _this.readyMessageSentBy) || other.readyMessageSentBy == _this.readyMessageSentBy)&&(identical(other.readyMessageText, _this.readyMessageText) || other.readyMessageText == _this.readyMessageText)&&(identical(other.returnMessageApplies, _this.returnMessageApplies) || other.returnMessageApplies == _this.returnMessageApplies)&&(identical(other.isReturnMessageSent, _this.isReturnMessageSent) || other.isReturnMessageSent == _this.isReturnMessageSent)&&(identical(other.returnMessageSentAt, _this.returnMessageSentAt) || other.returnMessageSentAt == _this.returnMessageSentAt)&&(identical(other.returnMessageSentBy, _this.returnMessageSentBy) || other.returnMessageSentBy == _this.returnMessageSentBy)&&(identical(other.returnMessageText, _this.returnMessageText) || other.returnMessageText == _this.returnMessageText)&&(identical(other.vendorMessageApplies, _this.vendorMessageApplies) || other.vendorMessageApplies == _this.vendorMessageApplies)&&(identical(other.isVendorMessageSent, _this.isVendorMessageSent) || other.isVendorMessageSent == _this.isVendorMessageSent)&&(identical(other.vendorMessageSentAt, _this.vendorMessageSentAt) || other.vendorMessageSentAt == _this.vendorMessageSentAt)&&(identical(other.vendorMessageSentBy, _this.vendorMessageSentBy) || other.vendorMessageSentBy == _this.vendorMessageSentBy)&&(identical(other.vendorMessageText, _this.vendorMessageText) || other.vendorMessageText == _this.vendorMessageText)&&(identical(other.courierMessageText, _this.courierMessageText) || other.courierMessageText == _this.courierMessageText)&&(identical(other.depositExpectedAmount, _this.depositExpectedAmount) || other.depositExpectedAmount == _this.depositExpectedAmount)&&(identical(other.depositExpectedMethod, _this.depositExpectedMethod) || other.depositExpectedMethod == _this.depositExpectedMethod)&&(identical(other.depositExpectedMethodLabel, _this.depositExpectedMethodLabel) || other.depositExpectedMethodLabel == _this.depositExpectedMethodLabel)&&(identical(other.depositPaidAt, _this.depositPaidAt) || other.depositPaidAt == _this.depositPaidAt)&&(identical(other.isDepositReceived, _this.isDepositReceived) || other.isDepositReceived == _this.isDepositReceived)&&(identical(other.depositConfirmedAt, _this.depositConfirmedAt) || other.depositConfirmedAt == _this.depositConfirmedAt)&&(identical(other.canConfirmDeposit, _this.canConfirmDeposit) || other.canConfirmDeposit == _this.canConfirmDeposit)&&(identical(other.awaitsDepositConfirmation, _this.awaitsDepositConfirmation) || other.awaitsDepositConfirmation == _this.awaitsDepositConfirmation)&&(identical(other.depositClaimedBy, _this.depositClaimedBy) || other.depositClaimedBy == _this.depositClaimedBy)&&(identical(other.depositConfirmedBy, _this.depositConfirmedBy) || other.depositConfirmedBy == _this.depositConfirmedBy)&&(identical(other.isPartiallyDelivered, _this.isPartiallyDelivered) || other.isPartiallyDelivered == _this.isPartiallyDelivered)&&const DeepCollectionEquality().equals(other.availableTransitions, _this.availableTransitions)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.designSource, _this.designSource) || other.designSource == _this.designSource)&&(identical(other.cityName, _this.cityName) || other.cityName == _this.cityName)&&(identical(other.fulfilmentTypeLabel, _this.fulfilmentTypeLabel) || other.fulfilmentTypeLabel == _this.fulfilmentTypeLabel)&&(identical(other.isOfficePickup, _this.isOfficePickup) || other.isOfficePickup == _this.isOfficePickup)&&(identical(other.designSourceLabel, _this.designSourceLabel) || other.designSourceLabel == _this.designSourceLabel)&&(identical(other.itemsTotal, _this.itemsTotal) || other.itemsTotal == _this.itemsTotal)&&(identical(other.designFee, _this.designFee) || other.designFee == _this.designFee)&&(identical(other.invoiceDesignFee, _this.invoiceDesignFee) || other.invoiceDesignFee == _this.invoiceDesignFee)&&(identical(other.designFeeIsAuto, _this.designFeeIsAuto) || other.designFeeIsAuto == _this.designFeeIsAuto)&&(identical(other.deliveryPrice, _this.deliveryPrice) || other.deliveryPrice == _this.deliveryPrice)&&(identical(other.deliveryPaidBy, _this.deliveryPaidBy) || other.deliveryPaidBy == _this.deliveryPaidBy)&&(identical(other.deliveryPaidByLabel, _this.deliveryPaidByLabel) || other.deliveryPaidByLabel == _this.deliveryPaidByLabel)&&(identical(other.deliveryCost, _this.deliveryCost) || other.deliveryCost == _this.deliveryCost)&&(identical(other.discount, _this.discount) || other.discount == _this.discount)&&(identical(other.additionalCost, _this.additionalCost) || other.additionalCost == _this.additionalCost)&&(identical(other.additionalCostReason, _this.additionalCostReason) || other.additionalCostReason == _this.additionalCostReason)&&(identical(other.additionalCostReasonLabel, _this.additionalCostReasonLabel) || other.additionalCostReasonLabel == _this.additionalCostReasonLabel)&&(identical(other.additionalCostNote, _this.additionalCostNote) || other.additionalCostNote == _this.additionalCostNote)&&(identical(other.isCompensation, _this.isCompensation) || other.isCompensation == _this.isCompensation)&&(identical(other.compensationReason, _this.compensationReason) || other.compensationReason == _this.compensationReason)&&(identical(other.compensationReasonLabel, _this.compensationReasonLabel) || other.compensationReasonLabel == _this.compensationReasonLabel)&&(identical(other.compensationNote, _this.compensationNote) || other.compensationNote == _this.compensationNote)&&(identical(other.compensatesOrderId, _this.compensatesOrderId) || other.compensatesOrderId == _this.compensatesOrderId)&&(identical(other.compensatesOrderCode, _this.compensatesOrderCode) || other.compensatesOrderCode == _this.compensatesOrderCode)&&const DeepCollectionEquality().equals(other.compensatedBy, _this.compensatedBy)&&(identical(other.grandTotal, _this.grandTotal) || other.grandTotal == _this.grandTotal)&&(identical(other.paidAmount, _this.paidAmount) || other.paidAmount == _this.paidAmount)&&(identical(other.writtenOffAmount, _this.writtenOffAmount) || other.writtenOffAmount == _this.writtenOffAmount)&&(identical(other.carrierSettledAmount, _this.carrierSettledAmount) || other.carrierSettledAmount == _this.carrierSettledAmount)&&(identical(other.excessAmount, _this.excessAmount) || other.excessAmount == _this.excessAmount)&&(identical(other.excessRevenueAmount, _this.excessRevenueAmount) || other.excessRevenueAmount == _this.excessRevenueAmount)&&(identical(other.remainingAmount, _this.remainingAmount) || other.remainingAmount == _this.remainingAmount)&&(identical(other.paymentStatus, _this.paymentStatus) || other.paymentStatus == _this.paymentStatus)&&(identical(other.paymentStatusLabel, _this.paymentStatusLabel) || other.paymentStatusLabel == _this.paymentStatusLabel)&&(identical(other.hasUnrecordedMoney, _this.hasUnrecordedMoney) || other.hasUnrecordedMoney == _this.hasUnrecordedMoney)&&(identical(other.collectedAmount, _this.collectedAmount) || other.collectedAmount == _this.collectedAmount)&&(identical(other.customer, _this.customer) || other.customer == _this.customer)&&(identical(other.regionId, _this.regionId) || other.regionId == _this.regionId)&&(identical(other.customerShopId, _this.customerShopId) || other.customerShopId == _this.customerShopId)&&(identical(other.regionName, _this.regionName) || other.regionName == _this.regionName)&&(identical(other.customerShopName, _this.customerShopName) || other.customerShopName == _this.customerShopName)&&(identical(other.recipientName, _this.recipientName) || other.recipientName == _this.recipientName)&&(identical(other.recipientPhone, _this.recipientPhone) || other.recipientPhone == _this.recipientPhone)&&(identical(other.addressDetails, _this.addressDetails) || other.addressDetails == _this.addressDetails)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.shippingCompany, _this.shippingCompany) || other.shippingCompany == _this.shippingCompany)&&(identical(other.trackingNumber, _this.trackingNumber) || other.trackingNumber == _this.trackingNumber)&&(identical(other.nawrisParcel, _this.nawrisParcel) || other.nawrisParcel == _this.nawrisParcel)&&(identical(other.courierPhone, _this.courierPhone) || other.courierPhone == _this.courierPhone)&&(identical(other.cancellationReason, _this.cancellationReason) || other.cancellationReason == _this.cancellationReason)&&(identical(other.undoStatusTo, _this.undoStatusTo) || other.undoStatusTo == _this.undoStatusTo)&&(identical(other.undoStatusToLabel, _this.undoStatusToLabel) || other.undoStatusToLabel == _this.undoStatusToLabel)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.itemsAreEditable, _this.itemsAreEditable) || other.itemsAreEditable == _this.itemsAreEditable)&&(identical(other.manageLines, _this.manageLines) || other.manageLines == _this.manageLines)&&const DeepCollectionEquality().equals(other.lineEdits, _this.lineEdits)&&(identical(other.itemEditsMoveStock, _this.itemEditsMoveStock) || other.itemEditsMoveStock == _this.itemEditsMoveStock)&&(identical(other.benchIsFixed, _this.benchIsFixed) || other.benchIsFixed == _this.benchIsFixed)&&(identical(other.designsAreEditable, _this.designsAreEditable) || other.designsAreEditable == _this.designsAreEditable)&&(identical(other.destinationIsEditable, _this.destinationIsEditable) || other.destinationIsEditable == _this.destinationIsEditable)&&(identical(other.discountIsEditable, _this.discountIsEditable) || other.discountIsEditable == _this.discountIsEditable)&&(identical(other.canChangeDeliveryPayer, _this.canChangeDeliveryPayer) || other.canChangeDeliveryPayer == _this.canChangeDeliveryPayer)&&const DeepCollectionEquality().equals(other.deliveryPayerWarnings, _this.deliveryPayerWarnings)&&(identical(other.canChangeCompensation, _this.canChangeCompensation) || other.canChangeCompensation == _this.canChangeCompensation)&&(identical(other.canSetDesignFee, _this.canSetDesignFee) || other.canSetDesignFee == _this.canSetDesignFee)&&(identical(other.itemsCount, _this.itemsCount) || other.itemsCount == _this.itemsCount)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.designs, _this.designs)&&const DeepCollectionEquality().equals(other.transitions, _this.transitions)&&(identical(other.totalCogs, _this.totalCogs) || other.totalCogs == _this.totalCogs)&&(identical(other.grossProfit, _this.grossProfit) || other.grossProfit == _this.grossProfit)&&const DeepCollectionEquality().equals(other.linesAwaitingVendorCost, _this.linesAwaitingVendorCost)&&(identical(other.fulfillmentWarehouseId, _this.fulfillmentWarehouseId) || other.fulfillmentWarehouseId == _this.fulfillmentWarehouseId)&&(identical(other.stockDeductedAt, _this.stockDeductedAt) || other.stockDeductedAt == _this.stockDeductedAt)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.vendorName, _this.vendorName) || other.vendorName == _this.vendorName)&&(identical(other.manufacturingStartedAt, _this.manufacturingStartedAt) || other.manufacturingStartedAt == _this.manufacturingStartedAt)&&(identical(other.totalWeight, _this.totalWeight) || other.totalWeight == _this.totalWeight)&&(identical(other.placedAt, _this.placedAt) || other.placedAt == _this.placedAt)&&(identical(other.deliveredAt, _this.deliveredAt) || other.deliveredAt == _this.deliveredAt)&&(identical(other.settledAt, _this.settledAt) || other.settledAt == _this.settledAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.stockEffect, _this.stockEffect) || other.stockEffect == _this.stockEffect)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.bundle, _this.bundle) || other.bundle == _this.bundle)&&(identical(other.printSchedule, _this.printSchedule) || other.printSchedule == _this.printSchedule)&&(identical(other.printBags, _this.printBags) || other.printBags == _this.printBags)&&(identical(other.printKilos, _this.printKilos) || other.printKilos == _this.printKilos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Order;
  return Object.hashAll([runtimeType,_this.id,_this.code,_this.status,_this.statusLabel,_this.productionFlowLabel,_this.productionFlow,_this.isFinal,_this.isClosed,_this.isUrgent,_this.orderType,_this.orderTypeLabel,_this.isLate,_this.readyMessageApplies,_this.isReadyMessageSent,_this.readyMessageSentAt,_this.readyMessageSentBy,_this.readyMessageText,_this.returnMessageApplies,_this.isReturnMessageSent,_this.returnMessageSentAt,_this.returnMessageSentBy,_this.returnMessageText,_this.vendorMessageApplies,_this.isVendorMessageSent,_this.vendorMessageSentAt,_this.vendorMessageSentBy,_this.vendorMessageText,_this.courierMessageText,_this.depositExpectedAmount,_this.depositExpectedMethod,_this.depositExpectedMethodLabel,_this.depositPaidAt,_this.isDepositReceived,_this.depositConfirmedAt,_this.canConfirmDeposit,_this.awaitsDepositConfirmation,_this.depositClaimedBy,_this.depositConfirmedBy,_this.isPartiallyDelivered,const DeepCollectionEquality().hash(_this.availableTransitions),_this.customerId,_this.cityId,_this.designSource,_this.cityName,_this.fulfilmentTypeLabel,_this.isOfficePickup,_this.designSourceLabel,_this.itemsTotal,_this.designFee,_this.invoiceDesignFee,_this.designFeeIsAuto,_this.deliveryPrice,_this.deliveryPaidBy,_this.deliveryPaidByLabel,_this.deliveryCost,_this.discount,_this.additionalCost,_this.additionalCostReason,_this.additionalCostReasonLabel,_this.additionalCostNote,_this.isCompensation,_this.compensationReason,_this.compensationReasonLabel,_this.compensationNote,_this.compensatesOrderId,_this.compensatesOrderCode,const DeepCollectionEquality().hash(_this.compensatedBy),_this.grandTotal,_this.paidAmount,_this.writtenOffAmount,_this.carrierSettledAmount,_this.excessAmount,_this.excessRevenueAmount,_this.remainingAmount,_this.paymentStatus,_this.paymentStatusLabel,_this.hasUnrecordedMoney,_this.collectedAmount,_this.customer,_this.regionId,_this.customerShopId,_this.regionName,_this.customerShopName,_this.recipientName,_this.recipientPhone,_this.addressDetails,_this.notes,_this.shippingCompany,_this.trackingNumber,_this.nawrisParcel,_this.courierPhone,_this.cancellationReason,_this.undoStatusTo,_this.undoStatusToLabel,_this.progress,_this.itemsAreEditable,_this.manageLines,const DeepCollectionEquality().hash(_this.lineEdits),_this.itemEditsMoveStock,_this.benchIsFixed,_this.designsAreEditable,_this.destinationIsEditable,_this.discountIsEditable,_this.canChangeDeliveryPayer,const DeepCollectionEquality().hash(_this.deliveryPayerWarnings),_this.canChangeCompensation,_this.canSetDesignFee,_this.itemsCount,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.designs),const DeepCollectionEquality().hash(_this.transitions),_this.totalCogs,_this.grossProfit,const DeepCollectionEquality().hash(_this.linesAwaitingVendorCost),_this.fulfillmentWarehouseId,_this.stockDeductedAt,_this.vendorId,_this.vendorName,_this.manufacturingStartedAt,_this.totalWeight,_this.placedAt,_this.deliveredAt,_this.settledAt,_this.createdAt,_this.deletedAt,_this.stockEffect,_this.createdBy,_this.bundle,_this.printSchedule,_this.printBags,_this.printKilos]);
}

@override
String toString() {
  final _this = this as Order;
  return 'Order(id: ${_this.id}, code: ${_this.code}, status: ${_this.status}, statusLabel: ${_this.statusLabel}, productionFlowLabel: ${_this.productionFlowLabel}, productionFlow: ${_this.productionFlow}, isFinal: ${_this.isFinal}, isClosed: ${_this.isClosed}, isUrgent: ${_this.isUrgent}, orderType: ${_this.orderType}, orderTypeLabel: ${_this.orderTypeLabel}, isLate: ${_this.isLate}, readyMessageApplies: ${_this.readyMessageApplies}, isReadyMessageSent: ${_this.isReadyMessageSent}, readyMessageSentAt: ${_this.readyMessageSentAt}, readyMessageSentBy: ${_this.readyMessageSentBy}, readyMessageText: ${_this.readyMessageText}, returnMessageApplies: ${_this.returnMessageApplies}, isReturnMessageSent: ${_this.isReturnMessageSent}, returnMessageSentAt: ${_this.returnMessageSentAt}, returnMessageSentBy: ${_this.returnMessageSentBy}, returnMessageText: ${_this.returnMessageText}, vendorMessageApplies: ${_this.vendorMessageApplies}, isVendorMessageSent: ${_this.isVendorMessageSent}, vendorMessageSentAt: ${_this.vendorMessageSentAt}, vendorMessageSentBy: ${_this.vendorMessageSentBy}, vendorMessageText: ${_this.vendorMessageText}, courierMessageText: ${_this.courierMessageText}, depositExpectedAmount: ${_this.depositExpectedAmount}, depositExpectedMethod: ${_this.depositExpectedMethod}, depositExpectedMethodLabel: ${_this.depositExpectedMethodLabel}, depositPaidAt: ${_this.depositPaidAt}, isDepositReceived: ${_this.isDepositReceived}, depositConfirmedAt: ${_this.depositConfirmedAt}, canConfirmDeposit: ${_this.canConfirmDeposit}, awaitsDepositConfirmation: ${_this.awaitsDepositConfirmation}, depositClaimedBy: ${_this.depositClaimedBy}, depositConfirmedBy: ${_this.depositConfirmedBy}, isPartiallyDelivered: ${_this.isPartiallyDelivered}, availableTransitions: ${_this.availableTransitions}, customerId: ${_this.customerId}, cityId: ${_this.cityId}, designSource: ${_this.designSource}, cityName: ${_this.cityName}, fulfilmentTypeLabel: ${_this.fulfilmentTypeLabel}, isOfficePickup: ${_this.isOfficePickup}, designSourceLabel: ${_this.designSourceLabel}, itemsTotal: ${_this.itemsTotal}, designFee: ${_this.designFee}, invoiceDesignFee: ${_this.invoiceDesignFee}, designFeeIsAuto: ${_this.designFeeIsAuto}, deliveryPrice: ${_this.deliveryPrice}, deliveryPaidBy: ${_this.deliveryPaidBy}, deliveryPaidByLabel: ${_this.deliveryPaidByLabel}, deliveryCost: ${_this.deliveryCost}, discount: ${_this.discount}, additionalCost: ${_this.additionalCost}, additionalCostReason: ${_this.additionalCostReason}, additionalCostReasonLabel: ${_this.additionalCostReasonLabel}, additionalCostNote: ${_this.additionalCostNote}, isCompensation: ${_this.isCompensation}, compensationReason: ${_this.compensationReason}, compensationReasonLabel: ${_this.compensationReasonLabel}, compensationNote: ${_this.compensationNote}, compensatesOrderId: ${_this.compensatesOrderId}, compensatesOrderCode: ${_this.compensatesOrderCode}, compensatedBy: ${_this.compensatedBy}, grandTotal: ${_this.grandTotal}, paidAmount: ${_this.paidAmount}, writtenOffAmount: ${_this.writtenOffAmount}, carrierSettledAmount: ${_this.carrierSettledAmount}, excessAmount: ${_this.excessAmount}, excessRevenueAmount: ${_this.excessRevenueAmount}, remainingAmount: ${_this.remainingAmount}, paymentStatus: ${_this.paymentStatus}, paymentStatusLabel: ${_this.paymentStatusLabel}, hasUnrecordedMoney: ${_this.hasUnrecordedMoney}, collectedAmount: ${_this.collectedAmount}, customer: ${_this.customer}, regionId: ${_this.regionId}, customerShopId: ${_this.customerShopId}, regionName: ${_this.regionName}, customerShopName: ${_this.customerShopName}, recipientName: ${_this.recipientName}, recipientPhone: ${_this.recipientPhone}, addressDetails: ${_this.addressDetails}, notes: ${_this.notes}, shippingCompany: ${_this.shippingCompany}, trackingNumber: ${_this.trackingNumber}, nawrisParcel: ${_this.nawrisParcel}, courierPhone: ${_this.courierPhone}, cancellationReason: ${_this.cancellationReason}, undoStatusTo: ${_this.undoStatusTo}, undoStatusToLabel: ${_this.undoStatusToLabel}, progress: ${_this.progress}, itemsAreEditable: ${_this.itemsAreEditable}, manageLines: ${_this.manageLines}, lineEdits: ${_this.lineEdits}, itemEditsMoveStock: ${_this.itemEditsMoveStock}, benchIsFixed: ${_this.benchIsFixed}, designsAreEditable: ${_this.designsAreEditable}, destinationIsEditable: ${_this.destinationIsEditable}, discountIsEditable: ${_this.discountIsEditable}, canChangeDeliveryPayer: ${_this.canChangeDeliveryPayer}, deliveryPayerWarnings: ${_this.deliveryPayerWarnings}, canChangeCompensation: ${_this.canChangeCompensation}, canSetDesignFee: ${_this.canSetDesignFee}, itemsCount: ${_this.itemsCount}, items: ${_this.items}, designs: ${_this.designs}, transitions: ${_this.transitions}, totalCogs: ${_this.totalCogs}, grossProfit: ${_this.grossProfit}, linesAwaitingVendorCost: ${_this.linesAwaitingVendorCost}, fulfillmentWarehouseId: ${_this.fulfillmentWarehouseId}, stockDeductedAt: ${_this.stockDeductedAt}, vendorId: ${_this.vendorId}, vendorName: ${_this.vendorName}, manufacturingStartedAt: ${_this.manufacturingStartedAt}, totalWeight: ${_this.totalWeight}, placedAt: ${_this.placedAt}, deliveredAt: ${_this.deliveredAt}, settledAt: ${_this.settledAt}, createdAt: ${_this.createdAt}, deletedAt: ${_this.deletedAt}, stockEffect: ${_this.stockEffect}, createdBy: ${_this.createdBy}, bundle: ${_this.bundle}, printSchedule: ${_this.printSchedule}, printBags: ${_this.printBags}, printKilos: ${_this.printKilos})';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 int id, String code,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'production_flow_label') String productionFlowLabel,@JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown) OrderFlow productionFlow,@JsonKey(name: 'is_final') bool isFinal,@JsonKey(name: 'is_closed') bool isClosed,@JsonKey(name: 'is_urgent') bool isUrgent,@JsonKey(name: 'order_type') String orderType,@JsonKey(name: 'order_type_label') String orderTypeLabel,@JsonKey(name: 'is_late') bool isLate,@JsonKey(name: 'ready_message_applies') bool readyMessageApplies,@JsonKey(name: 'is_ready_message_sent') bool isReadyMessageSent,@JsonKey(name: 'ready_message_sent_at') DateTime? readyMessageSentAt,@JsonKey(name: 'ready_message_sent_by') OrderActor? readyMessageSentBy,@JsonKey(name: 'ready_message_text') String? readyMessageText,@JsonKey(name: 'return_message_applies') bool returnMessageApplies,@JsonKey(name: 'is_return_message_sent') bool isReturnMessageSent,@JsonKey(name: 'return_message_sent_at') DateTime? returnMessageSentAt,@JsonKey(name: 'return_message_sent_by') OrderActor? returnMessageSentBy,@JsonKey(name: 'return_message_text') String? returnMessageText,@JsonKey(name: 'vendor_message_applies') bool vendorMessageApplies,@JsonKey(name: 'is_vendor_message_sent') bool isVendorMessageSent,@JsonKey(name: 'vendor_message_sent_at') DateTime? vendorMessageSentAt,@JsonKey(name: 'vendor_message_sent_by') OrderActor? vendorMessageSentBy,@JsonKey(name: 'vendor_message_text') String? vendorMessageText,@JsonKey(name: 'courier_message_text') String? courierMessageText,@JsonKey(name: 'deposit_expected_amount') String? depositExpectedAmount,@JsonKey(name: 'deposit_expected_method') String? depositExpectedMethod,@JsonKey(name: 'deposit_expected_method_label') String? depositExpectedMethodLabel,@JsonKey(name: 'deposit_paid_at') DateTime? depositPaidAt,@JsonKey(name: 'is_deposit_received') bool isDepositReceived,@JsonKey(name: 'deposit_confirmed_at') DateTime? depositConfirmedAt,@JsonKey(name: 'can_confirm_deposit') bool canConfirmDeposit,@JsonKey(name: 'awaits_deposit_confirmation') bool awaitsDepositConfirmation,@JsonKey(name: 'deposit_claimed_by') OrderActor? depositClaimedBy,@JsonKey(name: 'deposit_confirmed_by') OrderActor? depositConfirmedBy,@JsonKey(name: 'is_partially_delivered') bool? isPartiallyDelivered,@JsonKey(name: 'available_transitions') List<OrderTransition> availableTransitions,@JsonKey(name: 'customer_id') int customerId,@JsonKey(name: 'city_id') int cityId,@JsonKey(name: 'design_source') String designSource,@JsonKey(name: 'city_name') String cityName,@JsonKey(name: 'fulfilment_type_label') String fulfilmentTypeLabel,@JsonKey(name: 'is_office_pickup') bool isOfficePickup,@JsonKey(name: 'design_source_label') String designSourceLabel,@JsonKey(name: 'items_total') String itemsTotal,@JsonKey(name: 'design_fee') String designFee,@JsonKey(name: 'invoice_design_fee') String? invoiceDesignFee,@JsonKey(name: 'design_fee_is_auto') bool designFeeIsAuto,@JsonKey(name: 'delivery_price') String deliveryPrice,@JsonKey(name: 'delivery_paid_by') String deliveryPaidBy,@JsonKey(name: 'delivery_paid_by_label') String deliveryPaidByLabel,@JsonKey(name: 'delivery_cost') String deliveryCost, String discount,@JsonKey(name: 'additional_cost') String additionalCost,@JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown) AdditionalCostReason? additionalCostReason,@JsonKey(name: 'additional_cost_reason_label') String? additionalCostReasonLabel,@JsonKey(name: 'additional_cost_note') String? additionalCostNote,@JsonKey(name: 'is_compensation') bool isCompensation,@JsonKey(name: 'compensation_reason') String? compensationReason,@JsonKey(name: 'compensation_reason_label') String? compensationReasonLabel,@JsonKey(name: 'compensation_note') String? compensationNote,@JsonKey(name: 'compensates_order_id') int? compensatesOrderId,@JsonKey(name: 'compensates_order_code') String? compensatesOrderCode,@JsonKey(name: 'compensated_by') List<SharedParcelOrder> compensatedBy,@JsonKey(name: 'grand_total') String grandTotal,@JsonKey(name: 'paid_amount') String paidAmount,@JsonKey(name: 'written_off_amount') String writtenOffAmount,@JsonKey(name: 'carrier_settled_amount') String carrierSettledAmount,@JsonKey(name: 'excess_amount') String excessAmount,@JsonKey(name: 'excess_revenue_amount') String excessRevenueAmount,@JsonKey(name: 'remaining_amount') String remainingAmount,@JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown) PaymentStatus paymentStatus,@JsonKey(name: 'payment_status_label') String paymentStatusLabel,@JsonKey(name: 'has_unrecorded_money') bool hasUnrecordedMoney,@JsonKey(name: 'collected_amount') String? collectedAmount, Customer? customer,@JsonKey(name: 'region_id') int? regionId,@JsonKey(name: 'customer_shop_id') int? customerShopId,@JsonKey(name: 'region_name') String? regionName,@JsonKey(name: 'customer_shop_name') String? customerShopName,@JsonKey(name: 'recipient_name') String? recipientName,@JsonKey(name: 'recipient_phone') String? recipientPhone,@JsonKey(name: 'address_details') String? addressDetails, String? notes,@JsonKey(name: 'shipping_company') String? shippingCompany,@JsonKey(name: 'tracking_number') String? trackingNumber,@JsonKey(name: 'nawris_parcel') NawrisParcelRef? nawrisParcel,@JsonKey(name: 'courier_phone') String? courierPhone,@JsonKey(name: 'cancellation_reason') String? cancellationReason,@JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown) OrderStatus? undoStatusTo,@JsonKey(name: 'undo_status_to_label') String? undoStatusToLabel, OrderProgress progress,@JsonKey(name: 'items_are_editable') bool itemsAreEditable,@JsonKey(name: 'manage_lines') LineManagement? manageLines,@JsonKey(name: 'line_edits') List<OrderLineEdit>? lineEdits,@JsonKey(name: 'item_edits_move_stock') bool itemEditsMoveStock,@JsonKey(name: 'bench_is_fixed') bool benchIsFixed,@JsonKey(name: 'designs_are_editable') bool designsAreEditable,@JsonKey(name: 'destination_is_editable') bool destinationIsEditable,@JsonKey(name: 'discount_is_editable') bool discountIsEditable,@JsonKey(name: 'can_change_delivery_payer') bool canChangeDeliveryPayer,@JsonKey(name: 'delivery_payer_warnings') List<String> deliveryPayerWarnings,@JsonKey(name: 'can_change_compensation') bool canChangeCompensation,@JsonKey(name: 'can_set_design_fee') bool canSetDesignFee,@JsonKey(name: 'items_count') int? itemsCount, List<OrderItem>? items, List<OrderDesign>? designs, List<OrderTransitionRecord>? transitions,@JsonKey(name: 'total_cogs') String? totalCogs,@JsonKey(name: 'gross_profit') String? grossProfit,@JsonKey(name: 'lines_awaiting_vendor_cost') List<int> linesAwaitingVendorCost,@JsonKey(name: 'fulfillment_warehouse_id') int? fulfillmentWarehouseId,@JsonKey(name: 'stock_deducted_at') DateTime? stockDeductedAt,@JsonKey(name: 'vendor_id') int? vendorId,@JsonKey(name: 'vendor_name') String? vendorName,@JsonKey(name: 'manufacturing_started_at') DateTime? manufacturingStartedAt,@JsonKey(name: 'total_weight') String? totalWeight,@JsonKey(name: 'placed_at') DateTime? placedAt,@JsonKey(name: 'delivered_at') DateTime? deliveredAt,@JsonKey(name: 'settled_at') DateTime? settledAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'deleted_at') DateTime? deletedAt,@JsonKey(name: 'stock_effect') StockEffect? stockEffect,@JsonKey(name: 'created_by') OrderActor? createdBy, OrderBundleRef? bundle,@JsonKey(name: 'print_schedule') PrintScheduleTag? printSchedule,@JsonKey(name: 'print_bags') String? printBags,@JsonKey(name: 'print_kilos') String? printKilos
});


$OrderActorCopyWith<$Res>? get readyMessageSentBy;$OrderActorCopyWith<$Res>? get returnMessageSentBy;$OrderActorCopyWith<$Res>? get vendorMessageSentBy;$OrderActorCopyWith<$Res>? get depositClaimedBy;$OrderActorCopyWith<$Res>? get depositConfirmedBy;$CustomerCopyWith<$Res>? get customer;$NawrisParcelRefCopyWith<$Res>? get nawrisParcel;$OrderProgressCopyWith<$Res> get progress;$LineManagementCopyWith<$Res>? get manageLines;$StockEffectCopyWith<$Res>? get stockEffect;$OrderActorCopyWith<$Res>? get createdBy;$OrderBundleRefCopyWith<$Res>? get bundle;$PrintScheduleTagCopyWith<$Res>? get printSchedule;

}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? status = null,Object? statusLabel = null,Object? productionFlowLabel = null,Object? productionFlow = null,Object? isFinal = null,Object? isClosed = null,Object? isUrgent = null,Object? orderType = null,Object? orderTypeLabel = null,Object? isLate = null,Object? readyMessageApplies = null,Object? isReadyMessageSent = null,Object? readyMessageSentAt = freezed,Object? readyMessageSentBy = freezed,Object? readyMessageText = freezed,Object? returnMessageApplies = null,Object? isReturnMessageSent = null,Object? returnMessageSentAt = freezed,Object? returnMessageSentBy = freezed,Object? returnMessageText = freezed,Object? vendorMessageApplies = null,Object? isVendorMessageSent = null,Object? vendorMessageSentAt = freezed,Object? vendorMessageSentBy = freezed,Object? vendorMessageText = freezed,Object? courierMessageText = freezed,Object? depositExpectedAmount = freezed,Object? depositExpectedMethod = freezed,Object? depositExpectedMethodLabel = freezed,Object? depositPaidAt = freezed,Object? isDepositReceived = null,Object? depositConfirmedAt = freezed,Object? canConfirmDeposit = null,Object? awaitsDepositConfirmation = null,Object? depositClaimedBy = freezed,Object? depositConfirmedBy = freezed,Object? isPartiallyDelivered = freezed,Object? availableTransitions = null,Object? customerId = null,Object? cityId = null,Object? designSource = null,Object? cityName = null,Object? fulfilmentTypeLabel = null,Object? isOfficePickup = null,Object? designSourceLabel = null,Object? itemsTotal = null,Object? designFee = null,Object? invoiceDesignFee = freezed,Object? designFeeIsAuto = null,Object? deliveryPrice = null,Object? deliveryPaidBy = null,Object? deliveryPaidByLabel = null,Object? deliveryCost = null,Object? discount = null,Object? additionalCost = null,Object? additionalCostReason = freezed,Object? additionalCostReasonLabel = freezed,Object? additionalCostNote = freezed,Object? isCompensation = null,Object? compensationReason = freezed,Object? compensationReasonLabel = freezed,Object? compensationNote = freezed,Object? compensatesOrderId = freezed,Object? compensatesOrderCode = freezed,Object? compensatedBy = null,Object? grandTotal = null,Object? paidAmount = null,Object? writtenOffAmount = null,Object? carrierSettledAmount = null,Object? excessAmount = null,Object? excessRevenueAmount = null,Object? remainingAmount = null,Object? paymentStatus = null,Object? paymentStatusLabel = null,Object? hasUnrecordedMoney = null,Object? collectedAmount = freezed,Object? customer = freezed,Object? regionId = freezed,Object? customerShopId = freezed,Object? regionName = freezed,Object? customerShopName = freezed,Object? recipientName = freezed,Object? recipientPhone = freezed,Object? addressDetails = freezed,Object? notes = freezed,Object? shippingCompany = freezed,Object? trackingNumber = freezed,Object? nawrisParcel = freezed,Object? courierPhone = freezed,Object? cancellationReason = freezed,Object? undoStatusTo = freezed,Object? undoStatusToLabel = freezed,Object? progress = null,Object? itemsAreEditable = null,Object? manageLines = freezed,Object? lineEdits = freezed,Object? itemEditsMoveStock = null,Object? benchIsFixed = null,Object? designsAreEditable = null,Object? destinationIsEditable = null,Object? discountIsEditable = null,Object? canChangeDeliveryPayer = null,Object? deliveryPayerWarnings = null,Object? canChangeCompensation = null,Object? canSetDesignFee = null,Object? itemsCount = freezed,Object? items = freezed,Object? designs = freezed,Object? transitions = freezed,Object? totalCogs = freezed,Object? grossProfit = freezed,Object? linesAwaitingVendorCost = null,Object? fulfillmentWarehouseId = freezed,Object? stockDeductedAt = freezed,Object? vendorId = freezed,Object? vendorName = freezed,Object? manufacturingStartedAt = freezed,Object? totalWeight = freezed,Object? placedAt = freezed,Object? deliveredAt = freezed,Object? settledAt = freezed,Object? createdAt = freezed,Object? deletedAt = freezed,Object? stockEffect = freezed,Object? createdBy = freezed,Object? bundle = freezed,Object? printSchedule = freezed,Object? printBags = freezed,Object? printKilos = freezed,}) {
  return _then(Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,productionFlowLabel: null == productionFlowLabel ? _self.productionFlowLabel : productionFlowLabel // ignore: cast_nullable_to_non_nullable
as String,productionFlow: null == productionFlow ? _self.productionFlow : productionFlow // ignore: cast_nullable_to_non_nullable
as OrderFlow,isFinal: null == isFinal ? _self.isFinal : isFinal // ignore: cast_nullable_to_non_nullable
as bool,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,isUrgent: null == isUrgent ? _self.isUrgent : isUrgent // ignore: cast_nullable_to_non_nullable
as bool,orderType: null == orderType ? _self.orderType : orderType // ignore: cast_nullable_to_non_nullable
as String,orderTypeLabel: null == orderTypeLabel ? _self.orderTypeLabel : orderTypeLabel // ignore: cast_nullable_to_non_nullable
as String,isLate: null == isLate ? _self.isLate : isLate // ignore: cast_nullable_to_non_nullable
as bool,readyMessageApplies: null == readyMessageApplies ? _self.readyMessageApplies : readyMessageApplies // ignore: cast_nullable_to_non_nullable
as bool,isReadyMessageSent: null == isReadyMessageSent ? _self.isReadyMessageSent : isReadyMessageSent // ignore: cast_nullable_to_non_nullable
as bool,readyMessageSentAt: freezed == readyMessageSentAt ? _self.readyMessageSentAt : readyMessageSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,readyMessageSentBy: freezed == readyMessageSentBy ? _self.readyMessageSentBy : readyMessageSentBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,readyMessageText: freezed == readyMessageText ? _self.readyMessageText : readyMessageText // ignore: cast_nullable_to_non_nullable
as String?,returnMessageApplies: null == returnMessageApplies ? _self.returnMessageApplies : returnMessageApplies // ignore: cast_nullable_to_non_nullable
as bool,isReturnMessageSent: null == isReturnMessageSent ? _self.isReturnMessageSent : isReturnMessageSent // ignore: cast_nullable_to_non_nullable
as bool,returnMessageSentAt: freezed == returnMessageSentAt ? _self.returnMessageSentAt : returnMessageSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,returnMessageSentBy: freezed == returnMessageSentBy ? _self.returnMessageSentBy : returnMessageSentBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,returnMessageText: freezed == returnMessageText ? _self.returnMessageText : returnMessageText // ignore: cast_nullable_to_non_nullable
as String?,vendorMessageApplies: null == vendorMessageApplies ? _self.vendorMessageApplies : vendorMessageApplies // ignore: cast_nullable_to_non_nullable
as bool,isVendorMessageSent: null == isVendorMessageSent ? _self.isVendorMessageSent : isVendorMessageSent // ignore: cast_nullable_to_non_nullable
as bool,vendorMessageSentAt: freezed == vendorMessageSentAt ? _self.vendorMessageSentAt : vendorMessageSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vendorMessageSentBy: freezed == vendorMessageSentBy ? _self.vendorMessageSentBy : vendorMessageSentBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,vendorMessageText: freezed == vendorMessageText ? _self.vendorMessageText : vendorMessageText // ignore: cast_nullable_to_non_nullable
as String?,courierMessageText: freezed == courierMessageText ? _self.courierMessageText : courierMessageText // ignore: cast_nullable_to_non_nullable
as String?,depositExpectedAmount: freezed == depositExpectedAmount ? _self.depositExpectedAmount : depositExpectedAmount // ignore: cast_nullable_to_non_nullable
as String?,depositExpectedMethod: freezed == depositExpectedMethod ? _self.depositExpectedMethod : depositExpectedMethod // ignore: cast_nullable_to_non_nullable
as String?,depositExpectedMethodLabel: freezed == depositExpectedMethodLabel ? _self.depositExpectedMethodLabel : depositExpectedMethodLabel // ignore: cast_nullable_to_non_nullable
as String?,depositPaidAt: freezed == depositPaidAt ? _self.depositPaidAt : depositPaidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDepositReceived: null == isDepositReceived ? _self.isDepositReceived : isDepositReceived // ignore: cast_nullable_to_non_nullable
as bool,depositConfirmedAt: freezed == depositConfirmedAt ? _self.depositConfirmedAt : depositConfirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canConfirmDeposit: null == canConfirmDeposit ? _self.canConfirmDeposit : canConfirmDeposit // ignore: cast_nullable_to_non_nullable
as bool,awaitsDepositConfirmation: null == awaitsDepositConfirmation ? _self.awaitsDepositConfirmation : awaitsDepositConfirmation // ignore: cast_nullable_to_non_nullable
as bool,depositClaimedBy: freezed == depositClaimedBy ? _self.depositClaimedBy : depositClaimedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,depositConfirmedBy: freezed == depositConfirmedBy ? _self.depositConfirmedBy : depositConfirmedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,isPartiallyDelivered: freezed == isPartiallyDelivered ? _self.isPartiallyDelivered : isPartiallyDelivered // ignore: cast_nullable_to_non_nullable
as bool?,availableTransitions: null == availableTransitions ? _self.availableTransitions : availableTransitions // ignore: cast_nullable_to_non_nullable
as List<OrderTransition>,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int,designSource: null == designSource ? _self.designSource : designSource // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,fulfilmentTypeLabel: null == fulfilmentTypeLabel ? _self.fulfilmentTypeLabel : fulfilmentTypeLabel // ignore: cast_nullable_to_non_nullable
as String,isOfficePickup: null == isOfficePickup ? _self.isOfficePickup : isOfficePickup // ignore: cast_nullable_to_non_nullable
as bool,designSourceLabel: null == designSourceLabel ? _self.designSourceLabel : designSourceLabel // ignore: cast_nullable_to_non_nullable
as String,itemsTotal: null == itemsTotal ? _self.itemsTotal : itemsTotal // ignore: cast_nullable_to_non_nullable
as String,designFee: null == designFee ? _self.designFee : designFee // ignore: cast_nullable_to_non_nullable
as String,invoiceDesignFee: freezed == invoiceDesignFee ? _self.invoiceDesignFee : invoiceDesignFee // ignore: cast_nullable_to_non_nullable
as String?,designFeeIsAuto: null == designFeeIsAuto ? _self.designFeeIsAuto : designFeeIsAuto // ignore: cast_nullable_to_non_nullable
as bool,deliveryPrice: null == deliveryPrice ? _self.deliveryPrice : deliveryPrice // ignore: cast_nullable_to_non_nullable
as String,deliveryPaidBy: null == deliveryPaidBy ? _self.deliveryPaidBy : deliveryPaidBy // ignore: cast_nullable_to_non_nullable
as String,deliveryPaidByLabel: null == deliveryPaidByLabel ? _self.deliveryPaidByLabel : deliveryPaidByLabel // ignore: cast_nullable_to_non_nullable
as String,deliveryCost: null == deliveryCost ? _self.deliveryCost : deliveryCost // ignore: cast_nullable_to_non_nullable
as String,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String,additionalCost: null == additionalCost ? _self.additionalCost : additionalCost // ignore: cast_nullable_to_non_nullable
as String,additionalCostReason: freezed == additionalCostReason ? _self.additionalCostReason : additionalCostReason // ignore: cast_nullable_to_non_nullable
as AdditionalCostReason?,additionalCostReasonLabel: freezed == additionalCostReasonLabel ? _self.additionalCostReasonLabel : additionalCostReasonLabel // ignore: cast_nullable_to_non_nullable
as String?,additionalCostNote: freezed == additionalCostNote ? _self.additionalCostNote : additionalCostNote // ignore: cast_nullable_to_non_nullable
as String?,isCompensation: null == isCompensation ? _self.isCompensation : isCompensation // ignore: cast_nullable_to_non_nullable
as bool,compensationReason: freezed == compensationReason ? _self.compensationReason : compensationReason // ignore: cast_nullable_to_non_nullable
as String?,compensationReasonLabel: freezed == compensationReasonLabel ? _self.compensationReasonLabel : compensationReasonLabel // ignore: cast_nullable_to_non_nullable
as String?,compensationNote: freezed == compensationNote ? _self.compensationNote : compensationNote // ignore: cast_nullable_to_non_nullable
as String?,compensatesOrderId: freezed == compensatesOrderId ? _self.compensatesOrderId : compensatesOrderId // ignore: cast_nullable_to_non_nullable
as int?,compensatesOrderCode: freezed == compensatesOrderCode ? _self.compensatesOrderCode : compensatesOrderCode // ignore: cast_nullable_to_non_nullable
as String?,compensatedBy: null == compensatedBy ? _self.compensatedBy : compensatedBy // ignore: cast_nullable_to_non_nullable
as List<SharedParcelOrder>,grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as String,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as String,writtenOffAmount: null == writtenOffAmount ? _self.writtenOffAmount : writtenOffAmount // ignore: cast_nullable_to_non_nullable
as String,carrierSettledAmount: null == carrierSettledAmount ? _self.carrierSettledAmount : carrierSettledAmount // ignore: cast_nullable_to_non_nullable
as String,excessAmount: null == excessAmount ? _self.excessAmount : excessAmount // ignore: cast_nullable_to_non_nullable
as String,excessRevenueAmount: null == excessRevenueAmount ? _self.excessRevenueAmount : excessRevenueAmount // ignore: cast_nullable_to_non_nullable
as String,remainingAmount: null == remainingAmount ? _self.remainingAmount : remainingAmount // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus,paymentStatusLabel: null == paymentStatusLabel ? _self.paymentStatusLabel : paymentStatusLabel // ignore: cast_nullable_to_non_nullable
as String,hasUnrecordedMoney: null == hasUnrecordedMoney ? _self.hasUnrecordedMoney : hasUnrecordedMoney // ignore: cast_nullable_to_non_nullable
as bool,collectedAmount: freezed == collectedAmount ? _self.collectedAmount : collectedAmount // ignore: cast_nullable_to_non_nullable
as String?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Customer?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as int?,customerShopId: freezed == customerShopId ? _self.customerShopId : customerShopId // ignore: cast_nullable_to_non_nullable
as int?,regionName: freezed == regionName ? _self.regionName : regionName // ignore: cast_nullable_to_non_nullable
as String?,customerShopName: freezed == customerShopName ? _self.customerShopName : customerShopName // ignore: cast_nullable_to_non_nullable
as String?,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,recipientPhone: freezed == recipientPhone ? _self.recipientPhone : recipientPhone // ignore: cast_nullable_to_non_nullable
as String?,addressDetails: freezed == addressDetails ? _self.addressDetails : addressDetails // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,shippingCompany: freezed == shippingCompany ? _self.shippingCompany : shippingCompany // ignore: cast_nullable_to_non_nullable
as String?,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,nawrisParcel: freezed == nawrisParcel ? _self.nawrisParcel : nawrisParcel // ignore: cast_nullable_to_non_nullable
as NawrisParcelRef?,courierPhone: freezed == courierPhone ? _self.courierPhone : courierPhone // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,undoStatusTo: freezed == undoStatusTo ? _self.undoStatusTo : undoStatusTo // ignore: cast_nullable_to_non_nullable
as OrderStatus?,undoStatusToLabel: freezed == undoStatusToLabel ? _self.undoStatusToLabel : undoStatusToLabel // ignore: cast_nullable_to_non_nullable
as String?,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as OrderProgress,itemsAreEditable: null == itemsAreEditable ? _self.itemsAreEditable : itemsAreEditable // ignore: cast_nullable_to_non_nullable
as bool,manageLines: freezed == manageLines ? _self.manageLines : manageLines // ignore: cast_nullable_to_non_nullable
as LineManagement?,lineEdits: freezed == lineEdits ? _self.lineEdits : lineEdits // ignore: cast_nullable_to_non_nullable
as List<OrderLineEdit>?,itemEditsMoveStock: null == itemEditsMoveStock ? _self.itemEditsMoveStock : itemEditsMoveStock // ignore: cast_nullable_to_non_nullable
as bool,benchIsFixed: null == benchIsFixed ? _self.benchIsFixed : benchIsFixed // ignore: cast_nullable_to_non_nullable
as bool,designsAreEditable: null == designsAreEditable ? _self.designsAreEditable : designsAreEditable // ignore: cast_nullable_to_non_nullable
as bool,destinationIsEditable: null == destinationIsEditable ? _self.destinationIsEditable : destinationIsEditable // ignore: cast_nullable_to_non_nullable
as bool,discountIsEditable: null == discountIsEditable ? _self.discountIsEditable : discountIsEditable // ignore: cast_nullable_to_non_nullable
as bool,canChangeDeliveryPayer: null == canChangeDeliveryPayer ? _self.canChangeDeliveryPayer : canChangeDeliveryPayer // ignore: cast_nullable_to_non_nullable
as bool,deliveryPayerWarnings: null == deliveryPayerWarnings ? _self.deliveryPayerWarnings : deliveryPayerWarnings // ignore: cast_nullable_to_non_nullable
as List<String>,canChangeCompensation: null == canChangeCompensation ? _self.canChangeCompensation : canChangeCompensation // ignore: cast_nullable_to_non_nullable
as bool,canSetDesignFee: null == canSetDesignFee ? _self.canSetDesignFee : canSetDesignFee // ignore: cast_nullable_to_non_nullable
as bool,itemsCount: freezed == itemsCount ? _self.itemsCount : itemsCount // ignore: cast_nullable_to_non_nullable
as int?,items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItem>?,designs: freezed == designs ? _self.designs : designs // ignore: cast_nullable_to_non_nullable
as List<OrderDesign>?,transitions: freezed == transitions ? _self.transitions : transitions // ignore: cast_nullable_to_non_nullable
as List<OrderTransitionRecord>?,totalCogs: freezed == totalCogs ? _self.totalCogs : totalCogs // ignore: cast_nullable_to_non_nullable
as String?,grossProfit: freezed == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String?,linesAwaitingVendorCost: null == linesAwaitingVendorCost ? _self.linesAwaitingVendorCost : linesAwaitingVendorCost // ignore: cast_nullable_to_non_nullable
as List<int>,fulfillmentWarehouseId: freezed == fulfillmentWarehouseId ? _self.fulfillmentWarehouseId : fulfillmentWarehouseId // ignore: cast_nullable_to_non_nullable
as int?,stockDeductedAt: freezed == stockDeductedAt ? _self.stockDeductedAt : stockDeductedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vendorId: freezed == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as int?,vendorName: freezed == vendorName ? _self.vendorName : vendorName // ignore: cast_nullable_to_non_nullable
as String?,manufacturingStartedAt: freezed == manufacturingStartedAt ? _self.manufacturingStartedAt : manufacturingStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,totalWeight: freezed == totalWeight ? _self.totalWeight : totalWeight // ignore: cast_nullable_to_non_nullable
as String?,placedAt: freezed == placedAt ? _self.placedAt : placedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,settledAt: freezed == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,stockEffect: freezed == stockEffect ? _self.stockEffect : stockEffect // ignore: cast_nullable_to_non_nullable
as StockEffect?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,bundle: freezed == bundle ? _self.bundle : bundle // ignore: cast_nullable_to_non_nullable
as OrderBundleRef?,printSchedule: freezed == printSchedule ? _self.printSchedule : printSchedule // ignore: cast_nullable_to_non_nullable
as PrintScheduleTag?,printBags: freezed == printBags ? _self.printBags : printBags // ignore: cast_nullable_to_non_nullable
as String?,printKilos: freezed == printKilos ? _self.printKilos : printKilos // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get readyMessageSentBy {
    if (_self.readyMessageSentBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.readyMessageSentBy!, (value) {
    return _then(_self.copyWith(readyMessageSentBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get returnMessageSentBy {
    if (_self.returnMessageSentBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.returnMessageSentBy!, (value) {
    return _then(_self.copyWith(returnMessageSentBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get vendorMessageSentBy {
    if (_self.vendorMessageSentBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.vendorMessageSentBy!, (value) {
    return _then(_self.copyWith(vendorMessageSentBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get depositClaimedBy {
    if (_self.depositClaimedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.depositClaimedBy!, (value) {
    return _then(_self.copyWith(depositClaimedBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get depositConfirmedBy {
    if (_self.depositConfirmedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.depositConfirmedBy!, (value) {
    return _then(_self.copyWith(depositConfirmedBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $CustomerCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisParcelRefCopyWith<$Res>? get nawrisParcel {
    if (_self.nawrisParcel == null) {
    return null;
  }

  return $NawrisParcelRefCopyWith<$Res>(_self.nawrisParcel!, (value) {
    return _then(_self.copyWith(nawrisParcel: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderProgressCopyWith<$Res> get progress {
  
  return $OrderProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LineManagementCopyWith<$Res>? get manageLines {
    if (_self.manageLines == null) {
    return null;
  }

  return $LineManagementCopyWith<$Res>(_self.manageLines!, (value) {
    return _then(_self.copyWith(manageLines: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StockEffectCopyWith<$Res>? get stockEffect {
    if (_self.stockEffect == null) {
    return null;
  }

  return $StockEffectCopyWith<$Res>(_self.stockEffect!, (value) {
    return _then(_self.copyWith(stockEffect: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get createdBy {
    if (_self.createdBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.createdBy!, (value) {
    return _then(_self.copyWith(createdBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderBundleRefCopyWith<$Res>? get bundle {
    if (_self.bundle == null) {
    return null;
  }

  return $OrderBundleRefCopyWith<$Res>(_self.bundle!, (value) {
    return _then(_self.copyWith(bundle: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrintScheduleTagCopyWith<$Res>? get printSchedule {
    if (_self.printSchedule == null) {
    return null;
  }

  return $PrintScheduleTagCopyWith<$Res>(_self.printSchedule!, (value) {
    return _then(_self.copyWith(printSchedule: value));
  });
}
}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'production_flow_label')  String productionFlowLabel, @JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown)  OrderFlow productionFlow, @JsonKey(name: 'is_final')  bool isFinal, @JsonKey(name: 'is_closed')  bool isClosed, @JsonKey(name: 'is_urgent')  bool isUrgent, @JsonKey(name: 'order_type')  String orderType, @JsonKey(name: 'order_type_label')  String orderTypeLabel, @JsonKey(name: 'is_late')  bool isLate, @JsonKey(name: 'ready_message_applies')  bool readyMessageApplies, @JsonKey(name: 'is_ready_message_sent')  bool isReadyMessageSent, @JsonKey(name: 'ready_message_sent_at')  DateTime? readyMessageSentAt, @JsonKey(name: 'ready_message_sent_by')  OrderActor? readyMessageSentBy, @JsonKey(name: 'ready_message_text')  String? readyMessageText, @JsonKey(name: 'return_message_applies')  bool returnMessageApplies, @JsonKey(name: 'is_return_message_sent')  bool isReturnMessageSent, @JsonKey(name: 'return_message_sent_at')  DateTime? returnMessageSentAt, @JsonKey(name: 'return_message_sent_by')  OrderActor? returnMessageSentBy, @JsonKey(name: 'return_message_text')  String? returnMessageText, @JsonKey(name: 'vendor_message_applies')  bool vendorMessageApplies, @JsonKey(name: 'is_vendor_message_sent')  bool isVendorMessageSent, @JsonKey(name: 'vendor_message_sent_at')  DateTime? vendorMessageSentAt, @JsonKey(name: 'vendor_message_sent_by')  OrderActor? vendorMessageSentBy, @JsonKey(name: 'vendor_message_text')  String? vendorMessageText, @JsonKey(name: 'courier_message_text')  String? courierMessageText, @JsonKey(name: 'deposit_expected_amount')  String? depositExpectedAmount, @JsonKey(name: 'deposit_expected_method')  String? depositExpectedMethod, @JsonKey(name: 'deposit_expected_method_label')  String? depositExpectedMethodLabel, @JsonKey(name: 'deposit_paid_at')  DateTime? depositPaidAt, @JsonKey(name: 'is_deposit_received')  bool isDepositReceived, @JsonKey(name: 'deposit_confirmed_at')  DateTime? depositConfirmedAt, @JsonKey(name: 'can_confirm_deposit')  bool canConfirmDeposit, @JsonKey(name: 'awaits_deposit_confirmation')  bool awaitsDepositConfirmation, @JsonKey(name: 'deposit_claimed_by')  OrderActor? depositClaimedBy, @JsonKey(name: 'deposit_confirmed_by')  OrderActor? depositConfirmedBy, @JsonKey(name: 'is_partially_delivered')  bool? isPartiallyDelivered, @JsonKey(name: 'available_transitions')  List<OrderTransition> availableTransitions, @JsonKey(name: 'customer_id')  int customerId, @JsonKey(name: 'city_id')  int cityId, @JsonKey(name: 'design_source')  String designSource, @JsonKey(name: 'city_name')  String cityName, @JsonKey(name: 'fulfilment_type_label')  String fulfilmentTypeLabel, @JsonKey(name: 'is_office_pickup')  bool isOfficePickup, @JsonKey(name: 'design_source_label')  String designSourceLabel, @JsonKey(name: 'items_total')  String itemsTotal, @JsonKey(name: 'design_fee')  String designFee, @JsonKey(name: 'invoice_design_fee')  String? invoiceDesignFee, @JsonKey(name: 'design_fee_is_auto')  bool designFeeIsAuto, @JsonKey(name: 'delivery_price')  String deliveryPrice, @JsonKey(name: 'delivery_paid_by')  String deliveryPaidBy, @JsonKey(name: 'delivery_paid_by_label')  String deliveryPaidByLabel, @JsonKey(name: 'delivery_cost')  String deliveryCost,  String discount, @JsonKey(name: 'additional_cost')  String additionalCost, @JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown)  AdditionalCostReason? additionalCostReason, @JsonKey(name: 'additional_cost_reason_label')  String? additionalCostReasonLabel, @JsonKey(name: 'additional_cost_note')  String? additionalCostNote, @JsonKey(name: 'is_compensation')  bool isCompensation, @JsonKey(name: 'compensation_reason')  String? compensationReason, @JsonKey(name: 'compensation_reason_label')  String? compensationReasonLabel, @JsonKey(name: 'compensation_note')  String? compensationNote, @JsonKey(name: 'compensates_order_id')  int? compensatesOrderId, @JsonKey(name: 'compensates_order_code')  String? compensatesOrderCode, @JsonKey(name: 'compensated_by')  List<SharedParcelOrder> compensatedBy, @JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'paid_amount')  String paidAmount, @JsonKey(name: 'written_off_amount')  String writtenOffAmount, @JsonKey(name: 'carrier_settled_amount')  String carrierSettledAmount, @JsonKey(name: 'excess_amount')  String excessAmount, @JsonKey(name: 'excess_revenue_amount')  String excessRevenueAmount, @JsonKey(name: 'remaining_amount')  String remainingAmount, @JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown)  PaymentStatus paymentStatus, @JsonKey(name: 'payment_status_label')  String paymentStatusLabel, @JsonKey(name: 'has_unrecorded_money')  bool hasUnrecordedMoney, @JsonKey(name: 'collected_amount')  String? collectedAmount,  Customer? customer, @JsonKey(name: 'region_id')  int? regionId, @JsonKey(name: 'customer_shop_id')  int? customerShopId, @JsonKey(name: 'region_name')  String? regionName, @JsonKey(name: 'customer_shop_name')  String? customerShopName, @JsonKey(name: 'recipient_name')  String? recipientName, @JsonKey(name: 'recipient_phone')  String? recipientPhone, @JsonKey(name: 'address_details')  String? addressDetails,  String? notes, @JsonKey(name: 'shipping_company')  String? shippingCompany, @JsonKey(name: 'tracking_number')  String? trackingNumber, @JsonKey(name: 'nawris_parcel')  NawrisParcelRef? nawrisParcel, @JsonKey(name: 'courier_phone')  String? courierPhone, @JsonKey(name: 'cancellation_reason')  String? cancellationReason, @JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown)  OrderStatus? undoStatusTo, @JsonKey(name: 'undo_status_to_label')  String? undoStatusToLabel,  OrderProgress progress, @JsonKey(name: 'items_are_editable')  bool itemsAreEditable, @JsonKey(name: 'manage_lines')  LineManagement? manageLines, @JsonKey(name: 'line_edits')  List<OrderLineEdit>? lineEdits, @JsonKey(name: 'item_edits_move_stock')  bool itemEditsMoveStock, @JsonKey(name: 'bench_is_fixed')  bool benchIsFixed, @JsonKey(name: 'designs_are_editable')  bool designsAreEditable, @JsonKey(name: 'destination_is_editable')  bool destinationIsEditable, @JsonKey(name: 'discount_is_editable')  bool discountIsEditable, @JsonKey(name: 'can_change_delivery_payer')  bool canChangeDeliveryPayer, @JsonKey(name: 'delivery_payer_warnings')  List<String> deliveryPayerWarnings, @JsonKey(name: 'can_change_compensation')  bool canChangeCompensation, @JsonKey(name: 'can_set_design_fee')  bool canSetDesignFee, @JsonKey(name: 'items_count')  int? itemsCount,  List<OrderItem>? items,  List<OrderDesign>? designs,  List<OrderTransitionRecord>? transitions, @JsonKey(name: 'total_cogs')  String? totalCogs, @JsonKey(name: 'gross_profit')  String? grossProfit, @JsonKey(name: 'lines_awaiting_vendor_cost')  List<int> linesAwaitingVendorCost, @JsonKey(name: 'fulfillment_warehouse_id')  int? fulfillmentWarehouseId, @JsonKey(name: 'stock_deducted_at')  DateTime? stockDeductedAt, @JsonKey(name: 'vendor_id')  int? vendorId, @JsonKey(name: 'vendor_name')  String? vendorName, @JsonKey(name: 'manufacturing_started_at')  DateTime? manufacturingStartedAt, @JsonKey(name: 'total_weight')  String? totalWeight, @JsonKey(name: 'placed_at')  DateTime? placedAt, @JsonKey(name: 'delivered_at')  DateTime? deliveredAt, @JsonKey(name: 'settled_at')  DateTime? settledAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt, @JsonKey(name: 'stock_effect')  StockEffect? stockEffect, @JsonKey(name: 'created_by')  OrderActor? createdBy,  OrderBundleRef? bundle, @JsonKey(name: 'print_schedule')  PrintScheduleTag? printSchedule, @JsonKey(name: 'print_bags')  String? printBags, @JsonKey(name: 'print_kilos')  String? printKilos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.statusLabel,_that.productionFlowLabel,_that.productionFlow,_that.isFinal,_that.isClosed,_that.isUrgent,_that.orderType,_that.orderTypeLabel,_that.isLate,_that.readyMessageApplies,_that.isReadyMessageSent,_that.readyMessageSentAt,_that.readyMessageSentBy,_that.readyMessageText,_that.returnMessageApplies,_that.isReturnMessageSent,_that.returnMessageSentAt,_that.returnMessageSentBy,_that.returnMessageText,_that.vendorMessageApplies,_that.isVendorMessageSent,_that.vendorMessageSentAt,_that.vendorMessageSentBy,_that.vendorMessageText,_that.courierMessageText,_that.depositExpectedAmount,_that.depositExpectedMethod,_that.depositExpectedMethodLabel,_that.depositPaidAt,_that.isDepositReceived,_that.depositConfirmedAt,_that.canConfirmDeposit,_that.awaitsDepositConfirmation,_that.depositClaimedBy,_that.depositConfirmedBy,_that.isPartiallyDelivered,_that.availableTransitions,_that.customerId,_that.cityId,_that.designSource,_that.cityName,_that.fulfilmentTypeLabel,_that.isOfficePickup,_that.designSourceLabel,_that.itemsTotal,_that.designFee,_that.invoiceDesignFee,_that.designFeeIsAuto,_that.deliveryPrice,_that.deliveryPaidBy,_that.deliveryPaidByLabel,_that.deliveryCost,_that.discount,_that.additionalCost,_that.additionalCostReason,_that.additionalCostReasonLabel,_that.additionalCostNote,_that.isCompensation,_that.compensationReason,_that.compensationReasonLabel,_that.compensationNote,_that.compensatesOrderId,_that.compensatesOrderCode,_that.compensatedBy,_that.grandTotal,_that.paidAmount,_that.writtenOffAmount,_that.carrierSettledAmount,_that.excessAmount,_that.excessRevenueAmount,_that.remainingAmount,_that.paymentStatus,_that.paymentStatusLabel,_that.hasUnrecordedMoney,_that.collectedAmount,_that.customer,_that.regionId,_that.customerShopId,_that.regionName,_that.customerShopName,_that.recipientName,_that.recipientPhone,_that.addressDetails,_that.notes,_that.shippingCompany,_that.trackingNumber,_that.nawrisParcel,_that.courierPhone,_that.cancellationReason,_that.undoStatusTo,_that.undoStatusToLabel,_that.progress,_that.itemsAreEditable,_that.manageLines,_that.lineEdits,_that.itemEditsMoveStock,_that.benchIsFixed,_that.designsAreEditable,_that.destinationIsEditable,_that.discountIsEditable,_that.canChangeDeliveryPayer,_that.deliveryPayerWarnings,_that.canChangeCompensation,_that.canSetDesignFee,_that.itemsCount,_that.items,_that.designs,_that.transitions,_that.totalCogs,_that.grossProfit,_that.linesAwaitingVendorCost,_that.fulfillmentWarehouseId,_that.stockDeductedAt,_that.vendorId,_that.vendorName,_that.manufacturingStartedAt,_that.totalWeight,_that.placedAt,_that.deliveredAt,_that.settledAt,_that.createdAt,_that.deletedAt,_that.stockEffect,_that.createdBy,_that.bundle,_that.printSchedule,_that.printBags,_that.printKilos);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'production_flow_label')  String productionFlowLabel, @JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown)  OrderFlow productionFlow, @JsonKey(name: 'is_final')  bool isFinal, @JsonKey(name: 'is_closed')  bool isClosed, @JsonKey(name: 'is_urgent')  bool isUrgent, @JsonKey(name: 'order_type')  String orderType, @JsonKey(name: 'order_type_label')  String orderTypeLabel, @JsonKey(name: 'is_late')  bool isLate, @JsonKey(name: 'ready_message_applies')  bool readyMessageApplies, @JsonKey(name: 'is_ready_message_sent')  bool isReadyMessageSent, @JsonKey(name: 'ready_message_sent_at')  DateTime? readyMessageSentAt, @JsonKey(name: 'ready_message_sent_by')  OrderActor? readyMessageSentBy, @JsonKey(name: 'ready_message_text')  String? readyMessageText, @JsonKey(name: 'return_message_applies')  bool returnMessageApplies, @JsonKey(name: 'is_return_message_sent')  bool isReturnMessageSent, @JsonKey(name: 'return_message_sent_at')  DateTime? returnMessageSentAt, @JsonKey(name: 'return_message_sent_by')  OrderActor? returnMessageSentBy, @JsonKey(name: 'return_message_text')  String? returnMessageText, @JsonKey(name: 'vendor_message_applies')  bool vendorMessageApplies, @JsonKey(name: 'is_vendor_message_sent')  bool isVendorMessageSent, @JsonKey(name: 'vendor_message_sent_at')  DateTime? vendorMessageSentAt, @JsonKey(name: 'vendor_message_sent_by')  OrderActor? vendorMessageSentBy, @JsonKey(name: 'vendor_message_text')  String? vendorMessageText, @JsonKey(name: 'courier_message_text')  String? courierMessageText, @JsonKey(name: 'deposit_expected_amount')  String? depositExpectedAmount, @JsonKey(name: 'deposit_expected_method')  String? depositExpectedMethod, @JsonKey(name: 'deposit_expected_method_label')  String? depositExpectedMethodLabel, @JsonKey(name: 'deposit_paid_at')  DateTime? depositPaidAt, @JsonKey(name: 'is_deposit_received')  bool isDepositReceived, @JsonKey(name: 'deposit_confirmed_at')  DateTime? depositConfirmedAt, @JsonKey(name: 'can_confirm_deposit')  bool canConfirmDeposit, @JsonKey(name: 'awaits_deposit_confirmation')  bool awaitsDepositConfirmation, @JsonKey(name: 'deposit_claimed_by')  OrderActor? depositClaimedBy, @JsonKey(name: 'deposit_confirmed_by')  OrderActor? depositConfirmedBy, @JsonKey(name: 'is_partially_delivered')  bool? isPartiallyDelivered, @JsonKey(name: 'available_transitions')  List<OrderTransition> availableTransitions, @JsonKey(name: 'customer_id')  int customerId, @JsonKey(name: 'city_id')  int cityId, @JsonKey(name: 'design_source')  String designSource, @JsonKey(name: 'city_name')  String cityName, @JsonKey(name: 'fulfilment_type_label')  String fulfilmentTypeLabel, @JsonKey(name: 'is_office_pickup')  bool isOfficePickup, @JsonKey(name: 'design_source_label')  String designSourceLabel, @JsonKey(name: 'items_total')  String itemsTotal, @JsonKey(name: 'design_fee')  String designFee, @JsonKey(name: 'invoice_design_fee')  String? invoiceDesignFee, @JsonKey(name: 'design_fee_is_auto')  bool designFeeIsAuto, @JsonKey(name: 'delivery_price')  String deliveryPrice, @JsonKey(name: 'delivery_paid_by')  String deliveryPaidBy, @JsonKey(name: 'delivery_paid_by_label')  String deliveryPaidByLabel, @JsonKey(name: 'delivery_cost')  String deliveryCost,  String discount, @JsonKey(name: 'additional_cost')  String additionalCost, @JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown)  AdditionalCostReason? additionalCostReason, @JsonKey(name: 'additional_cost_reason_label')  String? additionalCostReasonLabel, @JsonKey(name: 'additional_cost_note')  String? additionalCostNote, @JsonKey(name: 'is_compensation')  bool isCompensation, @JsonKey(name: 'compensation_reason')  String? compensationReason, @JsonKey(name: 'compensation_reason_label')  String? compensationReasonLabel, @JsonKey(name: 'compensation_note')  String? compensationNote, @JsonKey(name: 'compensates_order_id')  int? compensatesOrderId, @JsonKey(name: 'compensates_order_code')  String? compensatesOrderCode, @JsonKey(name: 'compensated_by')  List<SharedParcelOrder> compensatedBy, @JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'paid_amount')  String paidAmount, @JsonKey(name: 'written_off_amount')  String writtenOffAmount, @JsonKey(name: 'carrier_settled_amount')  String carrierSettledAmount, @JsonKey(name: 'excess_amount')  String excessAmount, @JsonKey(name: 'excess_revenue_amount')  String excessRevenueAmount, @JsonKey(name: 'remaining_amount')  String remainingAmount, @JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown)  PaymentStatus paymentStatus, @JsonKey(name: 'payment_status_label')  String paymentStatusLabel, @JsonKey(name: 'has_unrecorded_money')  bool hasUnrecordedMoney, @JsonKey(name: 'collected_amount')  String? collectedAmount,  Customer? customer, @JsonKey(name: 'region_id')  int? regionId, @JsonKey(name: 'customer_shop_id')  int? customerShopId, @JsonKey(name: 'region_name')  String? regionName, @JsonKey(name: 'customer_shop_name')  String? customerShopName, @JsonKey(name: 'recipient_name')  String? recipientName, @JsonKey(name: 'recipient_phone')  String? recipientPhone, @JsonKey(name: 'address_details')  String? addressDetails,  String? notes, @JsonKey(name: 'shipping_company')  String? shippingCompany, @JsonKey(name: 'tracking_number')  String? trackingNumber, @JsonKey(name: 'nawris_parcel')  NawrisParcelRef? nawrisParcel, @JsonKey(name: 'courier_phone')  String? courierPhone, @JsonKey(name: 'cancellation_reason')  String? cancellationReason, @JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown)  OrderStatus? undoStatusTo, @JsonKey(name: 'undo_status_to_label')  String? undoStatusToLabel,  OrderProgress progress, @JsonKey(name: 'items_are_editable')  bool itemsAreEditable, @JsonKey(name: 'manage_lines')  LineManagement? manageLines, @JsonKey(name: 'line_edits')  List<OrderLineEdit>? lineEdits, @JsonKey(name: 'item_edits_move_stock')  bool itemEditsMoveStock, @JsonKey(name: 'bench_is_fixed')  bool benchIsFixed, @JsonKey(name: 'designs_are_editable')  bool designsAreEditable, @JsonKey(name: 'destination_is_editable')  bool destinationIsEditable, @JsonKey(name: 'discount_is_editable')  bool discountIsEditable, @JsonKey(name: 'can_change_delivery_payer')  bool canChangeDeliveryPayer, @JsonKey(name: 'delivery_payer_warnings')  List<String> deliveryPayerWarnings, @JsonKey(name: 'can_change_compensation')  bool canChangeCompensation, @JsonKey(name: 'can_set_design_fee')  bool canSetDesignFee, @JsonKey(name: 'items_count')  int? itemsCount,  List<OrderItem>? items,  List<OrderDesign>? designs,  List<OrderTransitionRecord>? transitions, @JsonKey(name: 'total_cogs')  String? totalCogs, @JsonKey(name: 'gross_profit')  String? grossProfit, @JsonKey(name: 'lines_awaiting_vendor_cost')  List<int> linesAwaitingVendorCost, @JsonKey(name: 'fulfillment_warehouse_id')  int? fulfillmentWarehouseId, @JsonKey(name: 'stock_deducted_at')  DateTime? stockDeductedAt, @JsonKey(name: 'vendor_id')  int? vendorId, @JsonKey(name: 'vendor_name')  String? vendorName, @JsonKey(name: 'manufacturing_started_at')  DateTime? manufacturingStartedAt, @JsonKey(name: 'total_weight')  String? totalWeight, @JsonKey(name: 'placed_at')  DateTime? placedAt, @JsonKey(name: 'delivered_at')  DateTime? deliveredAt, @JsonKey(name: 'settled_at')  DateTime? settledAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt, @JsonKey(name: 'stock_effect')  StockEffect? stockEffect, @JsonKey(name: 'created_by')  OrderActor? createdBy,  OrderBundleRef? bundle, @JsonKey(name: 'print_schedule')  PrintScheduleTag? printSchedule, @JsonKey(name: 'print_bags')  String? printBags, @JsonKey(name: 'print_kilos')  String? printKilos)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.id,_that.code,_that.status,_that.statusLabel,_that.productionFlowLabel,_that.productionFlow,_that.isFinal,_that.isClosed,_that.isUrgent,_that.orderType,_that.orderTypeLabel,_that.isLate,_that.readyMessageApplies,_that.isReadyMessageSent,_that.readyMessageSentAt,_that.readyMessageSentBy,_that.readyMessageText,_that.returnMessageApplies,_that.isReturnMessageSent,_that.returnMessageSentAt,_that.returnMessageSentBy,_that.returnMessageText,_that.vendorMessageApplies,_that.isVendorMessageSent,_that.vendorMessageSentAt,_that.vendorMessageSentBy,_that.vendorMessageText,_that.courierMessageText,_that.depositExpectedAmount,_that.depositExpectedMethod,_that.depositExpectedMethodLabel,_that.depositPaidAt,_that.isDepositReceived,_that.depositConfirmedAt,_that.canConfirmDeposit,_that.awaitsDepositConfirmation,_that.depositClaimedBy,_that.depositConfirmedBy,_that.isPartiallyDelivered,_that.availableTransitions,_that.customerId,_that.cityId,_that.designSource,_that.cityName,_that.fulfilmentTypeLabel,_that.isOfficePickup,_that.designSourceLabel,_that.itemsTotal,_that.designFee,_that.invoiceDesignFee,_that.designFeeIsAuto,_that.deliveryPrice,_that.deliveryPaidBy,_that.deliveryPaidByLabel,_that.deliveryCost,_that.discount,_that.additionalCost,_that.additionalCostReason,_that.additionalCostReasonLabel,_that.additionalCostNote,_that.isCompensation,_that.compensationReason,_that.compensationReasonLabel,_that.compensationNote,_that.compensatesOrderId,_that.compensatesOrderCode,_that.compensatedBy,_that.grandTotal,_that.paidAmount,_that.writtenOffAmount,_that.carrierSettledAmount,_that.excessAmount,_that.excessRevenueAmount,_that.remainingAmount,_that.paymentStatus,_that.paymentStatusLabel,_that.hasUnrecordedMoney,_that.collectedAmount,_that.customer,_that.regionId,_that.customerShopId,_that.regionName,_that.customerShopName,_that.recipientName,_that.recipientPhone,_that.addressDetails,_that.notes,_that.shippingCompany,_that.trackingNumber,_that.nawrisParcel,_that.courierPhone,_that.cancellationReason,_that.undoStatusTo,_that.undoStatusToLabel,_that.progress,_that.itemsAreEditable,_that.manageLines,_that.lineEdits,_that.itemEditsMoveStock,_that.benchIsFixed,_that.designsAreEditable,_that.destinationIsEditable,_that.discountIsEditable,_that.canChangeDeliveryPayer,_that.deliveryPayerWarnings,_that.canChangeCompensation,_that.canSetDesignFee,_that.itemsCount,_that.items,_that.designs,_that.transitions,_that.totalCogs,_that.grossProfit,_that.linesAwaitingVendorCost,_that.fulfillmentWarehouseId,_that.stockDeductedAt,_that.vendorId,_that.vendorName,_that.manufacturingStartedAt,_that.totalWeight,_that.placedAt,_that.deliveredAt,_that.settledAt,_that.createdAt,_that.deletedAt,_that.stockEffect,_that.createdBy,_that.bundle,_that.printSchedule,_that.printBags,_that.printKilos);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'production_flow_label')  String productionFlowLabel, @JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown)  OrderFlow productionFlow, @JsonKey(name: 'is_final')  bool isFinal, @JsonKey(name: 'is_closed')  bool isClosed, @JsonKey(name: 'is_urgent')  bool isUrgent, @JsonKey(name: 'order_type')  String orderType, @JsonKey(name: 'order_type_label')  String orderTypeLabel, @JsonKey(name: 'is_late')  bool isLate, @JsonKey(name: 'ready_message_applies')  bool readyMessageApplies, @JsonKey(name: 'is_ready_message_sent')  bool isReadyMessageSent, @JsonKey(name: 'ready_message_sent_at')  DateTime? readyMessageSentAt, @JsonKey(name: 'ready_message_sent_by')  OrderActor? readyMessageSentBy, @JsonKey(name: 'ready_message_text')  String? readyMessageText, @JsonKey(name: 'return_message_applies')  bool returnMessageApplies, @JsonKey(name: 'is_return_message_sent')  bool isReturnMessageSent, @JsonKey(name: 'return_message_sent_at')  DateTime? returnMessageSentAt, @JsonKey(name: 'return_message_sent_by')  OrderActor? returnMessageSentBy, @JsonKey(name: 'return_message_text')  String? returnMessageText, @JsonKey(name: 'vendor_message_applies')  bool vendorMessageApplies, @JsonKey(name: 'is_vendor_message_sent')  bool isVendorMessageSent, @JsonKey(name: 'vendor_message_sent_at')  DateTime? vendorMessageSentAt, @JsonKey(name: 'vendor_message_sent_by')  OrderActor? vendorMessageSentBy, @JsonKey(name: 'vendor_message_text')  String? vendorMessageText, @JsonKey(name: 'courier_message_text')  String? courierMessageText, @JsonKey(name: 'deposit_expected_amount')  String? depositExpectedAmount, @JsonKey(name: 'deposit_expected_method')  String? depositExpectedMethod, @JsonKey(name: 'deposit_expected_method_label')  String? depositExpectedMethodLabel, @JsonKey(name: 'deposit_paid_at')  DateTime? depositPaidAt, @JsonKey(name: 'is_deposit_received')  bool isDepositReceived, @JsonKey(name: 'deposit_confirmed_at')  DateTime? depositConfirmedAt, @JsonKey(name: 'can_confirm_deposit')  bool canConfirmDeposit, @JsonKey(name: 'awaits_deposit_confirmation')  bool awaitsDepositConfirmation, @JsonKey(name: 'deposit_claimed_by')  OrderActor? depositClaimedBy, @JsonKey(name: 'deposit_confirmed_by')  OrderActor? depositConfirmedBy, @JsonKey(name: 'is_partially_delivered')  bool? isPartiallyDelivered, @JsonKey(name: 'available_transitions')  List<OrderTransition> availableTransitions, @JsonKey(name: 'customer_id')  int customerId, @JsonKey(name: 'city_id')  int cityId, @JsonKey(name: 'design_source')  String designSource, @JsonKey(name: 'city_name')  String cityName, @JsonKey(name: 'fulfilment_type_label')  String fulfilmentTypeLabel, @JsonKey(name: 'is_office_pickup')  bool isOfficePickup, @JsonKey(name: 'design_source_label')  String designSourceLabel, @JsonKey(name: 'items_total')  String itemsTotal, @JsonKey(name: 'design_fee')  String designFee, @JsonKey(name: 'invoice_design_fee')  String? invoiceDesignFee, @JsonKey(name: 'design_fee_is_auto')  bool designFeeIsAuto, @JsonKey(name: 'delivery_price')  String deliveryPrice, @JsonKey(name: 'delivery_paid_by')  String deliveryPaidBy, @JsonKey(name: 'delivery_paid_by_label')  String deliveryPaidByLabel, @JsonKey(name: 'delivery_cost')  String deliveryCost,  String discount, @JsonKey(name: 'additional_cost')  String additionalCost, @JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown)  AdditionalCostReason? additionalCostReason, @JsonKey(name: 'additional_cost_reason_label')  String? additionalCostReasonLabel, @JsonKey(name: 'additional_cost_note')  String? additionalCostNote, @JsonKey(name: 'is_compensation')  bool isCompensation, @JsonKey(name: 'compensation_reason')  String? compensationReason, @JsonKey(name: 'compensation_reason_label')  String? compensationReasonLabel, @JsonKey(name: 'compensation_note')  String? compensationNote, @JsonKey(name: 'compensates_order_id')  int? compensatesOrderId, @JsonKey(name: 'compensates_order_code')  String? compensatesOrderCode, @JsonKey(name: 'compensated_by')  List<SharedParcelOrder> compensatedBy, @JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'paid_amount')  String paidAmount, @JsonKey(name: 'written_off_amount')  String writtenOffAmount, @JsonKey(name: 'carrier_settled_amount')  String carrierSettledAmount, @JsonKey(name: 'excess_amount')  String excessAmount, @JsonKey(name: 'excess_revenue_amount')  String excessRevenueAmount, @JsonKey(name: 'remaining_amount')  String remainingAmount, @JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown)  PaymentStatus paymentStatus, @JsonKey(name: 'payment_status_label')  String paymentStatusLabel, @JsonKey(name: 'has_unrecorded_money')  bool hasUnrecordedMoney, @JsonKey(name: 'collected_amount')  String? collectedAmount,  Customer? customer, @JsonKey(name: 'region_id')  int? regionId, @JsonKey(name: 'customer_shop_id')  int? customerShopId, @JsonKey(name: 'region_name')  String? regionName, @JsonKey(name: 'customer_shop_name')  String? customerShopName, @JsonKey(name: 'recipient_name')  String? recipientName, @JsonKey(name: 'recipient_phone')  String? recipientPhone, @JsonKey(name: 'address_details')  String? addressDetails,  String? notes, @JsonKey(name: 'shipping_company')  String? shippingCompany, @JsonKey(name: 'tracking_number')  String? trackingNumber, @JsonKey(name: 'nawris_parcel')  NawrisParcelRef? nawrisParcel, @JsonKey(name: 'courier_phone')  String? courierPhone, @JsonKey(name: 'cancellation_reason')  String? cancellationReason, @JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown)  OrderStatus? undoStatusTo, @JsonKey(name: 'undo_status_to_label')  String? undoStatusToLabel,  OrderProgress progress, @JsonKey(name: 'items_are_editable')  bool itemsAreEditable, @JsonKey(name: 'manage_lines')  LineManagement? manageLines, @JsonKey(name: 'line_edits')  List<OrderLineEdit>? lineEdits, @JsonKey(name: 'item_edits_move_stock')  bool itemEditsMoveStock, @JsonKey(name: 'bench_is_fixed')  bool benchIsFixed, @JsonKey(name: 'designs_are_editable')  bool designsAreEditable, @JsonKey(name: 'destination_is_editable')  bool destinationIsEditable, @JsonKey(name: 'discount_is_editable')  bool discountIsEditable, @JsonKey(name: 'can_change_delivery_payer')  bool canChangeDeliveryPayer, @JsonKey(name: 'delivery_payer_warnings')  List<String> deliveryPayerWarnings, @JsonKey(name: 'can_change_compensation')  bool canChangeCompensation, @JsonKey(name: 'can_set_design_fee')  bool canSetDesignFee, @JsonKey(name: 'items_count')  int? itemsCount,  List<OrderItem>? items,  List<OrderDesign>? designs,  List<OrderTransitionRecord>? transitions, @JsonKey(name: 'total_cogs')  String? totalCogs, @JsonKey(name: 'gross_profit')  String? grossProfit, @JsonKey(name: 'lines_awaiting_vendor_cost')  List<int> linesAwaitingVendorCost, @JsonKey(name: 'fulfillment_warehouse_id')  int? fulfillmentWarehouseId, @JsonKey(name: 'stock_deducted_at')  DateTime? stockDeductedAt, @JsonKey(name: 'vendor_id')  int? vendorId, @JsonKey(name: 'vendor_name')  String? vendorName, @JsonKey(name: 'manufacturing_started_at')  DateTime? manufacturingStartedAt, @JsonKey(name: 'total_weight')  String? totalWeight, @JsonKey(name: 'placed_at')  DateTime? placedAt, @JsonKey(name: 'delivered_at')  DateTime? deliveredAt, @JsonKey(name: 'settled_at')  DateTime? settledAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt, @JsonKey(name: 'stock_effect')  StockEffect? stockEffect, @JsonKey(name: 'created_by')  OrderActor? createdBy,  OrderBundleRef? bundle, @JsonKey(name: 'print_schedule')  PrintScheduleTag? printSchedule, @JsonKey(name: 'print_bags')  String? printBags, @JsonKey(name: 'print_kilos')  String? printKilos)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.statusLabel,_that.productionFlowLabel,_that.productionFlow,_that.isFinal,_that.isClosed,_that.isUrgent,_that.orderType,_that.orderTypeLabel,_that.isLate,_that.readyMessageApplies,_that.isReadyMessageSent,_that.readyMessageSentAt,_that.readyMessageSentBy,_that.readyMessageText,_that.returnMessageApplies,_that.isReturnMessageSent,_that.returnMessageSentAt,_that.returnMessageSentBy,_that.returnMessageText,_that.vendorMessageApplies,_that.isVendorMessageSent,_that.vendorMessageSentAt,_that.vendorMessageSentBy,_that.vendorMessageText,_that.courierMessageText,_that.depositExpectedAmount,_that.depositExpectedMethod,_that.depositExpectedMethodLabel,_that.depositPaidAt,_that.isDepositReceived,_that.depositConfirmedAt,_that.canConfirmDeposit,_that.awaitsDepositConfirmation,_that.depositClaimedBy,_that.depositConfirmedBy,_that.isPartiallyDelivered,_that.availableTransitions,_that.customerId,_that.cityId,_that.designSource,_that.cityName,_that.fulfilmentTypeLabel,_that.isOfficePickup,_that.designSourceLabel,_that.itemsTotal,_that.designFee,_that.invoiceDesignFee,_that.designFeeIsAuto,_that.deliveryPrice,_that.deliveryPaidBy,_that.deliveryPaidByLabel,_that.deliveryCost,_that.discount,_that.additionalCost,_that.additionalCostReason,_that.additionalCostReasonLabel,_that.additionalCostNote,_that.isCompensation,_that.compensationReason,_that.compensationReasonLabel,_that.compensationNote,_that.compensatesOrderId,_that.compensatesOrderCode,_that.compensatedBy,_that.grandTotal,_that.paidAmount,_that.writtenOffAmount,_that.carrierSettledAmount,_that.excessAmount,_that.excessRevenueAmount,_that.remainingAmount,_that.paymentStatus,_that.paymentStatusLabel,_that.hasUnrecordedMoney,_that.collectedAmount,_that.customer,_that.regionId,_that.customerShopId,_that.regionName,_that.customerShopName,_that.recipientName,_that.recipientPhone,_that.addressDetails,_that.notes,_that.shippingCompany,_that.trackingNumber,_that.nawrisParcel,_that.courierPhone,_that.cancellationReason,_that.undoStatusTo,_that.undoStatusToLabel,_that.progress,_that.itemsAreEditable,_that.manageLines,_that.lineEdits,_that.itemEditsMoveStock,_that.benchIsFixed,_that.designsAreEditable,_that.destinationIsEditable,_that.discountIsEditable,_that.canChangeDeliveryPayer,_that.deliveryPayerWarnings,_that.canChangeCompensation,_that.canSetDesignFee,_that.itemsCount,_that.items,_that.designs,_that.transitions,_that.totalCogs,_that.grossProfit,_that.linesAwaitingVendorCost,_that.fulfillmentWarehouseId,_that.stockDeductedAt,_that.vendorId,_that.vendorName,_that.manufacturingStartedAt,_that.totalWeight,_that.placedAt,_that.deliveredAt,_that.settledAt,_that.createdAt,_that.deletedAt,_that.stockEffect,_that.createdBy,_that.bundle,_that.printSchedule,_that.printBags,_that.printKilos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Order extends Order {
  const _Order({required this.id, required this.code, @JsonKey(unknownEnumValue: OrderStatus.unknown) required this.status, @JsonKey(name: 'status_label') required this.statusLabel, @JsonKey(name: 'production_flow_label') this.productionFlowLabel = '', @JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown) this.productionFlow = OrderFlow.unknown, @JsonKey(name: 'is_final') required this.isFinal, @JsonKey(name: 'is_closed') this.isClosed = false, @JsonKey(name: 'is_urgent') this.isUrgent = false, @JsonKey(name: 'order_type') this.orderType = 'normal', @JsonKey(name: 'order_type_label') this.orderTypeLabel = '', @JsonKey(name: 'is_late') this.isLate = false, @JsonKey(name: 'ready_message_applies') this.readyMessageApplies = false, @JsonKey(name: 'is_ready_message_sent') this.isReadyMessageSent = false, @JsonKey(name: 'ready_message_sent_at') this.readyMessageSentAt, @JsonKey(name: 'ready_message_sent_by') this.readyMessageSentBy, @JsonKey(name: 'ready_message_text') this.readyMessageText, @JsonKey(name: 'return_message_applies') this.returnMessageApplies = false, @JsonKey(name: 'is_return_message_sent') this.isReturnMessageSent = false, @JsonKey(name: 'return_message_sent_at') this.returnMessageSentAt, @JsonKey(name: 'return_message_sent_by') this.returnMessageSentBy, @JsonKey(name: 'return_message_text') this.returnMessageText, @JsonKey(name: 'vendor_message_applies') this.vendorMessageApplies = false, @JsonKey(name: 'is_vendor_message_sent') this.isVendorMessageSent = false, @JsonKey(name: 'vendor_message_sent_at') this.vendorMessageSentAt, @JsonKey(name: 'vendor_message_sent_by') this.vendorMessageSentBy, @JsonKey(name: 'vendor_message_text') this.vendorMessageText, @JsonKey(name: 'courier_message_text') this.courierMessageText, @JsonKey(name: 'deposit_expected_amount') this.depositExpectedAmount, @JsonKey(name: 'deposit_expected_method') this.depositExpectedMethod, @JsonKey(name: 'deposit_expected_method_label') this.depositExpectedMethodLabel, @JsonKey(name: 'deposit_paid_at') this.depositPaidAt, @JsonKey(name: 'is_deposit_received') this.isDepositReceived = false, @JsonKey(name: 'deposit_confirmed_at') this.depositConfirmedAt, @JsonKey(name: 'can_confirm_deposit') this.canConfirmDeposit = false, @JsonKey(name: 'awaits_deposit_confirmation') this.awaitsDepositConfirmation = false, @JsonKey(name: 'deposit_claimed_by') this.depositClaimedBy, @JsonKey(name: 'deposit_confirmed_by') this.depositConfirmedBy, @JsonKey(name: 'is_partially_delivered') this.isPartiallyDelivered, @JsonKey(name: 'available_transitions')  List<OrderTransition> availableTransitions = const <OrderTransition>[], @JsonKey(name: 'customer_id') required this.customerId, @JsonKey(name: 'city_id') required this.cityId, @JsonKey(name: 'design_source') required this.designSource, @JsonKey(name: 'city_name') required this.cityName, @JsonKey(name: 'fulfilment_type_label') required this.fulfilmentTypeLabel, @JsonKey(name: 'is_office_pickup') required this.isOfficePickup, @JsonKey(name: 'design_source_label') required this.designSourceLabel, @JsonKey(name: 'items_total') required this.itemsTotal, @JsonKey(name: 'design_fee') required this.designFee, @JsonKey(name: 'invoice_design_fee') this.invoiceDesignFee, @JsonKey(name: 'design_fee_is_auto') this.designFeeIsAuto = false, @JsonKey(name: 'delivery_price') required this.deliveryPrice, @JsonKey(name: 'delivery_paid_by') this.deliveryPaidBy = 'recipient', @JsonKey(name: 'delivery_paid_by_label') this.deliveryPaidByLabel = 'المستلم', @JsonKey(name: 'delivery_cost') this.deliveryCost = '0.00', required this.discount, @JsonKey(name: 'additional_cost') this.additionalCost = '0.00', @JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown) this.additionalCostReason, @JsonKey(name: 'additional_cost_reason_label') this.additionalCostReasonLabel, @JsonKey(name: 'additional_cost_note') this.additionalCostNote, @JsonKey(name: 'is_compensation') this.isCompensation = false, @JsonKey(name: 'compensation_reason') this.compensationReason, @JsonKey(name: 'compensation_reason_label') this.compensationReasonLabel, @JsonKey(name: 'compensation_note') this.compensationNote, @JsonKey(name: 'compensates_order_id') this.compensatesOrderId, @JsonKey(name: 'compensates_order_code') this.compensatesOrderCode, @JsonKey(name: 'compensated_by')  List<SharedParcelOrder> compensatedBy = const <SharedParcelOrder>[], @JsonKey(name: 'grand_total') required this.grandTotal, @JsonKey(name: 'paid_amount') this.paidAmount = '0.00', @JsonKey(name: 'written_off_amount') this.writtenOffAmount = '0.00', @JsonKey(name: 'carrier_settled_amount') this.carrierSettledAmount = '0.00', @JsonKey(name: 'excess_amount') this.excessAmount = '0.00', @JsonKey(name: 'excess_revenue_amount') this.excessRevenueAmount = '0.00', @JsonKey(name: 'remaining_amount') this.remainingAmount = '0.00', @JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown) this.paymentStatus = PaymentStatus.unpaid, @JsonKey(name: 'payment_status_label') this.paymentStatusLabel = '', @JsonKey(name: 'has_unrecorded_money') this.hasUnrecordedMoney = false, @JsonKey(name: 'collected_amount') this.collectedAmount, this.customer, @JsonKey(name: 'region_id') this.regionId, @JsonKey(name: 'customer_shop_id') this.customerShopId, @JsonKey(name: 'region_name') this.regionName, @JsonKey(name: 'customer_shop_name') this.customerShopName, @JsonKey(name: 'recipient_name') this.recipientName, @JsonKey(name: 'recipient_phone') this.recipientPhone, @JsonKey(name: 'address_details') this.addressDetails, this.notes, @JsonKey(name: 'shipping_company') this.shippingCompany, @JsonKey(name: 'tracking_number') this.trackingNumber, @JsonKey(name: 'nawris_parcel') this.nawrisParcel, @JsonKey(name: 'courier_phone') this.courierPhone, @JsonKey(name: 'cancellation_reason') this.cancellationReason, @JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown) this.undoStatusTo, @JsonKey(name: 'undo_status_to_label') this.undoStatusToLabel, this.progress = OrderProgress.unknown, @JsonKey(name: 'items_are_editable') this.itemsAreEditable = false, @JsonKey(name: 'manage_lines') this.manageLines, @JsonKey(name: 'line_edits')  List<OrderLineEdit>? lineEdits, @JsonKey(name: 'item_edits_move_stock') this.itemEditsMoveStock = false, @JsonKey(name: 'bench_is_fixed') this.benchIsFixed = false, @JsonKey(name: 'designs_are_editable') this.designsAreEditable = false, @JsonKey(name: 'destination_is_editable') this.destinationIsEditable = false, @JsonKey(name: 'discount_is_editable') this.discountIsEditable = false, @JsonKey(name: 'can_change_delivery_payer') this.canChangeDeliveryPayer = false, @JsonKey(name: 'delivery_payer_warnings')  List<String> deliveryPayerWarnings = const <String>[], @JsonKey(name: 'can_change_compensation') this.canChangeCompensation = false, @JsonKey(name: 'can_set_design_fee') this.canSetDesignFee = false, @JsonKey(name: 'items_count') this.itemsCount,  List<OrderItem>? items,  List<OrderDesign>? designs,  List<OrderTransitionRecord>? transitions, @JsonKey(name: 'total_cogs') this.totalCogs, @JsonKey(name: 'gross_profit') this.grossProfit, @JsonKey(name: 'lines_awaiting_vendor_cost')  List<int> linesAwaitingVendorCost = const <int>[], @JsonKey(name: 'fulfillment_warehouse_id') this.fulfillmentWarehouseId, @JsonKey(name: 'stock_deducted_at') this.stockDeductedAt, @JsonKey(name: 'vendor_id') this.vendorId, @JsonKey(name: 'vendor_name') this.vendorName, @JsonKey(name: 'manufacturing_started_at') this.manufacturingStartedAt, @JsonKey(name: 'total_weight') this.totalWeight, @JsonKey(name: 'placed_at') this.placedAt, @JsonKey(name: 'delivered_at') this.deliveredAt, @JsonKey(name: 'settled_at') this.settledAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'deleted_at') this.deletedAt, @JsonKey(name: 'stock_effect') this.stockEffect, @JsonKey(name: 'created_by') this.createdBy, this.bundle, @JsonKey(name: 'print_schedule') this.printSchedule, @JsonKey(name: 'print_bags') this.printBags, @JsonKey(name: 'print_kilos') this.printKilos}): _availableTransitions = availableTransitions,_compensatedBy = compensatedBy,_lineEdits = lineEdits,_deliveryPayerWarnings = deliveryPayerWarnings,_items = items,_designs = designs,_transitions = transitions,_linesAwaitingVendorCost = linesAwaitingVendorCost,super._();
  factory _Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

@override final  int id;
/// Plain digits — `'7'`. Said out loud on the phone, so it carries no letter prefix the
/// way a customer's `C7` or a product's `P7` does.
@override final  String code;
@override@JsonKey(unknownEnumValue: OrderStatus.unknown) final  OrderStatus status;
/// The Arabic the server chose. Rendered as-is, so a status this build does not know still
/// reads correctly — see [OrderStatus.unknown].
@override@JsonKey(name: 'status_label') final  String statusLabel;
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
@override@JsonKey(name: 'production_flow_label') final  String productionFlowLabel;
/// The road itself, beside its label — read for one thing only: which bench the lines
/// already on the order belong to, so «تعديل الطلبية» can refuse a وسيط product added
/// beside ours before the server does. See [OrderFlow.isOrderedAlone].
@override@JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown) final  OrderFlow productionFlow;
/// Whether the order is finished — no move of any kind is left.
///
/// **Not the same as [isClosed], and «تم الاستلام» is why.** The customer has the bags, so
/// nothing about the order may be edited; but the money it went out to collect has not been
/// agreed yet, so it still has one move to make.
@override@JsonKey(name: 'is_final') final  bool isFinal;
/// Whether the order itself is closed to editing.
@override@JsonKey(name: 'is_closed') final  bool isClosed;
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
@override@JsonKey(name: 'is_urgent') final  bool isUrgent;
/// `normal` or `instant` — a booking or a counter sale (INSTANT-ORDERS-PLAN.md §2). Kept as
/// the wire string, with [orderTypeLabel] beside it, so a type this build has never heard of
/// still reads correctly.
@override@JsonKey(name: 'order_type') final  String orderType;
@override@JsonKey(name: 'order_type_label') final  String orderTypeLabel;
/// An instant order still «جديدة» past the company's late threshold (§4). Only a flag:
/// nothing is cancelled automatically.
@override@JsonKey(name: 'is_late') final  bool isLate;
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
@override@JsonKey(name: 'ready_message_applies') final  bool readyMessageApplies;
/// Whether somebody has said the customer was told.
///
/// **A record of work done outside this app** — the message goes out on WhatsApp or by
/// telephone — so nothing here observes it and nothing derives it. See [readyMessageSentBy].
@override@JsonKey(name: 'is_ready_message_sent') final  bool isReadyMessageSent;
@override@JsonKey(name: 'ready_message_sent_at') final  DateTime? readyMessageSentAt;
/// Who said so. **Null on a list row** — the server sends the name with the full order only,
/// because no card shows it and a page of twenty would be a query per row.
@override@JsonKey(name: 'ready_message_sent_by') final  OrderActor? readyMessageSentBy;
/// What «نسخ الرسالة» copies, **written by the server** in the admin's wording from
/// «رسائل الزبائن». Null before dispatch.
@override@JsonKey(name: 'ready_message_text') final  String? readyMessageText;
/// Whether the order is in a return that asks for a message. The server's answer.
@override@JsonKey(name: 'return_message_applies') final  bool returnMessageApplies;
@override@JsonKey(name: 'is_return_message_sent') final  bool isReturnMessageSent;
@override@JsonKey(name: 'return_message_sent_at') final  DateTime? returnMessageSentAt;
/// Null on a list row, like [readyMessageSentBy].
@override@JsonKey(name: 'return_message_sent_by') final  OrderActor? returnMessageSentBy;
/// What «نسخ رسالة الراجع» copies — one text for the courier, another for the carrier.
@override@JsonKey(name: 'return_message_text') final  String? returnMessageText;
/// Whether the order still has something to tell its vendor. The server's answer.
@override@JsonKey(name: 'vendor_message_applies') final  bool vendorMessageApplies;
@override@JsonKey(name: 'is_vendor_message_sent') final  bool isVendorMessageSent;
@override@JsonKey(name: 'vendor_message_sent_at') final  DateTime? vendorMessageSentAt;
/// Null on a list row, like [readyMessageSentBy].
@override@JsonKey(name: 'vendor_message_sent_by') final  OrderActor? vendorMessageSentBy;
/// What «نسخ رسالة المورد» copies, written by the server: the admin's frame around the
/// order's lines and colours. Null on a list row and outside the window.
@override@JsonKey(name: 'vendor_message_text') final  String? vendorMessageText;
/// What «نسخ رسالة المندوب» copies, written by the server: the invoice number, the courier's
/// phone and the parcel code, in the admin's wording. Null until a courier is known and once
/// the order is closed — the button hides on a null. Copy only; nothing records a send.
@override@JsonKey(name: 'courier_message_text') final  String? courierMessageText;
/// What عربون was asked of the customer, and how it was to be paid. All three null on an
/// order nobody asked a deposit of, which is most of them.
@override@JsonKey(name: 'deposit_expected_amount') final  String? depositExpectedAmount;
@override@JsonKey(name: 'deposit_expected_method') final  String? depositExpectedMethod;
@override@JsonKey(name: 'deposit_expected_method_label') final  String? depositExpectedMethodLabel;
/// When the order was *said* to have been paid. Cleared if the claim is walked back.
@override@JsonKey(name: 'deposit_paid_at') final  DateTime? depositPaidAt;
/// An employee's tick that the money really landed — **a statement, not arithmetic.** It
/// gates nothing: an order at false prints, ships and settles exactly like one at true, and
/// no rule here may start reading it. See ORDER-DEPOSIT.md.
@override@JsonKey(name: 'is_deposit_received') final  bool isDepositReceived;
@override@JsonKey(name: 'deposit_confirmed_at') final  DateTime? depositConfirmedAt;
/// Whether **this** reader may tick it — and the only thing the switch is ever gated on.
///
/// The server folds two facts into it: the `orders.deposit.confirm` grant, and the rule that
/// whoever moved the order to «عربون مدفوع» may not confirm it themselves. The second is not
/// a question this app can answer — on a list row it never learns who made the claim — so
/// deriving it here would be a second, wrong opinion.
///
/// **Defaults to false, not true.** A build talking to an API that predates this greys the
/// switch, which is the safe way round.
@override@JsonKey(name: 'can_confirm_deposit') final  bool canConfirmDeposit;
/// A deposit declared paid that nobody has confirmed — the accountant's queue.
@override@JsonKey(name: 'awaits_deposit_confirmation') final  bool awaitsDepositConfirmation;
/// Who said it was paid, and who confirmed it. **Null on a list row** — the server sends
/// the names with the full order only, exactly as it does for [readyMessageSentBy].
@override@JsonKey(name: 'deposit_claimed_by') final  OrderActor? depositClaimedBy;
@override@JsonKey(name: 'deposit_confirmed_by') final  OrderActor? depositConfirmedBy;
/// Whether the customer left part of this order behind.
///
/// Derived on the server from the lines, which the list already loads, so it costs nothing
/// and arrives on **both** the list and the detail payloads. Nullable rather than defaulted
/// false: it is absent from any payload that did not load the lines, and «لم يُسأل» is not
/// «لا».
@override@JsonKey(name: 'is_partially_delivered') final  bool? isPartiallyDelivered;
/// The moves this order may make, **already narrowed to what the signed-in user may do.**
/// The screen draws exactly these buttons and no others, which is what stops it offering an
/// action the server would refuse.
 final  List<OrderTransition> _availableTransitions;
/// The moves this order may make, **already narrowed to what the signed-in user may do.**
/// The screen draws exactly these buttons and no others, which is what stops it offering an
/// action the server would refuse.
@override@JsonKey(name: 'available_transitions') List<OrderTransition> get availableTransitions {
  if (_availableTransitions is EqualUnmodifiableListView) return _availableTransitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableTransitions);
}

@override@JsonKey(name: 'customer_id') final  int customerId;
@override@JsonKey(name: 'city_id') final  int cityId;
@override@JsonKey(name: 'design_source') final  String designSource;
@override@JsonKey(name: 'city_name') final  String cityName;
@override@JsonKey(name: 'fulfilment_type_label') final  String fulfilmentTypeLabel;
@override@JsonKey(name: 'is_office_pickup') final  bool isOfficePickup;
@override@JsonKey(name: 'design_source_label') final  String designSourceLabel;
@override@JsonKey(name: 'items_total') final  String itemsTotal;
/// «أجرة التصميم» — what the customer pays for the design. `'0.00'` for a reader without
/// `orders.design_fee`: employees never see it on a screen. Docs/orders/ORDER-DESIGN-FEE.md.
@override@JsonKey(name: 'design_fee') final  String designFee;
/// The design line the customer is charged, for the invoice and the copied message only —
/// sent to every reader, because the customer pays it whoever prints the invoice. Null
/// from a server older than the split, where [designFee] was that line.
@override@JsonKey(name: 'invoice_design_fee') final  String? invoiceDesignFee;
/// «تلقائية» — filled from «أجرة المصمم» when a ticket was approved, and nobody has set it
/// since. Only sent to whoever reads [designFee].
@override@JsonKey(name: 'design_fee_is_auto') final  bool designFeeIsAuto;
@override@JsonKey(name: 'delivery_price') final  String deliveryPrice;
/// Who pays the courier: `recipient` (at the door, the default) or `us`.
///
/// Defaulted for an order from a server that predates the column — every one of those
/// left delivery on the recipient. Docs/orders/DELIVERY-PAYER.md.
@override@JsonKey(name: 'delivery_paid_by') final  String deliveryPaidBy;
@override@JsonKey(name: 'delivery_paid_by_label') final  String deliveryPaidByLabel;
/// What delivery costs us: `'0.00'` while the recipient pays; the city's rate, then what
/// the carrier really kept, when we do. Already inside [grossProfit].
@override@JsonKey(name: 'delivery_cost') final  String deliveryCost;
@override final  String discount;
/// A charge added to the order that no line on it describes — «تغليف خاص»، «نقل».
///
/// **Beside the discount and never folded into it.** A total is read as «هذا ما أُضيف وهذا
/// ما خُصم», and one net figure explains neither. `'0.00'` when nothing is charged, and
/// defaulted for the reason [paidAmount] is: an order from a server that predates the
/// column was never charged, and zero is exactly what such a server means.
@override@JsonKey(name: 'additional_cost') final  String additionalCost;
/// Which of the five categories it was booked under. Null on an order with no charge.
///
/// `unknownEnumValue` rather than a `String`, now that the sheet draws all five: a sixth
/// category added on the server after this build shipped parses as
/// [AdditionalCostReason.unknown] and the order still prints the label the server sent
/// beside it, instead of failing to parse at all.
@override@JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown) final  AdditionalCostReason? additionalCostReason;
/// The server's own Arabic for that category — «تغليف خاص». Rendered as-is, never mapped
/// from the code here: a second copy of that list is the one that drifts.
@override@JsonKey(name: 'additional_cost_reason_label') final  String? additionalCostReasonLabel;
/// What was actually done, in the clerk's words. The detail, never the classification.
@override@JsonKey(name: 'additional_cost_note') final  String? additionalCostNote;
/// «طلبية تعويض» — the goods go out free: [grandTotal] is `0.00` while [itemsTotal] still
/// says what they are worth. Docs/orders/ORDER-COMPENSATION.md.
@override@JsonKey(name: 'is_compensation') final  bool isCompensation;
/// Why, as a code (`print_defect`…) and in the server's Arabic — rendered as-is.
@override@JsonKey(name: 'compensation_reason') final  String? compensationReason;
@override@JsonKey(name: 'compensation_reason_label') final  String? compensationReasonLabel;
@override@JsonKey(name: 'compensation_note') final  String? compensationNote;
/// The order this one makes good, when one was named — «تعويض عن #…».
@override@JsonKey(name: 'compensates_order_id') final  int? compensatesOrderId;
@override@JsonKey(name: 'compensates_order_code') final  String? compensatesOrderCode;
/// The compensation orders made for this one — «عُوِّضت بالطلبية #…». Order screen only.
 final  List<SharedParcelOrder> _compensatedBy;
/// The compensation orders made for this one — «عُوِّضت بالطلبية #…». Order screen only.
@override@JsonKey(name: 'compensated_by') List<SharedParcelOrder> get compensatedBy {
  if (_compensatedBy is EqualUnmodifiableListView) return _compensatedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_compensatedBy);
}

@override@JsonKey(name: 'grand_total') final  String grandTotal;
/// **The numbers the screen puts side by side**, every one the server's arithmetic —
/// including the subtraction. `remainingAmount` is not `grandTotal - paidAmount` computed
/// here: that would be a second answer to one question, and this one is made of doubles.
///
/// `paidAmount` is the sum of the order's ledger. It is the *entries* that are the truth;
/// this is what they add up to, which is why nothing in the app ever writes it.
///
/// Defaulted so an order fetched from a build of the API that predates payments still
/// parses — the honest value for it is zero.
@override@JsonKey(name: 'paid_amount') final  String paidAmount;
/// What was closed without being collected — the difference somebody decided not to chase.
///
/// **Beside `paidAmount`, never inside it**, so that number goes on meaning cash. Defaulted
/// for the same reason its neighbour is: an order from a server that predates write-offs has
/// had nothing written off, and zero is exactly what such a server means.
@override@JsonKey(name: 'written_off_amount') final  String writtenOffAmount;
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
@override@JsonKey(name: 'carrier_settled_amount') final  String carrierSettledAmount;
/// What the customer paid beyond the order — 100 handed over on 99 — and is owed back until
/// it is refunded or kept. **Never part of `paidAmount`**, so the sale stays what it cost.
/// Defaulted like its neighbours, for a server that predates it.
@override@JsonKey(name: 'excess_amount') final  String excessAmount;
/// ما دفعه الزبون فوق الطلبية وصار إيراداً — «الزائد» بجانب «المدفوع». على شاشة الطلبية وحدها:
/// صفوفُ القائمة لا تحمله، فيُقرأ صفراً هناك.
@override@JsonKey(name: 'excess_revenue_amount') final  String excessRevenueAmount;
/// What is still owed — the invoice less what was collected **and** what was forgiven.
/// **Negative on an overpaid order**, so «زائد ٥٠» can be said rather than floored away.
@override@JsonKey(name: 'remaining_amount') final  String remainingAmount;
@override@JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown) final  PaymentStatus paymentStatus;
@override@JsonKey(name: 'payment_status_label') final  String paymentStatusLabel;
/// An order that finished without its money accounted for.
///
/// Settling writes no ledger entry — nothing records a payment except the person who took
/// it — so this is the gap being surfaced rather than papered over with an entry nobody
/// made. The screen warns; somebody records what was collected; the warning goes.
@override@JsonKey(name: 'has_unrecorded_money') final  bool hasUnrecordedMoney;
/// What actually came back for the order, when it was not what the invoice said.
///
/// Null on every settlement that went to plan, deliberately: a number here always means the
/// two disagreed.
@override@JsonKey(name: 'collected_amount') final  String? collectedAmount;
@override final  Customer? customer;
@override@JsonKey(name: 'region_id') final  int? regionId;
@override@JsonKey(name: 'customer_shop_id') final  int? customerShopId;
@override@JsonKey(name: 'region_name') final  String? regionName;
/// The branch, snapshotted like the city — a customer renaming one must not rewrite where
/// an old order said it was going.
@override@JsonKey(name: 'customer_shop_name') final  String? customerShopName;
@override@JsonKey(name: 'recipient_name') final  String? recipientName;
@override@JsonKey(name: 'recipient_phone') final  String? recipientPhone;
@override@JsonKey(name: 'address_details') final  String? addressDetails;
@override final  String? notes;
@override@JsonKey(name: 'shipping_company') final  String? shippingCompany;
@override@JsonKey(name: 'tracking_number') final  String? trackingNumber;
/// The carrier's own code for the parcel this order went out in — «كود النورس».
///
/// **Not [trackingNumber], and never a substitute for it.** That one is a box somebody types
/// into; this one is what Nawris called the parcel, and it is the number said out loud when
/// a customer rings about a delivery. Null on every order that never went to a carrier, and
/// on one whose parcel is still waiting for its code — the server omits the key rather than
/// sending an empty one, so null here means «no code», never «code unknown».
@override@JsonKey(name: 'nawris_parcel') final  NawrisParcelRef? nawrisParcel;
/// The number the man holding the parcel can be reached on — what «جاري التوصيل» asks for
/// and what `OrderResource` publishes. It was read from `courier_name`, a key the server has
/// never sent, so it parsed as null on every order ever fetched.
@override@JsonKey(name: 'courier_phone') final  String? courierPhone;
@override@JsonKey(name: 'cancellation_reason') final  String? cancellationReason;
/// Where «تراجع عن الحالة» would take this order, one step back — or null when it is not on
/// offer: this user lacks `orders.status.undo`, or the timeline is not in hand.
///
/// **A status rather than a flag, because the button names its destination** («تراجع إلى
/// «X»»). The undo has nothing to choose: the server reads the order's own timeline. What it
/// reverses, asks and refuses is not here — it comes from `GET /orders/{id}/undo-status`
/// when the button is tapped, because that needs the carrier and the shortages.
@override@JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown) final  OrderStatus? undoStatusTo;
/// The Arabic the server chose for [undoStatusTo]. Rendered as-is, for the reason
/// [statusLabel] gives: a status this build has never heard of still reads correctly.
@override@JsonKey(name: 'undo_status_to_label') final  String? undoStatusToLabel;
/// The journey, in the domain's own order — see [OrderProgress].
@override@JsonKey() final  OrderProgress progress;
/// Whether products may still be added, removed or have their quantity changed. Open until
/// the press starts, closed from «قيد الطباعة» onwards.
@override@JsonKey(name: 'items_are_editable') final  bool itemsAreEditable;
/// "Manage order lines", described by the server: whether it opens, why not, and every box
/// of every line with its label, unit, value and lock. Null unless the reader holds
/// `orders.edit_fully` and the payload is a single order. See [LineManagement].
@override@JsonKey(name: 'manage_lines') final  LineManagement? manageLines;
/// The latest line changes made through "Manage order lines", newest first. Null on a list
/// row, which does not carry them.
 final  List<OrderLineEdit>? _lineEdits;
/// The latest line changes made through "Manage order lines", newest first. Null on a list
/// row, which does not carry them.
@override@JsonKey(name: 'line_edits') List<OrderLineEdit>? get lineEdits {
  final value = _lineEdits;
  if (value == null) return null;
  if (_lineEdits is EqualUnmodifiableListView) return _lineEdits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Whether saving the lines moves stock as well — true from «جاهزة للطباعة» until the
/// press, where the shelf has already been drawn. A removed product goes back on the shelf,
/// an added one comes off it, so the screen asks the grant for that move and a weight for a
/// line stocked by the kilo. See Docs/orders/ORDER-LINES-ADD-REMOVE.md.
@override@JsonKey(name: 'item_edits_move_stock') final  bool itemEditsMoveStock;
/// Whether the lines must stay on the bench they are on — ours, or a vendor's. True once
/// work has started, when the order can no longer change road, so «إضافة منتج» greys the
/// other bench out rather than letting the clerk build an edit the server refuses. False in
/// «جديدة», where swapping every product for the other bench's is a legitimate edit. The
/// server's answer — see `ResolveOrderFlow::benchIsFixed()`.
@override@JsonKey(name: 'bench_is_fixed') final  bool benchIsFixed;
/// Whether another version of the artwork may be attached.
///
/// **A different line from [itemsAreEditable], and the app keeps no copy of either.** The
/// press runs against an approved file, so the artwork settles when printing starts;
/// changing it means sending the order back to «قيد التصميم», which is a move somebody
/// makes on purpose.
@override@JsonKey(name: 'designs_are_editable') final  bool designsAreEditable;
/// Whether where it is going may still be changed.
///
/// **A third line, later than both of the others.** The lines close when the bags exist and
/// the artwork closes when the press starts, but an address stays correctable right up to
/// the moment somebody is driving to it — «جاري التوصيل» is the one open status that
/// refuses, because there the label has already left and only the label is real.
@override@JsonKey(name: 'destination_is_editable') final  bool destinationIsEditable;
/// Whether the discount may still be changed.
///
/// **The last line of all, and the only one past «تم الاستلام».** Open in every status
/// but «إلغاء تام» and «مرفوض»; on a delivered or settled order it is the only thing the
/// server accepts. Absent on an archived order, so it reads `false` there.
@override@JsonKey(name: 'discount_is_editable') final  bool discountIsEditable;
/// Whether «التوصيل على» may still be switched, for this reader — open until the courier
/// has collected, «جاري التوصيل» included.
@override@JsonKey(name: 'can_change_delivery_payer') final  bool canChangeDeliveryPayer;
/// What switching to the other side would do, in the server's words — printed above the
/// button so nobody switches without knowing what moves and what is not certain.
 final  List<String> _deliveryPayerWarnings;
/// What switching to the other side would do, in the server's words — printed above the
/// button so nobody switches without knowing what moves and what is not certain.
@override@JsonKey(name: 'delivery_payer_warnings') List<String> get deliveryPayerWarnings {
  if (_deliveryPayerWarnings is EqualUnmodifiableListView) return _deliveryPayerWarnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deliveryPayerWarnings);
}

/// Whether «طلبية تعويض» may still be switched on or off, for this reader — while the lines
/// are open, and only with `orders.compensation`.
@override@JsonKey(name: 'can_change_compensation') final  bool canChangeCompensation;
/// Whether «أجرة التصميم» may be set, for this reader — while the order is open, and only
/// with `orders.design_fee`.
@override@JsonKey(name: 'can_set_design_fee') final  bool canSetDesignFee;
/// Present on the list endpoint.
@override@JsonKey(name: 'items_count') final  int? itemsCount;
/// Present when one order was fetched.
 final  List<OrderItem>? _items;
/// Present when one order was fetched.
@override List<OrderItem>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<OrderDesign>? _designs;
@override List<OrderDesign>? get designs {
  final value = _designs;
  if (value == null) return null;
  if (_designs is EqualUnmodifiableListView) return _designs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<OrderTransitionRecord>? _transitions;
@override List<OrderTransitionRecord>? get transitions {
  final value = _transitions;
  if (value == null) return null;
  if (_transitions is EqualUnmodifiableListView) return _transitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// What this order cost to produce, and what is left of the invoice after it.
///
/// **Both null until the order has reached «جاهزة»** — nothing is costed before stock
/// leaves a shelf, and «لم يُحتسب بعد» is not «صفر». [grossProfit] is derived by the server
/// from the two figures beside it and never stored, so the app reads it rather than
/// subtracting: which total the margin is taken against is a rule, and rules live in one
/// place.
@override@JsonKey(name: 'total_cogs') final  String? totalCogs;
@override@JsonKey(name: 'gross_profit') final  String? grossProfit;
/// The وسيط lines that went past «جاهزة» without a vendor cost — taken before that box was
/// required — and so leave [grossProfit] unknown until somebody records one. Only sent to a
/// holder of `products.view_cost`; empty for everybody else. See OUTSOURCED-PRODUCTS.md §6.2.
 final  List<int> _linesAwaitingVendorCost;
/// The وسيط lines that went past «جاهزة» without a vendor cost — taken before that box was
/// required — and so leave [grossProfit] unknown until somebody records one. Only sent to a
/// holder of `products.view_cost`; empty for everybody else. See OUTSOURCED-PRODUCTS.md §6.2.
@override@JsonKey(name: 'lines_awaiting_vendor_cost') List<int> get linesAwaitingVendorCost {
  if (_linesAwaitingVendorCost is EqualUnmodifiableListView) return _linesAwaitingVendorCost;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linesAwaitingVendorCost);
}

/// Which shelf this run came off, and when — both null until the order reaches «جاهزة», and
/// never rewritten after. That is later than it used to be, and deliberately: an order's
/// lines are frozen by «جاهزة» but still editable through «قيد الطباعة», so stock now leaves
/// the warehouse against quantities nobody can still change underneath it.
@override@JsonKey(name: 'fulfillment_warehouse_id') final  int? fulfillmentWarehouseId;
@override@JsonKey(name: 'stock_deducted_at') final  DateTime? stockDeductedAt;
/// Who is making it, for an order a vendor executes. Null on everything we make ourselves.
@override@JsonKey(name: 'vendor_id') final  int? vendorId;
/// The vendor's name **as this order said it**, snapshotted the way [cityName] is. A vendor
/// renamed since keeps its new name everywhere except here, which is the point of storing
/// it — show this, never a lookup.
@override@JsonKey(name: 'vendor_name') final  String? vendorName;
/// When the job went out to the vendor. Null until it does, and forever on an order that
/// never walks the وسيط road.
@override@JsonKey(name: 'manufacturing_started_at') final  DateTime? manufacturingStartedAt;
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
@override@JsonKey(name: 'total_weight') final  String? totalWeight;
@override@JsonKey(name: 'placed_at') final  DateTime? placedAt;
@override@JsonKey(name: 'delivered_at') final  DateTime? deliveredAt;
@override@JsonKey(name: 'settled_at') final  DateTime? settledAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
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
@override@JsonKey(name: 'deleted_at') final  DateTime? deletedAt;
/// What deleting this order — or restoring it — would do to the warehouse, in the server's
/// own Arabic. Null on every list row; see [StockEffect] for why it is built only for an
/// order somebody actually opened, and why not one word of it is written in Dart.
@override@JsonKey(name: 'stock_effect') final  StockEffect? stockEffect;
/// Who took the order. Null on the list — the server sends it with the full order only —
/// and for an order raised by a seeder or a console command.
///
/// Read by «ملاحظات الطلبية»: the order's own note is the one note with no transition
/// behind it, and this is the closest thing anybody recorded about who wrote it.
@override@JsonKey(name: 'created_by') final  OrderActor? createdBy;
/// The bundle this order travels in, or null. The key can be missing on some endpoints,
/// which reads the same as null.
@override final  OrderBundleRef? bundle;
/// Where this order sits in the **active** print schedule, or null. The key is sent only by
/// the order lists and the bundle; elsewhere it is missing, which reads the same.
@override@JsonKey(name: 'print_schedule') final  PrintScheduleTag? printSchedule;
/// What the press would make for this order, as decimal strings: printed lines only, shortage
/// excluded. Sent only by the print schedule's candidates list; elsewhere missing, which
/// reads the same as null.
@override@JsonKey(name: 'print_bags') final  String? printBags;
@override@JsonKey(name: 'print_kilos') final  String? printKilos;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.productionFlowLabel, productionFlowLabel) || other.productionFlowLabel == productionFlowLabel)&&(identical(other.productionFlow, productionFlow) || other.productionFlow == productionFlow)&&(identical(other.isFinal, isFinal) || other.isFinal == isFinal)&&(identical(other.isClosed, isClosed) || other.isClosed == isClosed)&&(identical(other.isUrgent, isUrgent) || other.isUrgent == isUrgent)&&(identical(other.orderType, orderType) || other.orderType == orderType)&&(identical(other.orderTypeLabel, orderTypeLabel) || other.orderTypeLabel == orderTypeLabel)&&(identical(other.isLate, isLate) || other.isLate == isLate)&&(identical(other.readyMessageApplies, readyMessageApplies) || other.readyMessageApplies == readyMessageApplies)&&(identical(other.isReadyMessageSent, isReadyMessageSent) || other.isReadyMessageSent == isReadyMessageSent)&&(identical(other.readyMessageSentAt, readyMessageSentAt) || other.readyMessageSentAt == readyMessageSentAt)&&(identical(other.readyMessageSentBy, readyMessageSentBy) || other.readyMessageSentBy == readyMessageSentBy)&&(identical(other.readyMessageText, readyMessageText) || other.readyMessageText == readyMessageText)&&(identical(other.returnMessageApplies, returnMessageApplies) || other.returnMessageApplies == returnMessageApplies)&&(identical(other.isReturnMessageSent, isReturnMessageSent) || other.isReturnMessageSent == isReturnMessageSent)&&(identical(other.returnMessageSentAt, returnMessageSentAt) || other.returnMessageSentAt == returnMessageSentAt)&&(identical(other.returnMessageSentBy, returnMessageSentBy) || other.returnMessageSentBy == returnMessageSentBy)&&(identical(other.returnMessageText, returnMessageText) || other.returnMessageText == returnMessageText)&&(identical(other.vendorMessageApplies, vendorMessageApplies) || other.vendorMessageApplies == vendorMessageApplies)&&(identical(other.isVendorMessageSent, isVendorMessageSent) || other.isVendorMessageSent == isVendorMessageSent)&&(identical(other.vendorMessageSentAt, vendorMessageSentAt) || other.vendorMessageSentAt == vendorMessageSentAt)&&(identical(other.vendorMessageSentBy, vendorMessageSentBy) || other.vendorMessageSentBy == vendorMessageSentBy)&&(identical(other.vendorMessageText, vendorMessageText) || other.vendorMessageText == vendorMessageText)&&(identical(other.courierMessageText, courierMessageText) || other.courierMessageText == courierMessageText)&&(identical(other.depositExpectedAmount, depositExpectedAmount) || other.depositExpectedAmount == depositExpectedAmount)&&(identical(other.depositExpectedMethod, depositExpectedMethod) || other.depositExpectedMethod == depositExpectedMethod)&&(identical(other.depositExpectedMethodLabel, depositExpectedMethodLabel) || other.depositExpectedMethodLabel == depositExpectedMethodLabel)&&(identical(other.depositPaidAt, depositPaidAt) || other.depositPaidAt == depositPaidAt)&&(identical(other.isDepositReceived, isDepositReceived) || other.isDepositReceived == isDepositReceived)&&(identical(other.depositConfirmedAt, depositConfirmedAt) || other.depositConfirmedAt == depositConfirmedAt)&&(identical(other.canConfirmDeposit, canConfirmDeposit) || other.canConfirmDeposit == canConfirmDeposit)&&(identical(other.awaitsDepositConfirmation, awaitsDepositConfirmation) || other.awaitsDepositConfirmation == awaitsDepositConfirmation)&&(identical(other.depositClaimedBy, depositClaimedBy) || other.depositClaimedBy == depositClaimedBy)&&(identical(other.depositConfirmedBy, depositConfirmedBy) || other.depositConfirmedBy == depositConfirmedBy)&&(identical(other.isPartiallyDelivered, isPartiallyDelivered) || other.isPartiallyDelivered == isPartiallyDelivered)&&const DeepCollectionEquality().equals(other.availableTransitions, _availableTransitions)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.designSource, designSource) || other.designSource == designSource)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.fulfilmentTypeLabel, fulfilmentTypeLabel) || other.fulfilmentTypeLabel == fulfilmentTypeLabel)&&(identical(other.isOfficePickup, isOfficePickup) || other.isOfficePickup == isOfficePickup)&&(identical(other.designSourceLabel, designSourceLabel) || other.designSourceLabel == designSourceLabel)&&(identical(other.itemsTotal, itemsTotal) || other.itemsTotal == itemsTotal)&&(identical(other.designFee, designFee) || other.designFee == designFee)&&(identical(other.invoiceDesignFee, invoiceDesignFee) || other.invoiceDesignFee == invoiceDesignFee)&&(identical(other.designFeeIsAuto, designFeeIsAuto) || other.designFeeIsAuto == designFeeIsAuto)&&(identical(other.deliveryPrice, deliveryPrice) || other.deliveryPrice == deliveryPrice)&&(identical(other.deliveryPaidBy, deliveryPaidBy) || other.deliveryPaidBy == deliveryPaidBy)&&(identical(other.deliveryPaidByLabel, deliveryPaidByLabel) || other.deliveryPaidByLabel == deliveryPaidByLabel)&&(identical(other.deliveryCost, deliveryCost) || other.deliveryCost == deliveryCost)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.additionalCost, additionalCost) || other.additionalCost == additionalCost)&&(identical(other.additionalCostReason, additionalCostReason) || other.additionalCostReason == additionalCostReason)&&(identical(other.additionalCostReasonLabel, additionalCostReasonLabel) || other.additionalCostReasonLabel == additionalCostReasonLabel)&&(identical(other.additionalCostNote, additionalCostNote) || other.additionalCostNote == additionalCostNote)&&(identical(other.isCompensation, isCompensation) || other.isCompensation == isCompensation)&&(identical(other.compensationReason, compensationReason) || other.compensationReason == compensationReason)&&(identical(other.compensationReasonLabel, compensationReasonLabel) || other.compensationReasonLabel == compensationReasonLabel)&&(identical(other.compensationNote, compensationNote) || other.compensationNote == compensationNote)&&(identical(other.compensatesOrderId, compensatesOrderId) || other.compensatesOrderId == compensatesOrderId)&&(identical(other.compensatesOrderCode, compensatesOrderCode) || other.compensatesOrderCode == compensatesOrderCode)&&const DeepCollectionEquality().equals(other.compensatedBy, _compensatedBy)&&(identical(other.grandTotal, grandTotal) || other.grandTotal == grandTotal)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.writtenOffAmount, writtenOffAmount) || other.writtenOffAmount == writtenOffAmount)&&(identical(other.carrierSettledAmount, carrierSettledAmount) || other.carrierSettledAmount == carrierSettledAmount)&&(identical(other.excessAmount, excessAmount) || other.excessAmount == excessAmount)&&(identical(other.excessRevenueAmount, excessRevenueAmount) || other.excessRevenueAmount == excessRevenueAmount)&&(identical(other.remainingAmount, remainingAmount) || other.remainingAmount == remainingAmount)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.paymentStatusLabel, paymentStatusLabel) || other.paymentStatusLabel == paymentStatusLabel)&&(identical(other.hasUnrecordedMoney, hasUnrecordedMoney) || other.hasUnrecordedMoney == hasUnrecordedMoney)&&(identical(other.collectedAmount, collectedAmount) || other.collectedAmount == collectedAmount)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.customerShopId, customerShopId) || other.customerShopId == customerShopId)&&(identical(other.regionName, regionName) || other.regionName == regionName)&&(identical(other.customerShopName, customerShopName) || other.customerShopName == customerShopName)&&(identical(other.recipientName, recipientName) || other.recipientName == recipientName)&&(identical(other.recipientPhone, recipientPhone) || other.recipientPhone == recipientPhone)&&(identical(other.addressDetails, addressDetails) || other.addressDetails == addressDetails)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.shippingCompany, shippingCompany) || other.shippingCompany == shippingCompany)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.nawrisParcel, nawrisParcel) || other.nawrisParcel == nawrisParcel)&&(identical(other.courierPhone, courierPhone) || other.courierPhone == courierPhone)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.undoStatusTo, undoStatusTo) || other.undoStatusTo == undoStatusTo)&&(identical(other.undoStatusToLabel, undoStatusToLabel) || other.undoStatusToLabel == undoStatusToLabel)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.itemsAreEditable, itemsAreEditable) || other.itemsAreEditable == itemsAreEditable)&&(identical(other.manageLines, manageLines) || other.manageLines == manageLines)&&const DeepCollectionEquality().equals(other.lineEdits, _lineEdits)&&(identical(other.itemEditsMoveStock, itemEditsMoveStock) || other.itemEditsMoveStock == itemEditsMoveStock)&&(identical(other.benchIsFixed, benchIsFixed) || other.benchIsFixed == benchIsFixed)&&(identical(other.designsAreEditable, designsAreEditable) || other.designsAreEditable == designsAreEditable)&&(identical(other.destinationIsEditable, destinationIsEditable) || other.destinationIsEditable == destinationIsEditable)&&(identical(other.discountIsEditable, discountIsEditable) || other.discountIsEditable == discountIsEditable)&&(identical(other.canChangeDeliveryPayer, canChangeDeliveryPayer) || other.canChangeDeliveryPayer == canChangeDeliveryPayer)&&const DeepCollectionEquality().equals(other.deliveryPayerWarnings, _deliveryPayerWarnings)&&(identical(other.canChangeCompensation, canChangeCompensation) || other.canChangeCompensation == canChangeCompensation)&&(identical(other.canSetDesignFee, canSetDesignFee) || other.canSetDesignFee == canSetDesignFee)&&(identical(other.itemsCount, itemsCount) || other.itemsCount == itemsCount)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.designs, _designs)&&const DeepCollectionEquality().equals(other.transitions, _transitions)&&(identical(other.totalCogs, totalCogs) || other.totalCogs == totalCogs)&&(identical(other.grossProfit, grossProfit) || other.grossProfit == grossProfit)&&const DeepCollectionEquality().equals(other.linesAwaitingVendorCost, _linesAwaitingVendorCost)&&(identical(other.fulfillmentWarehouseId, fulfillmentWarehouseId) || other.fulfillmentWarehouseId == fulfillmentWarehouseId)&&(identical(other.stockDeductedAt, stockDeductedAt) || other.stockDeductedAt == stockDeductedAt)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.vendorName, vendorName) || other.vendorName == vendorName)&&(identical(other.manufacturingStartedAt, manufacturingStartedAt) || other.manufacturingStartedAt == manufacturingStartedAt)&&(identical(other.totalWeight, totalWeight) || other.totalWeight == totalWeight)&&(identical(other.placedAt, placedAt) || other.placedAt == placedAt)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.stockEffect, stockEffect) || other.stockEffect == stockEffect)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.bundle, bundle) || other.bundle == bundle)&&(identical(other.printSchedule, printSchedule) || other.printSchedule == printSchedule)&&(identical(other.printBags, printBags) || other.printBags == printBags)&&(identical(other.printKilos, printKilos) || other.printKilos == printKilos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,code,status,statusLabel,productionFlowLabel,productionFlow,isFinal,isClosed,isUrgent,orderType,orderTypeLabel,isLate,readyMessageApplies,isReadyMessageSent,readyMessageSentAt,readyMessageSentBy,readyMessageText,returnMessageApplies,isReturnMessageSent,returnMessageSentAt,returnMessageSentBy,returnMessageText,vendorMessageApplies,isVendorMessageSent,vendorMessageSentAt,vendorMessageSentBy,vendorMessageText,courierMessageText,depositExpectedAmount,depositExpectedMethod,depositExpectedMethodLabel,depositPaidAt,isDepositReceived,depositConfirmedAt,canConfirmDeposit,awaitsDepositConfirmation,depositClaimedBy,depositConfirmedBy,isPartiallyDelivered,const DeepCollectionEquality().hash(_availableTransitions),customerId,cityId,designSource,cityName,fulfilmentTypeLabel,isOfficePickup,designSourceLabel,itemsTotal,designFee,invoiceDesignFee,designFeeIsAuto,deliveryPrice,deliveryPaidBy,deliveryPaidByLabel,deliveryCost,discount,additionalCost,additionalCostReason,additionalCostReasonLabel,additionalCostNote,isCompensation,compensationReason,compensationReasonLabel,compensationNote,compensatesOrderId,compensatesOrderCode,const DeepCollectionEquality().hash(_compensatedBy),grandTotal,paidAmount,writtenOffAmount,carrierSettledAmount,excessAmount,excessRevenueAmount,remainingAmount,paymentStatus,paymentStatusLabel,hasUnrecordedMoney,collectedAmount,customer,regionId,customerShopId,regionName,customerShopName,recipientName,recipientPhone,addressDetails,notes,shippingCompany,trackingNumber,nawrisParcel,courierPhone,cancellationReason,undoStatusTo,undoStatusToLabel,progress,itemsAreEditable,manageLines,const DeepCollectionEquality().hash(_lineEdits),itemEditsMoveStock,benchIsFixed,designsAreEditable,destinationIsEditable,discountIsEditable,canChangeDeliveryPayer,const DeepCollectionEquality().hash(_deliveryPayerWarnings),canChangeCompensation,canSetDesignFee,itemsCount,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_designs),const DeepCollectionEquality().hash(_transitions),totalCogs,grossProfit,const DeepCollectionEquality().hash(_linesAwaitingVendorCost),fulfillmentWarehouseId,stockDeductedAt,vendorId,vendorName,manufacturingStartedAt,totalWeight,placedAt,deliveredAt,settledAt,createdAt,deletedAt,stockEffect,createdBy,bundle,printSchedule,printBags,printKilos]);
}

@override
String toString() {
    return 'Order(id: $id, code: $code, status: $status, statusLabel: $statusLabel, productionFlowLabel: $productionFlowLabel, productionFlow: $productionFlow, isFinal: $isFinal, isClosed: $isClosed, isUrgent: $isUrgent, orderType: $orderType, orderTypeLabel: $orderTypeLabel, isLate: $isLate, readyMessageApplies: $readyMessageApplies, isReadyMessageSent: $isReadyMessageSent, readyMessageSentAt: $readyMessageSentAt, readyMessageSentBy: $readyMessageSentBy, readyMessageText: $readyMessageText, returnMessageApplies: $returnMessageApplies, isReturnMessageSent: $isReturnMessageSent, returnMessageSentAt: $returnMessageSentAt, returnMessageSentBy: $returnMessageSentBy, returnMessageText: $returnMessageText, vendorMessageApplies: $vendorMessageApplies, isVendorMessageSent: $isVendorMessageSent, vendorMessageSentAt: $vendorMessageSentAt, vendorMessageSentBy: $vendorMessageSentBy, vendorMessageText: $vendorMessageText, courierMessageText: $courierMessageText, depositExpectedAmount: $depositExpectedAmount, depositExpectedMethod: $depositExpectedMethod, depositExpectedMethodLabel: $depositExpectedMethodLabel, depositPaidAt: $depositPaidAt, isDepositReceived: $isDepositReceived, depositConfirmedAt: $depositConfirmedAt, canConfirmDeposit: $canConfirmDeposit, awaitsDepositConfirmation: $awaitsDepositConfirmation, depositClaimedBy: $depositClaimedBy, depositConfirmedBy: $depositConfirmedBy, isPartiallyDelivered: $isPartiallyDelivered, availableTransitions: $availableTransitions, customerId: $customerId, cityId: $cityId, designSource: $designSource, cityName: $cityName, fulfilmentTypeLabel: $fulfilmentTypeLabel, isOfficePickup: $isOfficePickup, designSourceLabel: $designSourceLabel, itemsTotal: $itemsTotal, designFee: $designFee, invoiceDesignFee: $invoiceDesignFee, designFeeIsAuto: $designFeeIsAuto, deliveryPrice: $deliveryPrice, deliveryPaidBy: $deliveryPaidBy, deliveryPaidByLabel: $deliveryPaidByLabel, deliveryCost: $deliveryCost, discount: $discount, additionalCost: $additionalCost, additionalCostReason: $additionalCostReason, additionalCostReasonLabel: $additionalCostReasonLabel, additionalCostNote: $additionalCostNote, isCompensation: $isCompensation, compensationReason: $compensationReason, compensationReasonLabel: $compensationReasonLabel, compensationNote: $compensationNote, compensatesOrderId: $compensatesOrderId, compensatesOrderCode: $compensatesOrderCode, compensatedBy: $compensatedBy, grandTotal: $grandTotal, paidAmount: $paidAmount, writtenOffAmount: $writtenOffAmount, carrierSettledAmount: $carrierSettledAmount, excessAmount: $excessAmount, excessRevenueAmount: $excessRevenueAmount, remainingAmount: $remainingAmount, paymentStatus: $paymentStatus, paymentStatusLabel: $paymentStatusLabel, hasUnrecordedMoney: $hasUnrecordedMoney, collectedAmount: $collectedAmount, customer: $customer, regionId: $regionId, customerShopId: $customerShopId, regionName: $regionName, customerShopName: $customerShopName, recipientName: $recipientName, recipientPhone: $recipientPhone, addressDetails: $addressDetails, notes: $notes, shippingCompany: $shippingCompany, trackingNumber: $trackingNumber, nawrisParcel: $nawrisParcel, courierPhone: $courierPhone, cancellationReason: $cancellationReason, undoStatusTo: $undoStatusTo, undoStatusToLabel: $undoStatusToLabel, progress: $progress, itemsAreEditable: $itemsAreEditable, manageLines: $manageLines, lineEdits: $lineEdits, itemEditsMoveStock: $itemEditsMoveStock, benchIsFixed: $benchIsFixed, designsAreEditable: $designsAreEditable, destinationIsEditable: $destinationIsEditable, discountIsEditable: $discountIsEditable, canChangeDeliveryPayer: $canChangeDeliveryPayer, deliveryPayerWarnings: $deliveryPayerWarnings, canChangeCompensation: $canChangeCompensation, canSetDesignFee: $canSetDesignFee, itemsCount: $itemsCount, items: $items, designs: $designs, transitions: $transitions, totalCogs: $totalCogs, grossProfit: $grossProfit, linesAwaitingVendorCost: $linesAwaitingVendorCost, fulfillmentWarehouseId: $fulfillmentWarehouseId, stockDeductedAt: $stockDeductedAt, vendorId: $vendorId, vendorName: $vendorName, manufacturingStartedAt: $manufacturingStartedAt, totalWeight: $totalWeight, placedAt: $placedAt, deliveredAt: $deliveredAt, settledAt: $settledAt, createdAt: $createdAt, deletedAt: $deletedAt, stockEffect: $stockEffect, createdBy: $createdBy, bundle: $bundle, printSchedule: $printSchedule, printBags: $printBags, printKilos: $printKilos)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 int id, String code,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'production_flow_label') String productionFlowLabel,@JsonKey(name: 'production_flow', unknownEnumValue: OrderFlow.unknown) OrderFlow productionFlow,@JsonKey(name: 'is_final') bool isFinal,@JsonKey(name: 'is_closed') bool isClosed,@JsonKey(name: 'is_urgent') bool isUrgent,@JsonKey(name: 'order_type') String orderType,@JsonKey(name: 'order_type_label') String orderTypeLabel,@JsonKey(name: 'is_late') bool isLate,@JsonKey(name: 'ready_message_applies') bool readyMessageApplies,@JsonKey(name: 'is_ready_message_sent') bool isReadyMessageSent,@JsonKey(name: 'ready_message_sent_at') DateTime? readyMessageSentAt,@JsonKey(name: 'ready_message_sent_by') OrderActor? readyMessageSentBy,@JsonKey(name: 'ready_message_text') String? readyMessageText,@JsonKey(name: 'return_message_applies') bool returnMessageApplies,@JsonKey(name: 'is_return_message_sent') bool isReturnMessageSent,@JsonKey(name: 'return_message_sent_at') DateTime? returnMessageSentAt,@JsonKey(name: 'return_message_sent_by') OrderActor? returnMessageSentBy,@JsonKey(name: 'return_message_text') String? returnMessageText,@JsonKey(name: 'vendor_message_applies') bool vendorMessageApplies,@JsonKey(name: 'is_vendor_message_sent') bool isVendorMessageSent,@JsonKey(name: 'vendor_message_sent_at') DateTime? vendorMessageSentAt,@JsonKey(name: 'vendor_message_sent_by') OrderActor? vendorMessageSentBy,@JsonKey(name: 'vendor_message_text') String? vendorMessageText,@JsonKey(name: 'courier_message_text') String? courierMessageText,@JsonKey(name: 'deposit_expected_amount') String? depositExpectedAmount,@JsonKey(name: 'deposit_expected_method') String? depositExpectedMethod,@JsonKey(name: 'deposit_expected_method_label') String? depositExpectedMethodLabel,@JsonKey(name: 'deposit_paid_at') DateTime? depositPaidAt,@JsonKey(name: 'is_deposit_received') bool isDepositReceived,@JsonKey(name: 'deposit_confirmed_at') DateTime? depositConfirmedAt,@JsonKey(name: 'can_confirm_deposit') bool canConfirmDeposit,@JsonKey(name: 'awaits_deposit_confirmation') bool awaitsDepositConfirmation,@JsonKey(name: 'deposit_claimed_by') OrderActor? depositClaimedBy,@JsonKey(name: 'deposit_confirmed_by') OrderActor? depositConfirmedBy,@JsonKey(name: 'is_partially_delivered') bool? isPartiallyDelivered,@JsonKey(name: 'available_transitions') List<OrderTransition> availableTransitions,@JsonKey(name: 'customer_id') int customerId,@JsonKey(name: 'city_id') int cityId,@JsonKey(name: 'design_source') String designSource,@JsonKey(name: 'city_name') String cityName,@JsonKey(name: 'fulfilment_type_label') String fulfilmentTypeLabel,@JsonKey(name: 'is_office_pickup') bool isOfficePickup,@JsonKey(name: 'design_source_label') String designSourceLabel,@JsonKey(name: 'items_total') String itemsTotal,@JsonKey(name: 'design_fee') String designFee,@JsonKey(name: 'invoice_design_fee') String? invoiceDesignFee,@JsonKey(name: 'design_fee_is_auto') bool designFeeIsAuto,@JsonKey(name: 'delivery_price') String deliveryPrice,@JsonKey(name: 'delivery_paid_by') String deliveryPaidBy,@JsonKey(name: 'delivery_paid_by_label') String deliveryPaidByLabel,@JsonKey(name: 'delivery_cost') String deliveryCost, String discount,@JsonKey(name: 'additional_cost') String additionalCost,@JsonKey(name: 'additional_cost_reason', unknownEnumValue: AdditionalCostReason.unknown) AdditionalCostReason? additionalCostReason,@JsonKey(name: 'additional_cost_reason_label') String? additionalCostReasonLabel,@JsonKey(name: 'additional_cost_note') String? additionalCostNote,@JsonKey(name: 'is_compensation') bool isCompensation,@JsonKey(name: 'compensation_reason') String? compensationReason,@JsonKey(name: 'compensation_reason_label') String? compensationReasonLabel,@JsonKey(name: 'compensation_note') String? compensationNote,@JsonKey(name: 'compensates_order_id') int? compensatesOrderId,@JsonKey(name: 'compensates_order_code') String? compensatesOrderCode,@JsonKey(name: 'compensated_by') List<SharedParcelOrder> compensatedBy,@JsonKey(name: 'grand_total') String grandTotal,@JsonKey(name: 'paid_amount') String paidAmount,@JsonKey(name: 'written_off_amount') String writtenOffAmount,@JsonKey(name: 'carrier_settled_amount') String carrierSettledAmount,@JsonKey(name: 'excess_amount') String excessAmount,@JsonKey(name: 'excess_revenue_amount') String excessRevenueAmount,@JsonKey(name: 'remaining_amount') String remainingAmount,@JsonKey(name: 'payment_status', unknownEnumValue: PaymentStatus.unknown) PaymentStatus paymentStatus,@JsonKey(name: 'payment_status_label') String paymentStatusLabel,@JsonKey(name: 'has_unrecorded_money') bool hasUnrecordedMoney,@JsonKey(name: 'collected_amount') String? collectedAmount, Customer? customer,@JsonKey(name: 'region_id') int? regionId,@JsonKey(name: 'customer_shop_id') int? customerShopId,@JsonKey(name: 'region_name') String? regionName,@JsonKey(name: 'customer_shop_name') String? customerShopName,@JsonKey(name: 'recipient_name') String? recipientName,@JsonKey(name: 'recipient_phone') String? recipientPhone,@JsonKey(name: 'address_details') String? addressDetails, String? notes,@JsonKey(name: 'shipping_company') String? shippingCompany,@JsonKey(name: 'tracking_number') String? trackingNumber,@JsonKey(name: 'nawris_parcel') NawrisParcelRef? nawrisParcel,@JsonKey(name: 'courier_phone') String? courierPhone,@JsonKey(name: 'cancellation_reason') String? cancellationReason,@JsonKey(name: 'undo_status_to', unknownEnumValue: OrderStatus.unknown) OrderStatus? undoStatusTo,@JsonKey(name: 'undo_status_to_label') String? undoStatusToLabel, OrderProgress progress,@JsonKey(name: 'items_are_editable') bool itemsAreEditable,@JsonKey(name: 'manage_lines') LineManagement? manageLines,@JsonKey(name: 'line_edits') List<OrderLineEdit>? lineEdits,@JsonKey(name: 'item_edits_move_stock') bool itemEditsMoveStock,@JsonKey(name: 'bench_is_fixed') bool benchIsFixed,@JsonKey(name: 'designs_are_editable') bool designsAreEditable,@JsonKey(name: 'destination_is_editable') bool destinationIsEditable,@JsonKey(name: 'discount_is_editable') bool discountIsEditable,@JsonKey(name: 'can_change_delivery_payer') bool canChangeDeliveryPayer,@JsonKey(name: 'delivery_payer_warnings') List<String> deliveryPayerWarnings,@JsonKey(name: 'can_change_compensation') bool canChangeCompensation,@JsonKey(name: 'can_set_design_fee') bool canSetDesignFee,@JsonKey(name: 'items_count') int? itemsCount, List<OrderItem>? items, List<OrderDesign>? designs, List<OrderTransitionRecord>? transitions,@JsonKey(name: 'total_cogs') String? totalCogs,@JsonKey(name: 'gross_profit') String? grossProfit,@JsonKey(name: 'lines_awaiting_vendor_cost') List<int> linesAwaitingVendorCost,@JsonKey(name: 'fulfillment_warehouse_id') int? fulfillmentWarehouseId,@JsonKey(name: 'stock_deducted_at') DateTime? stockDeductedAt,@JsonKey(name: 'vendor_id') int? vendorId,@JsonKey(name: 'vendor_name') String? vendorName,@JsonKey(name: 'manufacturing_started_at') DateTime? manufacturingStartedAt,@JsonKey(name: 'total_weight') String? totalWeight,@JsonKey(name: 'placed_at') DateTime? placedAt,@JsonKey(name: 'delivered_at') DateTime? deliveredAt,@JsonKey(name: 'settled_at') DateTime? settledAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'deleted_at') DateTime? deletedAt,@JsonKey(name: 'stock_effect') StockEffect? stockEffect,@JsonKey(name: 'created_by') OrderActor? createdBy, OrderBundleRef? bundle,@JsonKey(name: 'print_schedule') PrintScheduleTag? printSchedule,@JsonKey(name: 'print_bags') String? printBags,@JsonKey(name: 'print_kilos') String? printKilos
});


@override $OrderActorCopyWith<$Res>? get readyMessageSentBy;@override $OrderActorCopyWith<$Res>? get returnMessageSentBy;@override $OrderActorCopyWith<$Res>? get vendorMessageSentBy;@override $OrderActorCopyWith<$Res>? get depositClaimedBy;@override $OrderActorCopyWith<$Res>? get depositConfirmedBy;@override $CustomerCopyWith<$Res>? get customer;@override $NawrisParcelRefCopyWith<$Res>? get nawrisParcel;@override $OrderProgressCopyWith<$Res> get progress;@override $LineManagementCopyWith<$Res>? get manageLines;@override $StockEffectCopyWith<$Res>? get stockEffect;@override $OrderActorCopyWith<$Res>? get createdBy;@override $OrderBundleRefCopyWith<$Res>? get bundle;@override $PrintScheduleTagCopyWith<$Res>? get printSchedule;

}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? status = null,Object? statusLabel = null,Object? productionFlowLabel = null,Object? productionFlow = null,Object? isFinal = null,Object? isClosed = null,Object? isUrgent = null,Object? orderType = null,Object? orderTypeLabel = null,Object? isLate = null,Object? readyMessageApplies = null,Object? isReadyMessageSent = null,Object? readyMessageSentAt = freezed,Object? readyMessageSentBy = freezed,Object? readyMessageText = freezed,Object? returnMessageApplies = null,Object? isReturnMessageSent = null,Object? returnMessageSentAt = freezed,Object? returnMessageSentBy = freezed,Object? returnMessageText = freezed,Object? vendorMessageApplies = null,Object? isVendorMessageSent = null,Object? vendorMessageSentAt = freezed,Object? vendorMessageSentBy = freezed,Object? vendorMessageText = freezed,Object? courierMessageText = freezed,Object? depositExpectedAmount = freezed,Object? depositExpectedMethod = freezed,Object? depositExpectedMethodLabel = freezed,Object? depositPaidAt = freezed,Object? isDepositReceived = null,Object? depositConfirmedAt = freezed,Object? canConfirmDeposit = null,Object? awaitsDepositConfirmation = null,Object? depositClaimedBy = freezed,Object? depositConfirmedBy = freezed,Object? isPartiallyDelivered = freezed,Object? availableTransitions = null,Object? customerId = null,Object? cityId = null,Object? designSource = null,Object? cityName = null,Object? fulfilmentTypeLabel = null,Object? isOfficePickup = null,Object? designSourceLabel = null,Object? itemsTotal = null,Object? designFee = null,Object? invoiceDesignFee = freezed,Object? designFeeIsAuto = null,Object? deliveryPrice = null,Object? deliveryPaidBy = null,Object? deliveryPaidByLabel = null,Object? deliveryCost = null,Object? discount = null,Object? additionalCost = null,Object? additionalCostReason = freezed,Object? additionalCostReasonLabel = freezed,Object? additionalCostNote = freezed,Object? isCompensation = null,Object? compensationReason = freezed,Object? compensationReasonLabel = freezed,Object? compensationNote = freezed,Object? compensatesOrderId = freezed,Object? compensatesOrderCode = freezed,Object? compensatedBy = null,Object? grandTotal = null,Object? paidAmount = null,Object? writtenOffAmount = null,Object? carrierSettledAmount = null,Object? excessAmount = null,Object? excessRevenueAmount = null,Object? remainingAmount = null,Object? paymentStatus = null,Object? paymentStatusLabel = null,Object? hasUnrecordedMoney = null,Object? collectedAmount = freezed,Object? customer = freezed,Object? regionId = freezed,Object? customerShopId = freezed,Object? regionName = freezed,Object? customerShopName = freezed,Object? recipientName = freezed,Object? recipientPhone = freezed,Object? addressDetails = freezed,Object? notes = freezed,Object? shippingCompany = freezed,Object? trackingNumber = freezed,Object? nawrisParcel = freezed,Object? courierPhone = freezed,Object? cancellationReason = freezed,Object? undoStatusTo = freezed,Object? undoStatusToLabel = freezed,Object? progress = null,Object? itemsAreEditable = null,Object? manageLines = freezed,Object? lineEdits = freezed,Object? itemEditsMoveStock = null,Object? benchIsFixed = null,Object? designsAreEditable = null,Object? destinationIsEditable = null,Object? discountIsEditable = null,Object? canChangeDeliveryPayer = null,Object? deliveryPayerWarnings = null,Object? canChangeCompensation = null,Object? canSetDesignFee = null,Object? itemsCount = freezed,Object? items = freezed,Object? designs = freezed,Object? transitions = freezed,Object? totalCogs = freezed,Object? grossProfit = freezed,Object? linesAwaitingVendorCost = null,Object? fulfillmentWarehouseId = freezed,Object? stockDeductedAt = freezed,Object? vendorId = freezed,Object? vendorName = freezed,Object? manufacturingStartedAt = freezed,Object? totalWeight = freezed,Object? placedAt = freezed,Object? deliveredAt = freezed,Object? settledAt = freezed,Object? createdAt = freezed,Object? deletedAt = freezed,Object? stockEffect = freezed,Object? createdBy = freezed,Object? bundle = freezed,Object? printSchedule = freezed,Object? printBags = freezed,Object? printKilos = freezed,}) {
  return _then(_Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,productionFlowLabel: null == productionFlowLabel ? _self.productionFlowLabel : productionFlowLabel // ignore: cast_nullable_to_non_nullable
as String,productionFlow: null == productionFlow ? _self.productionFlow : productionFlow // ignore: cast_nullable_to_non_nullable
as OrderFlow,isFinal: null == isFinal ? _self.isFinal : isFinal // ignore: cast_nullable_to_non_nullable
as bool,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,isUrgent: null == isUrgent ? _self.isUrgent : isUrgent // ignore: cast_nullable_to_non_nullable
as bool,orderType: null == orderType ? _self.orderType : orderType // ignore: cast_nullable_to_non_nullable
as String,orderTypeLabel: null == orderTypeLabel ? _self.orderTypeLabel : orderTypeLabel // ignore: cast_nullable_to_non_nullable
as String,isLate: null == isLate ? _self.isLate : isLate // ignore: cast_nullable_to_non_nullable
as bool,readyMessageApplies: null == readyMessageApplies ? _self.readyMessageApplies : readyMessageApplies // ignore: cast_nullable_to_non_nullable
as bool,isReadyMessageSent: null == isReadyMessageSent ? _self.isReadyMessageSent : isReadyMessageSent // ignore: cast_nullable_to_non_nullable
as bool,readyMessageSentAt: freezed == readyMessageSentAt ? _self.readyMessageSentAt : readyMessageSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,readyMessageSentBy: freezed == readyMessageSentBy ? _self.readyMessageSentBy : readyMessageSentBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,readyMessageText: freezed == readyMessageText ? _self.readyMessageText : readyMessageText // ignore: cast_nullable_to_non_nullable
as String?,returnMessageApplies: null == returnMessageApplies ? _self.returnMessageApplies : returnMessageApplies // ignore: cast_nullable_to_non_nullable
as bool,isReturnMessageSent: null == isReturnMessageSent ? _self.isReturnMessageSent : isReturnMessageSent // ignore: cast_nullable_to_non_nullable
as bool,returnMessageSentAt: freezed == returnMessageSentAt ? _self.returnMessageSentAt : returnMessageSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,returnMessageSentBy: freezed == returnMessageSentBy ? _self.returnMessageSentBy : returnMessageSentBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,returnMessageText: freezed == returnMessageText ? _self.returnMessageText : returnMessageText // ignore: cast_nullable_to_non_nullable
as String?,vendorMessageApplies: null == vendorMessageApplies ? _self.vendorMessageApplies : vendorMessageApplies // ignore: cast_nullable_to_non_nullable
as bool,isVendorMessageSent: null == isVendorMessageSent ? _self.isVendorMessageSent : isVendorMessageSent // ignore: cast_nullable_to_non_nullable
as bool,vendorMessageSentAt: freezed == vendorMessageSentAt ? _self.vendorMessageSentAt : vendorMessageSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vendorMessageSentBy: freezed == vendorMessageSentBy ? _self.vendorMessageSentBy : vendorMessageSentBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,vendorMessageText: freezed == vendorMessageText ? _self.vendorMessageText : vendorMessageText // ignore: cast_nullable_to_non_nullable
as String?,courierMessageText: freezed == courierMessageText ? _self.courierMessageText : courierMessageText // ignore: cast_nullable_to_non_nullable
as String?,depositExpectedAmount: freezed == depositExpectedAmount ? _self.depositExpectedAmount : depositExpectedAmount // ignore: cast_nullable_to_non_nullable
as String?,depositExpectedMethod: freezed == depositExpectedMethod ? _self.depositExpectedMethod : depositExpectedMethod // ignore: cast_nullable_to_non_nullable
as String?,depositExpectedMethodLabel: freezed == depositExpectedMethodLabel ? _self.depositExpectedMethodLabel : depositExpectedMethodLabel // ignore: cast_nullable_to_non_nullable
as String?,depositPaidAt: freezed == depositPaidAt ? _self.depositPaidAt : depositPaidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDepositReceived: null == isDepositReceived ? _self.isDepositReceived : isDepositReceived // ignore: cast_nullable_to_non_nullable
as bool,depositConfirmedAt: freezed == depositConfirmedAt ? _self.depositConfirmedAt : depositConfirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canConfirmDeposit: null == canConfirmDeposit ? _self.canConfirmDeposit : canConfirmDeposit // ignore: cast_nullable_to_non_nullable
as bool,awaitsDepositConfirmation: null == awaitsDepositConfirmation ? _self.awaitsDepositConfirmation : awaitsDepositConfirmation // ignore: cast_nullable_to_non_nullable
as bool,depositClaimedBy: freezed == depositClaimedBy ? _self.depositClaimedBy : depositClaimedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,depositConfirmedBy: freezed == depositConfirmedBy ? _self.depositConfirmedBy : depositConfirmedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,isPartiallyDelivered: freezed == isPartiallyDelivered ? _self.isPartiallyDelivered : isPartiallyDelivered // ignore: cast_nullable_to_non_nullable
as bool?,availableTransitions: null == availableTransitions ? _self._availableTransitions : availableTransitions // ignore: cast_nullable_to_non_nullable
as List<OrderTransition>,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int,designSource: null == designSource ? _self.designSource : designSource // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,fulfilmentTypeLabel: null == fulfilmentTypeLabel ? _self.fulfilmentTypeLabel : fulfilmentTypeLabel // ignore: cast_nullable_to_non_nullable
as String,isOfficePickup: null == isOfficePickup ? _self.isOfficePickup : isOfficePickup // ignore: cast_nullable_to_non_nullable
as bool,designSourceLabel: null == designSourceLabel ? _self.designSourceLabel : designSourceLabel // ignore: cast_nullable_to_non_nullable
as String,itemsTotal: null == itemsTotal ? _self.itemsTotal : itemsTotal // ignore: cast_nullable_to_non_nullable
as String,designFee: null == designFee ? _self.designFee : designFee // ignore: cast_nullable_to_non_nullable
as String,invoiceDesignFee: freezed == invoiceDesignFee ? _self.invoiceDesignFee : invoiceDesignFee // ignore: cast_nullable_to_non_nullable
as String?,designFeeIsAuto: null == designFeeIsAuto ? _self.designFeeIsAuto : designFeeIsAuto // ignore: cast_nullable_to_non_nullable
as bool,deliveryPrice: null == deliveryPrice ? _self.deliveryPrice : deliveryPrice // ignore: cast_nullable_to_non_nullable
as String,deliveryPaidBy: null == deliveryPaidBy ? _self.deliveryPaidBy : deliveryPaidBy // ignore: cast_nullable_to_non_nullable
as String,deliveryPaidByLabel: null == deliveryPaidByLabel ? _self.deliveryPaidByLabel : deliveryPaidByLabel // ignore: cast_nullable_to_non_nullable
as String,deliveryCost: null == deliveryCost ? _self.deliveryCost : deliveryCost // ignore: cast_nullable_to_non_nullable
as String,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String,additionalCost: null == additionalCost ? _self.additionalCost : additionalCost // ignore: cast_nullable_to_non_nullable
as String,additionalCostReason: freezed == additionalCostReason ? _self.additionalCostReason : additionalCostReason // ignore: cast_nullable_to_non_nullable
as AdditionalCostReason?,additionalCostReasonLabel: freezed == additionalCostReasonLabel ? _self.additionalCostReasonLabel : additionalCostReasonLabel // ignore: cast_nullable_to_non_nullable
as String?,additionalCostNote: freezed == additionalCostNote ? _self.additionalCostNote : additionalCostNote // ignore: cast_nullable_to_non_nullable
as String?,isCompensation: null == isCompensation ? _self.isCompensation : isCompensation // ignore: cast_nullable_to_non_nullable
as bool,compensationReason: freezed == compensationReason ? _self.compensationReason : compensationReason // ignore: cast_nullable_to_non_nullable
as String?,compensationReasonLabel: freezed == compensationReasonLabel ? _self.compensationReasonLabel : compensationReasonLabel // ignore: cast_nullable_to_non_nullable
as String?,compensationNote: freezed == compensationNote ? _self.compensationNote : compensationNote // ignore: cast_nullable_to_non_nullable
as String?,compensatesOrderId: freezed == compensatesOrderId ? _self.compensatesOrderId : compensatesOrderId // ignore: cast_nullable_to_non_nullable
as int?,compensatesOrderCode: freezed == compensatesOrderCode ? _self.compensatesOrderCode : compensatesOrderCode // ignore: cast_nullable_to_non_nullable
as String?,compensatedBy: null == compensatedBy ? _self._compensatedBy : compensatedBy // ignore: cast_nullable_to_non_nullable
as List<SharedParcelOrder>,grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as String,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as String,writtenOffAmount: null == writtenOffAmount ? _self.writtenOffAmount : writtenOffAmount // ignore: cast_nullable_to_non_nullable
as String,carrierSettledAmount: null == carrierSettledAmount ? _self.carrierSettledAmount : carrierSettledAmount // ignore: cast_nullable_to_non_nullable
as String,excessAmount: null == excessAmount ? _self.excessAmount : excessAmount // ignore: cast_nullable_to_non_nullable
as String,excessRevenueAmount: null == excessRevenueAmount ? _self.excessRevenueAmount : excessRevenueAmount // ignore: cast_nullable_to_non_nullable
as String,remainingAmount: null == remainingAmount ? _self.remainingAmount : remainingAmount // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus,paymentStatusLabel: null == paymentStatusLabel ? _self.paymentStatusLabel : paymentStatusLabel // ignore: cast_nullable_to_non_nullable
as String,hasUnrecordedMoney: null == hasUnrecordedMoney ? _self.hasUnrecordedMoney : hasUnrecordedMoney // ignore: cast_nullable_to_non_nullable
as bool,collectedAmount: freezed == collectedAmount ? _self.collectedAmount : collectedAmount // ignore: cast_nullable_to_non_nullable
as String?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Customer?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as int?,customerShopId: freezed == customerShopId ? _self.customerShopId : customerShopId // ignore: cast_nullable_to_non_nullable
as int?,regionName: freezed == regionName ? _self.regionName : regionName // ignore: cast_nullable_to_non_nullable
as String?,customerShopName: freezed == customerShopName ? _self.customerShopName : customerShopName // ignore: cast_nullable_to_non_nullable
as String?,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,recipientPhone: freezed == recipientPhone ? _self.recipientPhone : recipientPhone // ignore: cast_nullable_to_non_nullable
as String?,addressDetails: freezed == addressDetails ? _self.addressDetails : addressDetails // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,shippingCompany: freezed == shippingCompany ? _self.shippingCompany : shippingCompany // ignore: cast_nullable_to_non_nullable
as String?,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,nawrisParcel: freezed == nawrisParcel ? _self.nawrisParcel : nawrisParcel // ignore: cast_nullable_to_non_nullable
as NawrisParcelRef?,courierPhone: freezed == courierPhone ? _self.courierPhone : courierPhone // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,undoStatusTo: freezed == undoStatusTo ? _self.undoStatusTo : undoStatusTo // ignore: cast_nullable_to_non_nullable
as OrderStatus?,undoStatusToLabel: freezed == undoStatusToLabel ? _self.undoStatusToLabel : undoStatusToLabel // ignore: cast_nullable_to_non_nullable
as String?,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as OrderProgress,itemsAreEditable: null == itemsAreEditable ? _self.itemsAreEditable : itemsAreEditable // ignore: cast_nullable_to_non_nullable
as bool,manageLines: freezed == manageLines ? _self.manageLines : manageLines // ignore: cast_nullable_to_non_nullable
as LineManagement?,lineEdits: freezed == lineEdits ? _self._lineEdits : lineEdits // ignore: cast_nullable_to_non_nullable
as List<OrderLineEdit>?,itemEditsMoveStock: null == itemEditsMoveStock ? _self.itemEditsMoveStock : itemEditsMoveStock // ignore: cast_nullable_to_non_nullable
as bool,benchIsFixed: null == benchIsFixed ? _self.benchIsFixed : benchIsFixed // ignore: cast_nullable_to_non_nullable
as bool,designsAreEditable: null == designsAreEditable ? _self.designsAreEditable : designsAreEditable // ignore: cast_nullable_to_non_nullable
as bool,destinationIsEditable: null == destinationIsEditable ? _self.destinationIsEditable : destinationIsEditable // ignore: cast_nullable_to_non_nullable
as bool,discountIsEditable: null == discountIsEditable ? _self.discountIsEditable : discountIsEditable // ignore: cast_nullable_to_non_nullable
as bool,canChangeDeliveryPayer: null == canChangeDeliveryPayer ? _self.canChangeDeliveryPayer : canChangeDeliveryPayer // ignore: cast_nullable_to_non_nullable
as bool,deliveryPayerWarnings: null == deliveryPayerWarnings ? _self._deliveryPayerWarnings : deliveryPayerWarnings // ignore: cast_nullable_to_non_nullable
as List<String>,canChangeCompensation: null == canChangeCompensation ? _self.canChangeCompensation : canChangeCompensation // ignore: cast_nullable_to_non_nullable
as bool,canSetDesignFee: null == canSetDesignFee ? _self.canSetDesignFee : canSetDesignFee // ignore: cast_nullable_to_non_nullable
as bool,itemsCount: freezed == itemsCount ? _self.itemsCount : itemsCount // ignore: cast_nullable_to_non_nullable
as int?,items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItem>?,designs: freezed == designs ? _self._designs : designs // ignore: cast_nullable_to_non_nullable
as List<OrderDesign>?,transitions: freezed == transitions ? _self._transitions : transitions // ignore: cast_nullable_to_non_nullable
as List<OrderTransitionRecord>?,totalCogs: freezed == totalCogs ? _self.totalCogs : totalCogs // ignore: cast_nullable_to_non_nullable
as String?,grossProfit: freezed == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String?,linesAwaitingVendorCost: null == linesAwaitingVendorCost ? _self._linesAwaitingVendorCost : linesAwaitingVendorCost // ignore: cast_nullable_to_non_nullable
as List<int>,fulfillmentWarehouseId: freezed == fulfillmentWarehouseId ? _self.fulfillmentWarehouseId : fulfillmentWarehouseId // ignore: cast_nullable_to_non_nullable
as int?,stockDeductedAt: freezed == stockDeductedAt ? _self.stockDeductedAt : stockDeductedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vendorId: freezed == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as int?,vendorName: freezed == vendorName ? _self.vendorName : vendorName // ignore: cast_nullable_to_non_nullable
as String?,manufacturingStartedAt: freezed == manufacturingStartedAt ? _self.manufacturingStartedAt : manufacturingStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,totalWeight: freezed == totalWeight ? _self.totalWeight : totalWeight // ignore: cast_nullable_to_non_nullable
as String?,placedAt: freezed == placedAt ? _self.placedAt : placedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,settledAt: freezed == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,stockEffect: freezed == stockEffect ? _self.stockEffect : stockEffect // ignore: cast_nullable_to_non_nullable
as StockEffect?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,bundle: freezed == bundle ? _self.bundle : bundle // ignore: cast_nullable_to_non_nullable
as OrderBundleRef?,printSchedule: freezed == printSchedule ? _self.printSchedule : printSchedule // ignore: cast_nullable_to_non_nullable
as PrintScheduleTag?,printBags: freezed == printBags ? _self.printBags : printBags // ignore: cast_nullable_to_non_nullable
as String?,printKilos: freezed == printKilos ? _self.printKilos : printKilos // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get readyMessageSentBy {
    if (_self.readyMessageSentBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.readyMessageSentBy!, (value) {
    return _then(_self.copyWith(readyMessageSentBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get returnMessageSentBy {
    if (_self.returnMessageSentBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.returnMessageSentBy!, (value) {
    return _then(_self.copyWith(returnMessageSentBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get vendorMessageSentBy {
    if (_self.vendorMessageSentBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.vendorMessageSentBy!, (value) {
    return _then(_self.copyWith(vendorMessageSentBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get depositClaimedBy {
    if (_self.depositClaimedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.depositClaimedBy!, (value) {
    return _then(_self.copyWith(depositClaimedBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get depositConfirmedBy {
    if (_self.depositConfirmedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.depositConfirmedBy!, (value) {
    return _then(_self.copyWith(depositConfirmedBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $CustomerCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisParcelRefCopyWith<$Res>? get nawrisParcel {
    if (_self.nawrisParcel == null) {
    return null;
  }

  return $NawrisParcelRefCopyWith<$Res>(_self.nawrisParcel!, (value) {
    return _then(_self.copyWith(nawrisParcel: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderProgressCopyWith<$Res> get progress {
  
  return $OrderProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LineManagementCopyWith<$Res>? get manageLines {
    if (_self.manageLines == null) {
    return null;
  }

  return $LineManagementCopyWith<$Res>(_self.manageLines!, (value) {
    return _then(_self.copyWith(manageLines: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StockEffectCopyWith<$Res>? get stockEffect {
    if (_self.stockEffect == null) {
    return null;
  }

  return $StockEffectCopyWith<$Res>(_self.stockEffect!, (value) {
    return _then(_self.copyWith(stockEffect: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get createdBy {
    if (_self.createdBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.createdBy!, (value) {
    return _then(_self.copyWith(createdBy: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderBundleRefCopyWith<$Res>? get bundle {
    if (_self.bundle == null) {
    return null;
  }

  return $OrderBundleRefCopyWith<$Res>(_self.bundle!, (value) {
    return _then(_self.copyWith(bundle: value));
  });
}/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrintScheduleTagCopyWith<$Res>? get printSchedule {
    if (_self.printSchedule == null) {
    return null;
  }

  return $PrintScheduleTagCopyWith<$Res>(_self.printSchedule!, (value) {
    return _then(_self.copyWith(printSchedule: value));
  });
}
}


/// @nodoc
mixin _$NawrisParcelRef {

/// Their handle on the parcel, and what a customer is read over the phone.
 String get code;/// What is physically scanned at handover. Rarely shown; kept because it is the one
/// identifier that survives a resend announced under a code nobody has seen.
@JsonKey(name: 'bar_code') String? get barCode;/// Whether it is still out there — read off `closed_at`, not off a status list.
@JsonKey(name: 'is_open') bool get isOpen;/// **The other orders in the same parcel** — empty for a parcel of one.
///
/// What the screen reads to say «طرد مشترك مع …», and to warn that deleting, unlinking or
/// re-sending the parcel from this order takes those with it: Nawris delivers or returns a
/// parcel as a whole, so every carrier action on it is an action on all of them.
@JsonKey(name: 'shared_with') List<SharedParcelOrder> get sharedWith;/// **The last change to the order's money never reached Nawris** — the courier is still
/// collecting [nawrisAsks] (ours, without their fee). The red line on the order, until a
/// retry they accept or a correction at their end puts it right.
@JsonKey(name: 'money_out_of_sync') bool get moneyOutOfSync;@JsonKey(name: 'nawris_asks') String? get nawrisAsks;/// Their refusal, in their words.
@JsonKey(name: 'sync_error') String? get syncError;/// Who Nawris has paying their fee, as far as we know — `recipient`, `us`, or null. When it
/// differs from the order's own answer, our change did not reach them and the courier will
/// charge as Nawris says.
@JsonKey(name: 'nawris_payer') String? get nawrisPayer;
/// Create a copy of NawrisParcelRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NawrisParcelRefCopyWith<NawrisParcelRef> get copyWith => _$NawrisParcelRefCopyWithImpl<NawrisParcelRef>(this as NawrisParcelRef, _$identity);

  /// Serializes this NawrisParcelRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NawrisParcelRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NawrisParcelRef&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.barCode, _this.barCode) || other.barCode == _this.barCode)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&const DeepCollectionEquality().equals(other.sharedWith, _this.sharedWith)&&(identical(other.moneyOutOfSync, _this.moneyOutOfSync) || other.moneyOutOfSync == _this.moneyOutOfSync)&&(identical(other.nawrisAsks, _this.nawrisAsks) || other.nawrisAsks == _this.nawrisAsks)&&(identical(other.syncError, _this.syncError) || other.syncError == _this.syncError)&&(identical(other.nawrisPayer, _this.nawrisPayer) || other.nawrisPayer == _this.nawrisPayer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NawrisParcelRef;
  return Object.hash(runtimeType,_this.code,_this.barCode,_this.isOpen,const DeepCollectionEquality().hash(_this.sharedWith),_this.moneyOutOfSync,_this.nawrisAsks,_this.syncError,_this.nawrisPayer);
}

@override
String toString() {
  final _this = this as NawrisParcelRef;
  return 'NawrisParcelRef(code: ${_this.code}, barCode: ${_this.barCode}, isOpen: ${_this.isOpen}, sharedWith: ${_this.sharedWith}, moneyOutOfSync: ${_this.moneyOutOfSync}, nawrisAsks: ${_this.nawrisAsks}, syncError: ${_this.syncError}, nawrisPayer: ${_this.nawrisPayer})';
}


}

/// @nodoc
abstract mixin class $NawrisParcelRefCopyWith<$Res>  {
  factory $NawrisParcelRefCopyWith(NawrisParcelRef value, $Res Function(NawrisParcelRef) _then) = _$NawrisParcelRefCopyWithImpl;
@useResult
$Res call({
 String code,@JsonKey(name: 'bar_code') String? barCode,@JsonKey(name: 'is_open') bool isOpen,@JsonKey(name: 'shared_with') List<SharedParcelOrder> sharedWith,@JsonKey(name: 'money_out_of_sync') bool moneyOutOfSync,@JsonKey(name: 'nawris_asks') String? nawrisAsks,@JsonKey(name: 'sync_error') String? syncError,@JsonKey(name: 'nawris_payer') String? nawrisPayer
});




}
/// @nodoc
class _$NawrisParcelRefCopyWithImpl<$Res>
    implements $NawrisParcelRefCopyWith<$Res> {
  _$NawrisParcelRefCopyWithImpl(this._self, this._then);

  final NawrisParcelRef _self;
  final $Res Function(NawrisParcelRef) _then;

/// Create a copy of NawrisParcelRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? barCode = freezed,Object? isOpen = null,Object? sharedWith = null,Object? moneyOutOfSync = null,Object? nawrisAsks = freezed,Object? syncError = freezed,Object? nawrisPayer = freezed,}) {
  return _then(NawrisParcelRef(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,barCode: freezed == barCode ? _self.barCode : barCode // ignore: cast_nullable_to_non_nullable
as String?,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,sharedWith: null == sharedWith ? _self.sharedWith : sharedWith // ignore: cast_nullable_to_non_nullable
as List<SharedParcelOrder>,moneyOutOfSync: null == moneyOutOfSync ? _self.moneyOutOfSync : moneyOutOfSync // ignore: cast_nullable_to_non_nullable
as bool,nawrisAsks: freezed == nawrisAsks ? _self.nawrisAsks : nawrisAsks // ignore: cast_nullable_to_non_nullable
as String?,syncError: freezed == syncError ? _self.syncError : syncError // ignore: cast_nullable_to_non_nullable
as String?,nawrisPayer: freezed == nawrisPayer ? _self.nawrisPayer : nawrisPayer // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NawrisParcelRef].
extension NawrisParcelRefPatterns on NawrisParcelRef {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NawrisParcelRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NawrisParcelRef() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NawrisParcelRef value)  $default,){
final _that = this;
switch (_that) {
case _NawrisParcelRef():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NawrisParcelRef value)?  $default,){
final _that = this;
switch (_that) {
case _NawrisParcelRef() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'bar_code')  String? barCode, @JsonKey(name: 'is_open')  bool isOpen, @JsonKey(name: 'shared_with')  List<SharedParcelOrder> sharedWith, @JsonKey(name: 'money_out_of_sync')  bool moneyOutOfSync, @JsonKey(name: 'nawris_asks')  String? nawrisAsks, @JsonKey(name: 'sync_error')  String? syncError, @JsonKey(name: 'nawris_payer')  String? nawrisPayer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NawrisParcelRef() when $default != null:
return $default(_that.code,_that.barCode,_that.isOpen,_that.sharedWith,_that.moneyOutOfSync,_that.nawrisAsks,_that.syncError,_that.nawrisPayer);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'bar_code')  String? barCode, @JsonKey(name: 'is_open')  bool isOpen, @JsonKey(name: 'shared_with')  List<SharedParcelOrder> sharedWith, @JsonKey(name: 'money_out_of_sync')  bool moneyOutOfSync, @JsonKey(name: 'nawris_asks')  String? nawrisAsks, @JsonKey(name: 'sync_error')  String? syncError, @JsonKey(name: 'nawris_payer')  String? nawrisPayer)  $default,) {final _that = this;
switch (_that) {
case _NawrisParcelRef():
return $default(_that.code,_that.barCode,_that.isOpen,_that.sharedWith,_that.moneyOutOfSync,_that.nawrisAsks,_that.syncError,_that.nawrisPayer);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code, @JsonKey(name: 'bar_code')  String? barCode, @JsonKey(name: 'is_open')  bool isOpen, @JsonKey(name: 'shared_with')  List<SharedParcelOrder> sharedWith, @JsonKey(name: 'money_out_of_sync')  bool moneyOutOfSync, @JsonKey(name: 'nawris_asks')  String? nawrisAsks, @JsonKey(name: 'sync_error')  String? syncError, @JsonKey(name: 'nawris_payer')  String? nawrisPayer)?  $default,) {final _that = this;
switch (_that) {
case _NawrisParcelRef() when $default != null:
return $default(_that.code,_that.barCode,_that.isOpen,_that.sharedWith,_that.moneyOutOfSync,_that.nawrisAsks,_that.syncError,_that.nawrisPayer);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NawrisParcelRef implements NawrisParcelRef {
  const _NawrisParcelRef({required this.code, @JsonKey(name: 'bar_code') this.barCode, @JsonKey(name: 'is_open') this.isOpen = false, @JsonKey(name: 'shared_with')  List<SharedParcelOrder> sharedWith = const <SharedParcelOrder>[], @JsonKey(name: 'money_out_of_sync') this.moneyOutOfSync = false, @JsonKey(name: 'nawris_asks') this.nawrisAsks, @JsonKey(name: 'sync_error') this.syncError, @JsonKey(name: 'nawris_payer') this.nawrisPayer}): _sharedWith = sharedWith;
  factory _NawrisParcelRef.fromJson(Map<String, dynamic> json) => _$NawrisParcelRefFromJson(json);

/// Their handle on the parcel, and what a customer is read over the phone.
@override final  String code;
/// What is physically scanned at handover. Rarely shown; kept because it is the one
/// identifier that survives a resend announced under a code nobody has seen.
@override@JsonKey(name: 'bar_code') final  String? barCode;
/// Whether it is still out there — read off `closed_at`, not off a status list.
@override@JsonKey(name: 'is_open') final  bool isOpen;
/// **The other orders in the same parcel** — empty for a parcel of one.
///
/// What the screen reads to say «طرد مشترك مع …», and to warn that deleting, unlinking or
/// re-sending the parcel from this order takes those with it: Nawris delivers or returns a
/// parcel as a whole, so every carrier action on it is an action on all of them.
 final  List<SharedParcelOrder> _sharedWith;
/// **The other orders in the same parcel** — empty for a parcel of one.
///
/// What the screen reads to say «طرد مشترك مع …», and to warn that deleting, unlinking or
/// re-sending the parcel from this order takes those with it: Nawris delivers or returns a
/// parcel as a whole, so every carrier action on it is an action on all of them.
@override@JsonKey(name: 'shared_with') List<SharedParcelOrder> get sharedWith {
  if (_sharedWith is EqualUnmodifiableListView) return _sharedWith;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sharedWith);
}

/// **The last change to the order's money never reached Nawris** — the courier is still
/// collecting [nawrisAsks] (ours, without their fee). The red line on the order, until a
/// retry they accept or a correction at their end puts it right.
@override@JsonKey(name: 'money_out_of_sync') final  bool moneyOutOfSync;
@override@JsonKey(name: 'nawris_asks') final  String? nawrisAsks;
/// Their refusal, in their words.
@override@JsonKey(name: 'sync_error') final  String? syncError;
/// Who Nawris has paying their fee, as far as we know — `recipient`, `us`, or null. When it
/// differs from the order's own answer, our change did not reach them and the courier will
/// charge as Nawris says.
@override@JsonKey(name: 'nawris_payer') final  String? nawrisPayer;

/// Create a copy of NawrisParcelRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NawrisParcelRefCopyWith<_NawrisParcelRef> get copyWith => __$NawrisParcelRefCopyWithImpl<_NawrisParcelRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NawrisParcelRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NawrisParcelRef&&(identical(other.code, code) || other.code == code)&&(identical(other.barCode, barCode) || other.barCode == barCode)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&const DeepCollectionEquality().equals(other.sharedWith, _sharedWith)&&(identical(other.moneyOutOfSync, moneyOutOfSync) || other.moneyOutOfSync == moneyOutOfSync)&&(identical(other.nawrisAsks, nawrisAsks) || other.nawrisAsks == nawrisAsks)&&(identical(other.syncError, syncError) || other.syncError == syncError)&&(identical(other.nawrisPayer, nawrisPayer) || other.nawrisPayer == nawrisPayer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,barCode,isOpen,const DeepCollectionEquality().hash(_sharedWith),moneyOutOfSync,nawrisAsks,syncError,nawrisPayer);
}

@override
String toString() {
    return 'NawrisParcelRef(code: $code, barCode: $barCode, isOpen: $isOpen, sharedWith: $sharedWith, moneyOutOfSync: $moneyOutOfSync, nawrisAsks: $nawrisAsks, syncError: $syncError, nawrisPayer: $nawrisPayer)';
}


}

/// @nodoc
abstract mixin class _$NawrisParcelRefCopyWith<$Res> implements $NawrisParcelRefCopyWith<$Res> {
  factory _$NawrisParcelRefCopyWith(_NawrisParcelRef value, $Res Function(_NawrisParcelRef) _then) = __$NawrisParcelRefCopyWithImpl;
@override @useResult
$Res call({
 String code,@JsonKey(name: 'bar_code') String? barCode,@JsonKey(name: 'is_open') bool isOpen,@JsonKey(name: 'shared_with') List<SharedParcelOrder> sharedWith,@JsonKey(name: 'money_out_of_sync') bool moneyOutOfSync,@JsonKey(name: 'nawris_asks') String? nawrisAsks,@JsonKey(name: 'sync_error') String? syncError,@JsonKey(name: 'nawris_payer') String? nawrisPayer
});




}
/// @nodoc
class __$NawrisParcelRefCopyWithImpl<$Res>
    implements _$NawrisParcelRefCopyWith<$Res> {
  __$NawrisParcelRefCopyWithImpl(this._self, this._then);

  final _NawrisParcelRef _self;
  final $Res Function(_NawrisParcelRef) _then;

/// Create a copy of NawrisParcelRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? barCode = freezed,Object? isOpen = null,Object? sharedWith = null,Object? moneyOutOfSync = null,Object? nawrisAsks = freezed,Object? syncError = freezed,Object? nawrisPayer = freezed,}) {
  return _then(_NawrisParcelRef(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,barCode: freezed == barCode ? _self.barCode : barCode // ignore: cast_nullable_to_non_nullable
as String?,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,sharedWith: null == sharedWith ? _self._sharedWith : sharedWith // ignore: cast_nullable_to_non_nullable
as List<SharedParcelOrder>,moneyOutOfSync: null == moneyOutOfSync ? _self.moneyOutOfSync : moneyOutOfSync // ignore: cast_nullable_to_non_nullable
as bool,nawrisAsks: freezed == nawrisAsks ? _self.nawrisAsks : nawrisAsks // ignore: cast_nullable_to_non_nullable
as String?,syncError: freezed == syncError ? _self.syncError : syncError // ignore: cast_nullable_to_non_nullable
as String?,nawrisPayer: freezed == nawrisPayer ? _self.nawrisPayer : nawrisPayer // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SharedParcelOrder {

 int get id; String get code;
/// Create a copy of SharedParcelOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedParcelOrderCopyWith<SharedParcelOrder> get copyWith => _$SharedParcelOrderCopyWithImpl<SharedParcelOrder>(this as SharedParcelOrder, _$identity);

  /// Serializes this SharedParcelOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedParcelOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedParcelOrder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedParcelOrder;
  return Object.hash(runtimeType,_this.id,_this.code);
}

@override
String toString() {
  final _this = this as SharedParcelOrder;
  return 'SharedParcelOrder(id: ${_this.id}, code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $SharedParcelOrderCopyWith<$Res>  {
  factory $SharedParcelOrderCopyWith(SharedParcelOrder value, $Res Function(SharedParcelOrder) _then) = _$SharedParcelOrderCopyWithImpl;
@useResult
$Res call({
 int id, String code
});




}
/// @nodoc
class _$SharedParcelOrderCopyWithImpl<$Res>
    implements $SharedParcelOrderCopyWith<$Res> {
  _$SharedParcelOrderCopyWithImpl(this._self, this._then);

  final SharedParcelOrder _self;
  final $Res Function(SharedParcelOrder) _then;

/// Create a copy of SharedParcelOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,}) {
  return _then(SharedParcelOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SharedParcelOrder].
extension SharedParcelOrderPatterns on SharedParcelOrder {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedParcelOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedParcelOrder() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedParcelOrder value)  $default,){
final _that = this;
switch (_that) {
case _SharedParcelOrder():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedParcelOrder value)?  $default,){
final _that = this;
switch (_that) {
case _SharedParcelOrder() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedParcelOrder() when $default != null:
return $default(_that.id,_that.code);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code)  $default,) {final _that = this;
switch (_that) {
case _SharedParcelOrder():
return $default(_that.id,_that.code);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code)?  $default,) {final _that = this;
switch (_that) {
case _SharedParcelOrder() when $default != null:
return $default(_that.id,_that.code);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedParcelOrder implements SharedParcelOrder {
  const _SharedParcelOrder({required this.id, required this.code});
  factory _SharedParcelOrder.fromJson(Map<String, dynamic> json) => _$SharedParcelOrderFromJson(json);

@override final  int id;
@override final  String code;

/// Create a copy of SharedParcelOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedParcelOrderCopyWith<_SharedParcelOrder> get copyWith => __$SharedParcelOrderCopyWithImpl<_SharedParcelOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedParcelOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedParcelOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code);
}

@override
String toString() {
    return 'SharedParcelOrder(id: $id, code: $code)';
}


}

/// @nodoc
abstract mixin class _$SharedParcelOrderCopyWith<$Res> implements $SharedParcelOrderCopyWith<$Res> {
  factory _$SharedParcelOrderCopyWith(_SharedParcelOrder value, $Res Function(_SharedParcelOrder) _then) = __$SharedParcelOrderCopyWithImpl;
@override @useResult
$Res call({
 int id, String code
});




}
/// @nodoc
class __$SharedParcelOrderCopyWithImpl<$Res>
    implements _$SharedParcelOrderCopyWith<$Res> {
  __$SharedParcelOrderCopyWithImpl(this._self, this._then);

  final _SharedParcelOrder _self;
  final $Res Function(_SharedParcelOrder) _then;

/// Create a copy of SharedParcelOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,}) {
  return _then(_SharedParcelOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrderProgress {

 List<OrderStep> get steps;/// The order is somewhere real that is not on the route — a shortage, a return, a
/// cancellation. The bar shows how far it got and stops claiming it is *on* the line.
@JsonKey(name: 'is_detour') bool get isDetour;
/// Create a copy of OrderProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderProgressCopyWith<OrderProgress> get copyWith => _$OrderProgressCopyWithImpl<OrderProgress>(this as OrderProgress, _$identity);

  /// Serializes this OrderProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderProgress&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&(identical(other.isDetour, _this.isDetour) || other.isDetour == _this.isDetour));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderProgress;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.steps),_this.isDetour);
}

@override
String toString() {
  final _this = this as OrderProgress;
  return 'OrderProgress(steps: ${_this.steps}, isDetour: ${_this.isDetour})';
}


}

/// @nodoc
abstract mixin class $OrderProgressCopyWith<$Res>  {
  factory $OrderProgressCopyWith(OrderProgress value, $Res Function(OrderProgress) _then) = _$OrderProgressCopyWithImpl;
@useResult
$Res call({
 List<OrderStep> steps,@JsonKey(name: 'is_detour') bool isDetour
});




}
/// @nodoc
class _$OrderProgressCopyWithImpl<$Res>
    implements $OrderProgressCopyWith<$Res> {
  _$OrderProgressCopyWithImpl(this._self, this._then);

  final OrderProgress _self;
  final $Res Function(OrderProgress) _then;

/// Create a copy of OrderProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? steps = null,Object? isDetour = null,}) {
  return _then(OrderProgress(
steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<OrderStep>,isDetour: null == isDetour ? _self.isDetour : isDetour // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderProgress].
extension OrderProgressPatterns on OrderProgress {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderProgress() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderProgress value)  $default,){
final _that = this;
switch (_that) {
case _OrderProgress():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderProgress value)?  $default,){
final _that = this;
switch (_that) {
case _OrderProgress() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrderStep> steps, @JsonKey(name: 'is_detour')  bool isDetour)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderProgress() when $default != null:
return $default(_that.steps,_that.isDetour);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrderStep> steps, @JsonKey(name: 'is_detour')  bool isDetour)  $default,) {final _that = this;
switch (_that) {
case _OrderProgress():
return $default(_that.steps,_that.isDetour);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrderStep> steps, @JsonKey(name: 'is_detour')  bool isDetour)?  $default,) {final _that = this;
switch (_that) {
case _OrderProgress() when $default != null:
return $default(_that.steps,_that.isDetour);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderProgress extends OrderProgress {
  const _OrderProgress({ List<OrderStep> steps = const <OrderStep>[], @JsonKey(name: 'is_detour') this.isDetour = false}): _steps = steps,super._();
  factory _OrderProgress.fromJson(Map<String, dynamic> json) => _$OrderProgressFromJson(json);

 final  List<OrderStep> _steps;
@override@JsonKey() List<OrderStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

/// The order is somewhere real that is not on the route — a shortage, a return, a
/// cancellation. The bar shows how far it got and stops claiming it is *on* the line.
@override@JsonKey(name: 'is_detour') final  bool isDetour;

/// Create a copy of OrderProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderProgressCopyWith<_OrderProgress> get copyWith => __$OrderProgressCopyWithImpl<_OrderProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderProgress&&const DeepCollectionEquality().equals(other.steps, _steps)&&(identical(other.isDetour, isDetour) || other.isDetour == isDetour));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_steps),isDetour);
}

@override
String toString() {
    return 'OrderProgress(steps: $steps, isDetour: $isDetour)';
}


}

/// @nodoc
abstract mixin class _$OrderProgressCopyWith<$Res> implements $OrderProgressCopyWith<$Res> {
  factory _$OrderProgressCopyWith(_OrderProgress value, $Res Function(_OrderProgress) _then) = __$OrderProgressCopyWithImpl;
@override @useResult
$Res call({
 List<OrderStep> steps,@JsonKey(name: 'is_detour') bool isDetour
});




}
/// @nodoc
class __$OrderProgressCopyWithImpl<$Res>
    implements _$OrderProgressCopyWith<$Res> {
  __$OrderProgressCopyWithImpl(this._self, this._then);

  final _OrderProgress _self;
  final $Res Function(_OrderProgress) _then;

/// Create a copy of OrderProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? steps = null,Object? isDetour = null,}) {
  return _then(_OrderProgress(
steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<OrderStep>,isDetour: null == isDetour ? _self.isDetour : isDetour // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$OrderStep {

 String get status; String get label;/// `done`, `current` or `upcoming`. A string rather than an enum: it is drawn, never
/// branched on for business meaning, and a fourth state added on the server should render
/// as neutral rather than fail to parse the order.
 String get state;
/// Create a copy of OrderStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderStepCopyWith<OrderStep> get copyWith => _$OrderStepCopyWithImpl<OrderStep>(this as OrderStep, _$identity);

  /// Serializes this OrderStep to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderStep&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderStep;
  return Object.hash(runtimeType,_this.status,_this.label,_this.state);
}

@override
String toString() {
  final _this = this as OrderStep;
  return 'OrderStep(status: ${_this.status}, label: ${_this.label}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $OrderStepCopyWith<$Res>  {
  factory $OrderStepCopyWith(OrderStep value, $Res Function(OrderStep) _then) = _$OrderStepCopyWithImpl;
@useResult
$Res call({
 String status, String label, String state
});




}
/// @nodoc
class _$OrderStepCopyWithImpl<$Res>
    implements $OrderStepCopyWith<$Res> {
  _$OrderStepCopyWithImpl(this._self, this._then);

  final OrderStep _self;
  final $Res Function(OrderStep) _then;

/// Create a copy of OrderStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? label = null,Object? state = null,}) {
  return _then(OrderStep(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderStep].
extension OrderStepPatterns on OrderStep {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderStep() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderStep value)  $default,){
final _that = this;
switch (_that) {
case _OrderStep():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderStep value)?  $default,){
final _that = this;
switch (_that) {
case _OrderStep() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String label,  String state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderStep() when $default != null:
return $default(_that.status,_that.label,_that.state);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String label,  String state)  $default,) {final _that = this;
switch (_that) {
case _OrderStep():
return $default(_that.status,_that.label,_that.state);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String label,  String state)?  $default,) {final _that = this;
switch (_that) {
case _OrderStep() when $default != null:
return $default(_that.status,_that.label,_that.state);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderStep extends OrderStep {
  const _OrderStep({required this.status, required this.label, required this.state}): super._();
  factory _OrderStep.fromJson(Map<String, dynamic> json) => _$OrderStepFromJson(json);

@override final  String status;
@override final  String label;
/// `done`, `current` or `upcoming`. A string rather than an enum: it is drawn, never
/// branched on for business meaning, and a fourth state added on the server should render
/// as neutral rather than fail to parse the order.
@override final  String state;

/// Create a copy of OrderStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderStepCopyWith<_OrderStep> get copyWith => __$OrderStepCopyWithImpl<_OrderStep>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderStepToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderStep&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,label,state);
}

@override
String toString() {
    return 'OrderStep(status: $status, label: $label, state: $state)';
}


}

/// @nodoc
abstract mixin class _$OrderStepCopyWith<$Res> implements $OrderStepCopyWith<$Res> {
  factory _$OrderStepCopyWith(_OrderStep value, $Res Function(_OrderStep) _then) = __$OrderStepCopyWithImpl;
@override @useResult
$Res call({
 String status, String label, String state
});




}
/// @nodoc
class __$OrderStepCopyWithImpl<$Res>
    implements _$OrderStepCopyWith<$Res> {
  __$OrderStepCopyWithImpl(this._self, this._then);

  final _OrderStep _self;
  final $Res Function(_OrderStep) _then;

/// Create a copy of OrderStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? label = null,Object? state = null,}) {
  return _then(_OrderStep(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrderTransition {

@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus get status; String get label;/// Cancelling is the only one today. Kept beside [fields], which now carries the reason as
/// a field of its own — this stays for the clients written before that existed.
@JsonKey(name: 'requires_reason') bool get requiresReason;/// What this move asks for, written by the server for *this* order.
///
/// An order with no design step is asked for no artwork; one that already carries a version
/// is offered another rather than made to supply one. The screen renders these and keeps no
/// list of its own — see [TransitionField].
 List<TransitionField> get fields;
/// Create a copy of OrderTransition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderTransitionCopyWith<OrderTransition> get copyWith => _$OrderTransitionCopyWithImpl<OrderTransition>(this as OrderTransition, _$identity);

  /// Serializes this OrderTransition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderTransition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderTransition&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.requiresReason, _this.requiresReason) || other.requiresReason == _this.requiresReason)&&const DeepCollectionEquality().equals(other.fields, _this.fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderTransition;
  return Object.hash(runtimeType,_this.status,_this.label,_this.requiresReason,const DeepCollectionEquality().hash(_this.fields));
}

@override
String toString() {
  final _this = this as OrderTransition;
  return 'OrderTransition(status: ${_this.status}, label: ${_this.label}, requiresReason: ${_this.requiresReason}, fields: ${_this.fields})';
}


}

/// @nodoc
abstract mixin class $OrderTransitionCopyWith<$Res>  {
  factory $OrderTransitionCopyWith(OrderTransition value, $Res Function(OrderTransition) _then) = _$OrderTransitionCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus status, String label,@JsonKey(name: 'requires_reason') bool requiresReason, List<TransitionField> fields
});




}
/// @nodoc
class _$OrderTransitionCopyWithImpl<$Res>
    implements $OrderTransitionCopyWith<$Res> {
  _$OrderTransitionCopyWithImpl(this._self, this._then);

  final OrderTransition _self;
  final $Res Function(OrderTransition) _then;

/// Create a copy of OrderTransition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? label = null,Object? requiresReason = null,Object? fields = null,}) {
  return _then(OrderTransition(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,requiresReason: null == requiresReason ? _self.requiresReason : requiresReason // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<TransitionField>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderTransition].
extension OrderTransitionPatterns on OrderTransition {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderTransition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderTransition() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderTransition value)  $default,){
final _that = this;
switch (_that) {
case _OrderTransition():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderTransition value)?  $default,){
final _that = this;
switch (_that) {
case _OrderTransition() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status,  String label, @JsonKey(name: 'requires_reason')  bool requiresReason,  List<TransitionField> fields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderTransition() when $default != null:
return $default(_that.status,_that.label,_that.requiresReason,_that.fields);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status,  String label, @JsonKey(name: 'requires_reason')  bool requiresReason,  List<TransitionField> fields)  $default,) {final _that = this;
switch (_that) {
case _OrderTransition():
return $default(_that.status,_that.label,_that.requiresReason,_that.fields);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status,  String label, @JsonKey(name: 'requires_reason')  bool requiresReason,  List<TransitionField> fields)?  $default,) {final _that = this;
switch (_that) {
case _OrderTransition() when $default != null:
return $default(_that.status,_that.label,_that.requiresReason,_that.fields);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderTransition extends OrderTransition {
  const _OrderTransition({@JsonKey(unknownEnumValue: OrderStatus.unknown) required this.status, required this.label, @JsonKey(name: 'requires_reason') this.requiresReason = false,  List<TransitionField> fields = const <TransitionField>[]}): _fields = fields,super._();
  factory _OrderTransition.fromJson(Map<String, dynamic> json) => _$OrderTransitionFromJson(json);

@override@JsonKey(unknownEnumValue: OrderStatus.unknown) final  OrderStatus status;
@override final  String label;
/// Cancelling is the only one today. Kept beside [fields], which now carries the reason as
/// a field of its own — this stays for the clients written before that existed.
@override@JsonKey(name: 'requires_reason') final  bool requiresReason;
/// What this move asks for, written by the server for *this* order.
///
/// An order with no design step is asked for no artwork; one that already carries a version
/// is offered another rather than made to supply one. The screen renders these and keeps no
/// list of its own — see [TransitionField].
 final  List<TransitionField> _fields;
/// What this move asks for, written by the server for *this* order.
///
/// An order with no design step is asked for no artwork; one that already carries a version
/// is offered another rather than made to supply one. The screen renders these and keeps no
/// list of its own — see [TransitionField].
@override@JsonKey() List<TransitionField> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}


/// Create a copy of OrderTransition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderTransitionCopyWith<_OrderTransition> get copyWith => __$OrderTransitionCopyWithImpl<_OrderTransition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderTransitionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderTransition&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.requiresReason, requiresReason) || other.requiresReason == requiresReason)&&const DeepCollectionEquality().equals(other.fields, _fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,label,requiresReason,const DeepCollectionEquality().hash(_fields));
}

@override
String toString() {
    return 'OrderTransition(status: $status, label: $label, requiresReason: $requiresReason, fields: $fields)';
}


}

/// @nodoc
abstract mixin class _$OrderTransitionCopyWith<$Res> implements $OrderTransitionCopyWith<$Res> {
  factory _$OrderTransitionCopyWith(_OrderTransition value, $Res Function(_OrderTransition) _then) = __$OrderTransitionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus status, String label,@JsonKey(name: 'requires_reason') bool requiresReason, List<TransitionField> fields
});




}
/// @nodoc
class __$OrderTransitionCopyWithImpl<$Res>
    implements _$OrderTransitionCopyWith<$Res> {
  __$OrderTransitionCopyWithImpl(this._self, this._then);

  final _OrderTransition _self;
  final $Res Function(_OrderTransition) _then;

/// Create a copy of OrderTransition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? label = null,Object? requiresReason = null,Object? fields = null,}) {
  return _then(_OrderTransition(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,requiresReason: null == requiresReason ? _self.requiresReason : requiresReason // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<TransitionField>,
  ));
}


}


/// @nodoc
mixin _$OrderItem {

 int get id;@JsonKey(name: 'product_id') int get productId;@JsonKey(name: 'product_variant_id') int get productVariantId;/// The snapshot, not the catalogue. A product renamed since must not rewrite this invoice.
@JsonKey(name: 'product_name') String get productName;@JsonKey(name: 'variant_label') String get variantLabel;/// The live catalogue row behind the line, for the card that opens it.
///
/// **Both null on a list payload**, which carries the lines without their products, and on a
/// server too old to send them — so the card falls back to the snapshot above and stops
/// advertising a picture it does not have. Never mistaken for the snapshot: a product
/// renamed or rephotographed since shows its new face here while the invoice keeps saying
/// what was sold.
@JsonKey(name: 'product_code') String? get productCode;@JsonKey(name: 'product_image') ProductImage? get productImage;@JsonKey(name: 'pricing_unit_label') String get pricingUnitLabel; String get quantity;/// What is missing from this line, in this line's own unit. Null until somebody has counted
/// — which is not the same as nothing being missing.
@JsonKey(name: 'shortage_quantity') String? get shortageQuantity;/// The same gap in the unit the **warehouse** counts — what «النواقص» chases and buys.
///
/// [shortageQuantity] above is the invoice's number: it comes off [billableQuantity] and is
/// priced per [pricingUnitLabel]. This is what will be purchased, what the shelf will
/// receive, and what the cost layer is priced per. Neither can be computed from the other —
/// bags weighed together have no per-bag weight — so on a line where they differ both are
/// stated by whoever declares the shortage.
///
/// Null where the two units agree, which is most lines, and means «the same number».
@JsonKey(name: 'shortage_warehouse_quantity') String? get shortageWarehouseQuantity;/// What the customer left on the counter, in this line's own unit.
///
/// Null on every line of every order delivered whole, which is nearly all of them —
/// «nothing recorded» rather than «nothing left», the distinction [shortageQuantity]
/// above already makes.
@JsonKey(name: 'undelivered_quantity') String? get undeliveredQuantity;/// What became of it: `restocked` or `written_off`. Read off the line rather than worked
/// out from the product's heading — re-filing a product must not rewrite a delivery
/// recorded last March.
@JsonKey(name: 'undelivered_disposition') String? get undeliveredDisposition;/// The same thing in Arabic, ready to print — «أُعيد إلى المخزن» or «خسارة». Sent beside
/// the value for the reason [pricingUnitLabel] is: the app branches on one and shows the
/// other, and never owns the dictionary.
@JsonKey(name: 'undelivered_disposition_label') String? get undeliveredDispositionLabel;/// كم من المتروك وصل الرفّ فعلاً — **بوحدة المخزن**، لا بوحدة البيع التي عُدَّ بها
/// [undeliveredQuantity] فوقه.
///
/// الرقمان مختلفان كلّما اختلفت الوحدتان: «١٠٠ قطعة» تركها الزبون قد تكون «٦٫٨ كجم» على
/// الميزان، ولا سبيل إلى اشتقاق أحدهما من الآخر — لذلك يُسأل عنه أمين المخزن ويُحفظ. اقرأه
/// مع [stockUnitLabel].
///
/// خالٍ حيث لم يرجع شيء، والمطبوع منه: تلك أكياسٌ تحمل تصميم الزبون، وصفرٌ هنا ادّعاءٌ بأن
/// أحداً فتح الرفّ.
@JsonKey(name: 'restocked_quantity') String? get restockedQuantity;/// What the goods left behind cost us — **null unless they were a loss**. Bags back on the
/// shelf cost the shop nothing, so a restocked line has no figure here at all.
@JsonKey(name: 'delivery_loss') String? get deliveryLoss;/// What the line is actually charged for: [quantity] less [shortageQuantity], less
/// [undeliveredQuantity].
///
/// Sent by the server rather than subtracted here, because which quantity an invoice is
/// built on is a rule and rules live in one place — and the rule now has **two**
/// subtrahends where it used to have one, so anything re-deriving it locally is wrong.
/// Null only from a server too old to send it — see [pricedQuantity].
@JsonKey(name: 'billable_quantity') String? get billableQuantity;/// How much of the warehouse's own unit this line takes off the shelf.
///
/// **Null is the ordinary case and means «نفس وحدة البيع»** — the press deducts [quantity]
/// unchanged. A value here is the exception the scale creates: forty bags sold by the piece
/// may weigh ten kilos together, and the shelf is counted in kilos. It is the total for the
/// whole line, read off a scale, not a per-piece factor — a batch is weighed together, not
/// counted.
@JsonKey(name: 'warehouse_quantity') String? get warehouseQuantity;/// **Null on a line nobody has priced yet**, which happens in exactly one place: a request
/// from the app for a product the catalogue prices «حسب الطلب». The customer is never shown
/// a price for such a product and cannot send one, so the line arrives blank and the
/// reviewer names the figure on the move that accepts it — see `TransitionFields`.
///
/// Null rather than `'0.00'` all the way down: a zero here would be a line that reads as
/// free, and the whole point of the column being nullable is that the two are different
/// facts. Every screen below draws [awaitingQuoteLabel] where the number would be.
@JsonKey(name: 'unit_price') String? get unitPrice;@JsonKey(name: 'line_total') String? get lineTotal;/// The accrual side of [lineTotal]: what this line cost to make, split three ways and
/// summed. **All four null until the line has reached «جاهزة»** — a line nobody has
/// finished has no cost, which is not a cost of zero.
@JsonKey(name: 'material_cost') String? get materialCost;/// What that material actually cost the business, when the two are not the same number.
///
/// **They differ on a printed line that bought its plain bags off an investor's shelf** at
/// سعر السادة: [materialCost] is then what the press *paid*, which is the figure this line's
/// own profit has to carry, and this is what the goods cost whoever financed them. Equal on
/// every line that bought nothing, which is most of them.
@JsonKey(name: 'material_cost_actual') String? get materialCostActual;/// When the press bought this line's plain material off the shelf — and null on every line
/// that did not.
///
/// Set, it says the investor behind these goods has already been settled with in full: the
/// delivery will not pay him again, and cancelling this order returns the bags to the
/// company rather than to his deal. «استلم الزبون ما استلمش، المطبعة تتحمّل.»
@JsonKey(name: 'stock_purchased_at') String? get stockPurchasedAt;@JsonKey(name: 'labor_cost') String? get laborCost;@JsonKey(name: 'overhead_cost') String? get overheadCost;/// The three above, added up by the server. Read rather than summed here for the same reason
/// [billableQuantity] is.
 String? get cogs;/// The rate behind [materialCost]: what one unit off the shelf cost us.
///
/// **Divided by the server, not here.** `1234.56 / 3` in Dart is `411.51999999999998`, and
/// every other figure on this screen is a string the server chose the decimals of. Null
/// whenever [materialCost] is.
@JsonKey(name: 'unit_material_cost') String? get unitMaterialCost;/// The unit [unitMaterialCost] is *per* — **the warehouse's, which need not be the one the
/// line was sold in.** 300 bags weighed 12.5 kilos onto the order cost what those kilos
/// cost, and «تكلفة القطعة» printed over a per-kilo rate is a wrong number, not a rounded
/// one. Null on a payload that carries no shelf — a list, or a server too old to send it —
/// in which case there is no per-unit figure to label either.
@JsonKey(name: 'stock_unit_label') String? get stockUnitLabel;/// Whether this line's shortage has to be stated twice — once for the invoice and once for
/// the shelf.
///
/// **Read, never inferred.** It depends on the stock item behind the size, two relations out
/// and invisible to any payload the app holds; comparing [pricingUnitLabel] to
/// [stockUnitLabel] would answer wrongly on a list payload that carries neither. Absent
/// rather than false where the shelf was not loaded, so «the units agree» is never read out
/// of a payload that simply never asked.
@JsonKey(name: 'is_stocked_in_another_unit') bool? get isStockedInAnotherUnit;/// What this line weighs in kilograms, worked out by the server — see [Order.totalWeight],
/// which is the sum of these.
///
/// **Null means there is no weight to state**, never zero: the shelf is counted in pieces,
/// the line has not been weighed yet, or the payload did not carry the shelf at all.
 String? get weight;/// The copy of the size's «سعر التكلفة» taken the day this order was made — what makes a
/// later change to the catalogue leave this order alone. Null on every line we make
/// ourselves, and **absent** for anybody without `products.view_cost`, so the screen gates
/// on the grant rather than on the null.
@JsonKey(name: 'unit_cost') String? get unitCost;/// What the line cost in total, written when the vendor handed the job over («جاهزة»). Null
/// before that: a price agreed with a vendor is not a cost incurred. Folded into [cogs] by
/// the server, so it is read here and never added in again.
@JsonKey(name: 'outsourcing_cost') String? get outsourcingCost; String? get notes;
/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderItemCopyWith<OrderItem> get copyWith => _$OrderItemCopyWithImpl<OrderItem>(this as OrderItem, _$identity);

  /// Serializes this OrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.productVariantId, _this.productVariantId) || other.productVariantId == _this.productVariantId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.variantLabel, _this.variantLabel) || other.variantLabel == _this.variantLabel)&&(identical(other.productCode, _this.productCode) || other.productCode == _this.productCode)&&(identical(other.productImage, _this.productImage) || other.productImage == _this.productImage)&&(identical(other.pricingUnitLabel, _this.pricingUnitLabel) || other.pricingUnitLabel == _this.pricingUnitLabel)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.shortageQuantity, _this.shortageQuantity) || other.shortageQuantity == _this.shortageQuantity)&&(identical(other.shortageWarehouseQuantity, _this.shortageWarehouseQuantity) || other.shortageWarehouseQuantity == _this.shortageWarehouseQuantity)&&(identical(other.undeliveredQuantity, _this.undeliveredQuantity) || other.undeliveredQuantity == _this.undeliveredQuantity)&&(identical(other.undeliveredDisposition, _this.undeliveredDisposition) || other.undeliveredDisposition == _this.undeliveredDisposition)&&(identical(other.undeliveredDispositionLabel, _this.undeliveredDispositionLabel) || other.undeliveredDispositionLabel == _this.undeliveredDispositionLabel)&&(identical(other.restockedQuantity, _this.restockedQuantity) || other.restockedQuantity == _this.restockedQuantity)&&(identical(other.deliveryLoss, _this.deliveryLoss) || other.deliveryLoss == _this.deliveryLoss)&&(identical(other.billableQuantity, _this.billableQuantity) || other.billableQuantity == _this.billableQuantity)&&(identical(other.warehouseQuantity, _this.warehouseQuantity) || other.warehouseQuantity == _this.warehouseQuantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.lineTotal, _this.lineTotal) || other.lineTotal == _this.lineTotal)&&(identical(other.materialCost, _this.materialCost) || other.materialCost == _this.materialCost)&&(identical(other.materialCostActual, _this.materialCostActual) || other.materialCostActual == _this.materialCostActual)&&(identical(other.stockPurchasedAt, _this.stockPurchasedAt) || other.stockPurchasedAt == _this.stockPurchasedAt)&&(identical(other.laborCost, _this.laborCost) || other.laborCost == _this.laborCost)&&(identical(other.overheadCost, _this.overheadCost) || other.overheadCost == _this.overheadCost)&&(identical(other.cogs, _this.cogs) || other.cogs == _this.cogs)&&(identical(other.unitMaterialCost, _this.unitMaterialCost) || other.unitMaterialCost == _this.unitMaterialCost)&&(identical(other.stockUnitLabel, _this.stockUnitLabel) || other.stockUnitLabel == _this.stockUnitLabel)&&(identical(other.isStockedInAnotherUnit, _this.isStockedInAnotherUnit) || other.isStockedInAnotherUnit == _this.isStockedInAnotherUnit)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.unitCost, _this.unitCost) || other.unitCost == _this.unitCost)&&(identical(other.outsourcingCost, _this.outsourcingCost) || other.outsourcingCost == _this.outsourcingCost)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderItem;
  return Object.hashAll([runtimeType,_this.id,_this.productId,_this.productVariantId,_this.productName,_this.variantLabel,_this.productCode,_this.productImage,_this.pricingUnitLabel,_this.quantity,_this.shortageQuantity,_this.shortageWarehouseQuantity,_this.undeliveredQuantity,_this.undeliveredDisposition,_this.undeliveredDispositionLabel,_this.restockedQuantity,_this.deliveryLoss,_this.billableQuantity,_this.warehouseQuantity,_this.unitPrice,_this.lineTotal,_this.materialCost,_this.materialCostActual,_this.stockPurchasedAt,_this.laborCost,_this.overheadCost,_this.cogs,_this.unitMaterialCost,_this.stockUnitLabel,_this.isStockedInAnotherUnit,_this.weight,_this.unitCost,_this.outsourcingCost,_this.notes]);
}

@override
String toString() {
  final _this = this as OrderItem;
  return 'OrderItem(id: ${_this.id}, productId: ${_this.productId}, productVariantId: ${_this.productVariantId}, productName: ${_this.productName}, variantLabel: ${_this.variantLabel}, productCode: ${_this.productCode}, productImage: ${_this.productImage}, pricingUnitLabel: ${_this.pricingUnitLabel}, quantity: ${_this.quantity}, shortageQuantity: ${_this.shortageQuantity}, shortageWarehouseQuantity: ${_this.shortageWarehouseQuantity}, undeliveredQuantity: ${_this.undeliveredQuantity}, undeliveredDisposition: ${_this.undeliveredDisposition}, undeliveredDispositionLabel: ${_this.undeliveredDispositionLabel}, restockedQuantity: ${_this.restockedQuantity}, deliveryLoss: ${_this.deliveryLoss}, billableQuantity: ${_this.billableQuantity}, warehouseQuantity: ${_this.warehouseQuantity}, unitPrice: ${_this.unitPrice}, lineTotal: ${_this.lineTotal}, materialCost: ${_this.materialCost}, materialCostActual: ${_this.materialCostActual}, stockPurchasedAt: ${_this.stockPurchasedAt}, laborCost: ${_this.laborCost}, overheadCost: ${_this.overheadCost}, cogs: ${_this.cogs}, unitMaterialCost: ${_this.unitMaterialCost}, stockUnitLabel: ${_this.stockUnitLabel}, isStockedInAnotherUnit: ${_this.isStockedInAnotherUnit}, weight: ${_this.weight}, unitCost: ${_this.unitCost}, outsourcingCost: ${_this.outsourcingCost}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $OrderItemCopyWith<$Res>  {
  factory $OrderItemCopyWith(OrderItem value, $Res Function(OrderItem) _then) = _$OrderItemCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'product_id') int productId,@JsonKey(name: 'product_variant_id') int productVariantId,@JsonKey(name: 'product_name') String productName,@JsonKey(name: 'variant_label') String variantLabel,@JsonKey(name: 'product_code') String? productCode,@JsonKey(name: 'product_image') ProductImage? productImage,@JsonKey(name: 'pricing_unit_label') String pricingUnitLabel, String quantity,@JsonKey(name: 'shortage_quantity') String? shortageQuantity,@JsonKey(name: 'shortage_warehouse_quantity') String? shortageWarehouseQuantity,@JsonKey(name: 'undelivered_quantity') String? undeliveredQuantity,@JsonKey(name: 'undelivered_disposition') String? undeliveredDisposition,@JsonKey(name: 'undelivered_disposition_label') String? undeliveredDispositionLabel,@JsonKey(name: 'restocked_quantity') String? restockedQuantity,@JsonKey(name: 'delivery_loss') String? deliveryLoss,@JsonKey(name: 'billable_quantity') String? billableQuantity,@JsonKey(name: 'warehouse_quantity') String? warehouseQuantity,@JsonKey(name: 'unit_price') String? unitPrice,@JsonKey(name: 'line_total') String? lineTotal,@JsonKey(name: 'material_cost') String? materialCost,@JsonKey(name: 'material_cost_actual') String? materialCostActual,@JsonKey(name: 'stock_purchased_at') String? stockPurchasedAt,@JsonKey(name: 'labor_cost') String? laborCost,@JsonKey(name: 'overhead_cost') String? overheadCost, String? cogs,@JsonKey(name: 'unit_material_cost') String? unitMaterialCost,@JsonKey(name: 'stock_unit_label') String? stockUnitLabel,@JsonKey(name: 'is_stocked_in_another_unit') bool? isStockedInAnotherUnit, String? weight,@JsonKey(name: 'unit_cost') String? unitCost,@JsonKey(name: 'outsourcing_cost') String? outsourcingCost, String? notes
});


$ProductImageCopyWith<$Res>? get productImage;

}
/// @nodoc
class _$OrderItemCopyWithImpl<$Res>
    implements $OrderItemCopyWith<$Res> {
  _$OrderItemCopyWithImpl(this._self, this._then);

  final OrderItem _self;
  final $Res Function(OrderItem) _then;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? productVariantId = null,Object? productName = null,Object? variantLabel = null,Object? productCode = freezed,Object? productImage = freezed,Object? pricingUnitLabel = null,Object? quantity = null,Object? shortageQuantity = freezed,Object? shortageWarehouseQuantity = freezed,Object? undeliveredQuantity = freezed,Object? undeliveredDisposition = freezed,Object? undeliveredDispositionLabel = freezed,Object? restockedQuantity = freezed,Object? deliveryLoss = freezed,Object? billableQuantity = freezed,Object? warehouseQuantity = freezed,Object? unitPrice = freezed,Object? lineTotal = freezed,Object? materialCost = freezed,Object? materialCostActual = freezed,Object? stockPurchasedAt = freezed,Object? laborCost = freezed,Object? overheadCost = freezed,Object? cogs = freezed,Object? unitMaterialCost = freezed,Object? stockUnitLabel = freezed,Object? isStockedInAnotherUnit = freezed,Object? weight = freezed,Object? unitCost = freezed,Object? outsourcingCost = freezed,Object? notes = freezed,}) {
  return _then(OrderItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,productVariantId: null == productVariantId ? _self.productVariantId : productVariantId // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,variantLabel: null == variantLabel ? _self.variantLabel : variantLabel // ignore: cast_nullable_to_non_nullable
as String,productCode: freezed == productCode ? _self.productCode : productCode // ignore: cast_nullable_to_non_nullable
as String?,productImage: freezed == productImage ? _self.productImage : productImage // ignore: cast_nullable_to_non_nullable
as ProductImage?,pricingUnitLabel: null == pricingUnitLabel ? _self.pricingUnitLabel : pricingUnitLabel // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,shortageQuantity: freezed == shortageQuantity ? _self.shortageQuantity : shortageQuantity // ignore: cast_nullable_to_non_nullable
as String?,shortageWarehouseQuantity: freezed == shortageWarehouseQuantity ? _self.shortageWarehouseQuantity : shortageWarehouseQuantity // ignore: cast_nullable_to_non_nullable
as String?,undeliveredQuantity: freezed == undeliveredQuantity ? _self.undeliveredQuantity : undeliveredQuantity // ignore: cast_nullable_to_non_nullable
as String?,undeliveredDisposition: freezed == undeliveredDisposition ? _self.undeliveredDisposition : undeliveredDisposition // ignore: cast_nullable_to_non_nullable
as String?,undeliveredDispositionLabel: freezed == undeliveredDispositionLabel ? _self.undeliveredDispositionLabel : undeliveredDispositionLabel // ignore: cast_nullable_to_non_nullable
as String?,restockedQuantity: freezed == restockedQuantity ? _self.restockedQuantity : restockedQuantity // ignore: cast_nullable_to_non_nullable
as String?,deliveryLoss: freezed == deliveryLoss ? _self.deliveryLoss : deliveryLoss // ignore: cast_nullable_to_non_nullable
as String?,billableQuantity: freezed == billableQuantity ? _self.billableQuantity : billableQuantity // ignore: cast_nullable_to_non_nullable
as String?,warehouseQuantity: freezed == warehouseQuantity ? _self.warehouseQuantity : warehouseQuantity // ignore: cast_nullable_to_non_nullable
as String?,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String?,lineTotal: freezed == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as String?,materialCost: freezed == materialCost ? _self.materialCost : materialCost // ignore: cast_nullable_to_non_nullable
as String?,materialCostActual: freezed == materialCostActual ? _self.materialCostActual : materialCostActual // ignore: cast_nullable_to_non_nullable
as String?,stockPurchasedAt: freezed == stockPurchasedAt ? _self.stockPurchasedAt : stockPurchasedAt // ignore: cast_nullable_to_non_nullable
as String?,laborCost: freezed == laborCost ? _self.laborCost : laborCost // ignore: cast_nullable_to_non_nullable
as String?,overheadCost: freezed == overheadCost ? _self.overheadCost : overheadCost // ignore: cast_nullable_to_non_nullable
as String?,cogs: freezed == cogs ? _self.cogs : cogs // ignore: cast_nullable_to_non_nullable
as String?,unitMaterialCost: freezed == unitMaterialCost ? _self.unitMaterialCost : unitMaterialCost // ignore: cast_nullable_to_non_nullable
as String?,stockUnitLabel: freezed == stockUnitLabel ? _self.stockUnitLabel : stockUnitLabel // ignore: cast_nullable_to_non_nullable
as String?,isStockedInAnotherUnit: freezed == isStockedInAnotherUnit ? _self.isStockedInAnotherUnit : isStockedInAnotherUnit // ignore: cast_nullable_to_non_nullable
as bool?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,unitCost: freezed == unitCost ? _self.unitCost : unitCost // ignore: cast_nullable_to_non_nullable
as String?,outsourcingCost: freezed == outsourcingCost ? _self.outsourcingCost : outsourcingCost // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductImageCopyWith<$Res>? get productImage {
    if (_self.productImage == null) {
    return null;
  }

  return $ProductImageCopyWith<$Res>(_self.productImage!, (value) {
    return _then(_self.copyWith(productImage: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderItem].
extension OrderItemPatterns on OrderItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderItem value)  $default,){
final _that = this;
switch (_that) {
case _OrderItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'product_id')  int productId, @JsonKey(name: 'product_variant_id')  int productVariantId, @JsonKey(name: 'product_name')  String productName, @JsonKey(name: 'variant_label')  String variantLabel, @JsonKey(name: 'product_code')  String? productCode, @JsonKey(name: 'product_image')  ProductImage? productImage, @JsonKey(name: 'pricing_unit_label')  String pricingUnitLabel,  String quantity, @JsonKey(name: 'shortage_quantity')  String? shortageQuantity, @JsonKey(name: 'shortage_warehouse_quantity')  String? shortageWarehouseQuantity, @JsonKey(name: 'undelivered_quantity')  String? undeliveredQuantity, @JsonKey(name: 'undelivered_disposition')  String? undeliveredDisposition, @JsonKey(name: 'undelivered_disposition_label')  String? undeliveredDispositionLabel, @JsonKey(name: 'restocked_quantity')  String? restockedQuantity, @JsonKey(name: 'delivery_loss')  String? deliveryLoss, @JsonKey(name: 'billable_quantity')  String? billableQuantity, @JsonKey(name: 'warehouse_quantity')  String? warehouseQuantity, @JsonKey(name: 'unit_price')  String? unitPrice, @JsonKey(name: 'line_total')  String? lineTotal, @JsonKey(name: 'material_cost')  String? materialCost, @JsonKey(name: 'material_cost_actual')  String? materialCostActual, @JsonKey(name: 'stock_purchased_at')  String? stockPurchasedAt, @JsonKey(name: 'labor_cost')  String? laborCost, @JsonKey(name: 'overhead_cost')  String? overheadCost,  String? cogs, @JsonKey(name: 'unit_material_cost')  String? unitMaterialCost, @JsonKey(name: 'stock_unit_label')  String? stockUnitLabel, @JsonKey(name: 'is_stocked_in_another_unit')  bool? isStockedInAnotherUnit,  String? weight, @JsonKey(name: 'unit_cost')  String? unitCost, @JsonKey(name: 'outsourcing_cost')  String? outsourcingCost,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that.id,_that.productId,_that.productVariantId,_that.productName,_that.variantLabel,_that.productCode,_that.productImage,_that.pricingUnitLabel,_that.quantity,_that.shortageQuantity,_that.shortageWarehouseQuantity,_that.undeliveredQuantity,_that.undeliveredDisposition,_that.undeliveredDispositionLabel,_that.restockedQuantity,_that.deliveryLoss,_that.billableQuantity,_that.warehouseQuantity,_that.unitPrice,_that.lineTotal,_that.materialCost,_that.materialCostActual,_that.stockPurchasedAt,_that.laborCost,_that.overheadCost,_that.cogs,_that.unitMaterialCost,_that.stockUnitLabel,_that.isStockedInAnotherUnit,_that.weight,_that.unitCost,_that.outsourcingCost,_that.notes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'product_id')  int productId, @JsonKey(name: 'product_variant_id')  int productVariantId, @JsonKey(name: 'product_name')  String productName, @JsonKey(name: 'variant_label')  String variantLabel, @JsonKey(name: 'product_code')  String? productCode, @JsonKey(name: 'product_image')  ProductImage? productImage, @JsonKey(name: 'pricing_unit_label')  String pricingUnitLabel,  String quantity, @JsonKey(name: 'shortage_quantity')  String? shortageQuantity, @JsonKey(name: 'shortage_warehouse_quantity')  String? shortageWarehouseQuantity, @JsonKey(name: 'undelivered_quantity')  String? undeliveredQuantity, @JsonKey(name: 'undelivered_disposition')  String? undeliveredDisposition, @JsonKey(name: 'undelivered_disposition_label')  String? undeliveredDispositionLabel, @JsonKey(name: 'restocked_quantity')  String? restockedQuantity, @JsonKey(name: 'delivery_loss')  String? deliveryLoss, @JsonKey(name: 'billable_quantity')  String? billableQuantity, @JsonKey(name: 'warehouse_quantity')  String? warehouseQuantity, @JsonKey(name: 'unit_price')  String? unitPrice, @JsonKey(name: 'line_total')  String? lineTotal, @JsonKey(name: 'material_cost')  String? materialCost, @JsonKey(name: 'material_cost_actual')  String? materialCostActual, @JsonKey(name: 'stock_purchased_at')  String? stockPurchasedAt, @JsonKey(name: 'labor_cost')  String? laborCost, @JsonKey(name: 'overhead_cost')  String? overheadCost,  String? cogs, @JsonKey(name: 'unit_material_cost')  String? unitMaterialCost, @JsonKey(name: 'stock_unit_label')  String? stockUnitLabel, @JsonKey(name: 'is_stocked_in_another_unit')  bool? isStockedInAnotherUnit,  String? weight, @JsonKey(name: 'unit_cost')  String? unitCost, @JsonKey(name: 'outsourcing_cost')  String? outsourcingCost,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _OrderItem():
return $default(_that.id,_that.productId,_that.productVariantId,_that.productName,_that.variantLabel,_that.productCode,_that.productImage,_that.pricingUnitLabel,_that.quantity,_that.shortageQuantity,_that.shortageWarehouseQuantity,_that.undeliveredQuantity,_that.undeliveredDisposition,_that.undeliveredDispositionLabel,_that.restockedQuantity,_that.deliveryLoss,_that.billableQuantity,_that.warehouseQuantity,_that.unitPrice,_that.lineTotal,_that.materialCost,_that.materialCostActual,_that.stockPurchasedAt,_that.laborCost,_that.overheadCost,_that.cogs,_that.unitMaterialCost,_that.stockUnitLabel,_that.isStockedInAnotherUnit,_that.weight,_that.unitCost,_that.outsourcingCost,_that.notes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'product_id')  int productId, @JsonKey(name: 'product_variant_id')  int productVariantId, @JsonKey(name: 'product_name')  String productName, @JsonKey(name: 'variant_label')  String variantLabel, @JsonKey(name: 'product_code')  String? productCode, @JsonKey(name: 'product_image')  ProductImage? productImage, @JsonKey(name: 'pricing_unit_label')  String pricingUnitLabel,  String quantity, @JsonKey(name: 'shortage_quantity')  String? shortageQuantity, @JsonKey(name: 'shortage_warehouse_quantity')  String? shortageWarehouseQuantity, @JsonKey(name: 'undelivered_quantity')  String? undeliveredQuantity, @JsonKey(name: 'undelivered_disposition')  String? undeliveredDisposition, @JsonKey(name: 'undelivered_disposition_label')  String? undeliveredDispositionLabel, @JsonKey(name: 'restocked_quantity')  String? restockedQuantity, @JsonKey(name: 'delivery_loss')  String? deliveryLoss, @JsonKey(name: 'billable_quantity')  String? billableQuantity, @JsonKey(name: 'warehouse_quantity')  String? warehouseQuantity, @JsonKey(name: 'unit_price')  String? unitPrice, @JsonKey(name: 'line_total')  String? lineTotal, @JsonKey(name: 'material_cost')  String? materialCost, @JsonKey(name: 'material_cost_actual')  String? materialCostActual, @JsonKey(name: 'stock_purchased_at')  String? stockPurchasedAt, @JsonKey(name: 'labor_cost')  String? laborCost, @JsonKey(name: 'overhead_cost')  String? overheadCost,  String? cogs, @JsonKey(name: 'unit_material_cost')  String? unitMaterialCost, @JsonKey(name: 'stock_unit_label')  String? stockUnitLabel, @JsonKey(name: 'is_stocked_in_another_unit')  bool? isStockedInAnotherUnit,  String? weight, @JsonKey(name: 'unit_cost')  String? unitCost, @JsonKey(name: 'outsourcing_cost')  String? outsourcingCost,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that.id,_that.productId,_that.productVariantId,_that.productName,_that.variantLabel,_that.productCode,_that.productImage,_that.pricingUnitLabel,_that.quantity,_that.shortageQuantity,_that.shortageWarehouseQuantity,_that.undeliveredQuantity,_that.undeliveredDisposition,_that.undeliveredDispositionLabel,_that.restockedQuantity,_that.deliveryLoss,_that.billableQuantity,_that.warehouseQuantity,_that.unitPrice,_that.lineTotal,_that.materialCost,_that.materialCostActual,_that.stockPurchasedAt,_that.laborCost,_that.overheadCost,_that.cogs,_that.unitMaterialCost,_that.stockUnitLabel,_that.isStockedInAnotherUnit,_that.weight,_that.unitCost,_that.outsourcingCost,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderItem extends OrderItem {
  const _OrderItem({required this.id, @JsonKey(name: 'product_id') required this.productId, @JsonKey(name: 'product_variant_id') required this.productVariantId, @JsonKey(name: 'product_name') required this.productName, @JsonKey(name: 'variant_label') required this.variantLabel, @JsonKey(name: 'product_code') this.productCode, @JsonKey(name: 'product_image') this.productImage, @JsonKey(name: 'pricing_unit_label') required this.pricingUnitLabel, required this.quantity, @JsonKey(name: 'shortage_quantity') this.shortageQuantity, @JsonKey(name: 'shortage_warehouse_quantity') this.shortageWarehouseQuantity, @JsonKey(name: 'undelivered_quantity') this.undeliveredQuantity, @JsonKey(name: 'undelivered_disposition') this.undeliveredDisposition, @JsonKey(name: 'undelivered_disposition_label') this.undeliveredDispositionLabel, @JsonKey(name: 'restocked_quantity') this.restockedQuantity, @JsonKey(name: 'delivery_loss') this.deliveryLoss, @JsonKey(name: 'billable_quantity') this.billableQuantity, @JsonKey(name: 'warehouse_quantity') this.warehouseQuantity, @JsonKey(name: 'unit_price') this.unitPrice, @JsonKey(name: 'line_total') this.lineTotal, @JsonKey(name: 'material_cost') this.materialCost, @JsonKey(name: 'material_cost_actual') this.materialCostActual, @JsonKey(name: 'stock_purchased_at') this.stockPurchasedAt, @JsonKey(name: 'labor_cost') this.laborCost, @JsonKey(name: 'overhead_cost') this.overheadCost, this.cogs, @JsonKey(name: 'unit_material_cost') this.unitMaterialCost, @JsonKey(name: 'stock_unit_label') this.stockUnitLabel, @JsonKey(name: 'is_stocked_in_another_unit') this.isStockedInAnotherUnit, this.weight, @JsonKey(name: 'unit_cost') this.unitCost, @JsonKey(name: 'outsourcing_cost') this.outsourcingCost, this.notes}): super._();
  factory _OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);

@override final  int id;
@override@JsonKey(name: 'product_id') final  int productId;
@override@JsonKey(name: 'product_variant_id') final  int productVariantId;
/// The snapshot, not the catalogue. A product renamed since must not rewrite this invoice.
@override@JsonKey(name: 'product_name') final  String productName;
@override@JsonKey(name: 'variant_label') final  String variantLabel;
/// The live catalogue row behind the line, for the card that opens it.
///
/// **Both null on a list payload**, which carries the lines without their products, and on a
/// server too old to send them — so the card falls back to the snapshot above and stops
/// advertising a picture it does not have. Never mistaken for the snapshot: a product
/// renamed or rephotographed since shows its new face here while the invoice keeps saying
/// what was sold.
@override@JsonKey(name: 'product_code') final  String? productCode;
@override@JsonKey(name: 'product_image') final  ProductImage? productImage;
@override@JsonKey(name: 'pricing_unit_label') final  String pricingUnitLabel;
@override final  String quantity;
/// What is missing from this line, in this line's own unit. Null until somebody has counted
/// — which is not the same as nothing being missing.
@override@JsonKey(name: 'shortage_quantity') final  String? shortageQuantity;
/// The same gap in the unit the **warehouse** counts — what «النواقص» chases and buys.
///
/// [shortageQuantity] above is the invoice's number: it comes off [billableQuantity] and is
/// priced per [pricingUnitLabel]. This is what will be purchased, what the shelf will
/// receive, and what the cost layer is priced per. Neither can be computed from the other —
/// bags weighed together have no per-bag weight — so on a line where they differ both are
/// stated by whoever declares the shortage.
///
/// Null where the two units agree, which is most lines, and means «the same number».
@override@JsonKey(name: 'shortage_warehouse_quantity') final  String? shortageWarehouseQuantity;
/// What the customer left on the counter, in this line's own unit.
///
/// Null on every line of every order delivered whole, which is nearly all of them —
/// «nothing recorded» rather than «nothing left», the distinction [shortageQuantity]
/// above already makes.
@override@JsonKey(name: 'undelivered_quantity') final  String? undeliveredQuantity;
/// What became of it: `restocked` or `written_off`. Read off the line rather than worked
/// out from the product's heading — re-filing a product must not rewrite a delivery
/// recorded last March.
@override@JsonKey(name: 'undelivered_disposition') final  String? undeliveredDisposition;
/// The same thing in Arabic, ready to print — «أُعيد إلى المخزن» or «خسارة». Sent beside
/// the value for the reason [pricingUnitLabel] is: the app branches on one and shows the
/// other, and never owns the dictionary.
@override@JsonKey(name: 'undelivered_disposition_label') final  String? undeliveredDispositionLabel;
/// كم من المتروك وصل الرفّ فعلاً — **بوحدة المخزن**، لا بوحدة البيع التي عُدَّ بها
/// [undeliveredQuantity] فوقه.
///
/// الرقمان مختلفان كلّما اختلفت الوحدتان: «١٠٠ قطعة» تركها الزبون قد تكون «٦٫٨ كجم» على
/// الميزان، ولا سبيل إلى اشتقاق أحدهما من الآخر — لذلك يُسأل عنه أمين المخزن ويُحفظ. اقرأه
/// مع [stockUnitLabel].
///
/// خالٍ حيث لم يرجع شيء، والمطبوع منه: تلك أكياسٌ تحمل تصميم الزبون، وصفرٌ هنا ادّعاءٌ بأن
/// أحداً فتح الرفّ.
@override@JsonKey(name: 'restocked_quantity') final  String? restockedQuantity;
/// What the goods left behind cost us — **null unless they were a loss**. Bags back on the
/// shelf cost the shop nothing, so a restocked line has no figure here at all.
@override@JsonKey(name: 'delivery_loss') final  String? deliveryLoss;
/// What the line is actually charged for: [quantity] less [shortageQuantity], less
/// [undeliveredQuantity].
///
/// Sent by the server rather than subtracted here, because which quantity an invoice is
/// built on is a rule and rules live in one place — and the rule now has **two**
/// subtrahends where it used to have one, so anything re-deriving it locally is wrong.
/// Null only from a server too old to send it — see [pricedQuantity].
@override@JsonKey(name: 'billable_quantity') final  String? billableQuantity;
/// How much of the warehouse's own unit this line takes off the shelf.
///
/// **Null is the ordinary case and means «نفس وحدة البيع»** — the press deducts [quantity]
/// unchanged. A value here is the exception the scale creates: forty bags sold by the piece
/// may weigh ten kilos together, and the shelf is counted in kilos. It is the total for the
/// whole line, read off a scale, not a per-piece factor — a batch is weighed together, not
/// counted.
@override@JsonKey(name: 'warehouse_quantity') final  String? warehouseQuantity;
/// **Null on a line nobody has priced yet**, which happens in exactly one place: a request
/// from the app for a product the catalogue prices «حسب الطلب». The customer is never shown
/// a price for such a product and cannot send one, so the line arrives blank and the
/// reviewer names the figure on the move that accepts it — see `TransitionFields`.
///
/// Null rather than `'0.00'` all the way down: a zero here would be a line that reads as
/// free, and the whole point of the column being nullable is that the two are different
/// facts. Every screen below draws [awaitingQuoteLabel] where the number would be.
@override@JsonKey(name: 'unit_price') final  String? unitPrice;
@override@JsonKey(name: 'line_total') final  String? lineTotal;
/// The accrual side of [lineTotal]: what this line cost to make, split three ways and
/// summed. **All four null until the line has reached «جاهزة»** — a line nobody has
/// finished has no cost, which is not a cost of zero.
@override@JsonKey(name: 'material_cost') final  String? materialCost;
/// What that material actually cost the business, when the two are not the same number.
///
/// **They differ on a printed line that bought its plain bags off an investor's shelf** at
/// سعر السادة: [materialCost] is then what the press *paid*, which is the figure this line's
/// own profit has to carry, and this is what the goods cost whoever financed them. Equal on
/// every line that bought nothing, which is most of them.
@override@JsonKey(name: 'material_cost_actual') final  String? materialCostActual;
/// When the press bought this line's plain material off the shelf — and null on every line
/// that did not.
///
/// Set, it says the investor behind these goods has already been settled with in full: the
/// delivery will not pay him again, and cancelling this order returns the bags to the
/// company rather than to his deal. «استلم الزبون ما استلمش، المطبعة تتحمّل.»
@override@JsonKey(name: 'stock_purchased_at') final  String? stockPurchasedAt;
@override@JsonKey(name: 'labor_cost') final  String? laborCost;
@override@JsonKey(name: 'overhead_cost') final  String? overheadCost;
/// The three above, added up by the server. Read rather than summed here for the same reason
/// [billableQuantity] is.
@override final  String? cogs;
/// The rate behind [materialCost]: what one unit off the shelf cost us.
///
/// **Divided by the server, not here.** `1234.56 / 3` in Dart is `411.51999999999998`, and
/// every other figure on this screen is a string the server chose the decimals of. Null
/// whenever [materialCost] is.
@override@JsonKey(name: 'unit_material_cost') final  String? unitMaterialCost;
/// The unit [unitMaterialCost] is *per* — **the warehouse's, which need not be the one the
/// line was sold in.** 300 bags weighed 12.5 kilos onto the order cost what those kilos
/// cost, and «تكلفة القطعة» printed over a per-kilo rate is a wrong number, not a rounded
/// one. Null on a payload that carries no shelf — a list, or a server too old to send it —
/// in which case there is no per-unit figure to label either.
@override@JsonKey(name: 'stock_unit_label') final  String? stockUnitLabel;
/// Whether this line's shortage has to be stated twice — once for the invoice and once for
/// the shelf.
///
/// **Read, never inferred.** It depends on the stock item behind the size, two relations out
/// and invisible to any payload the app holds; comparing [pricingUnitLabel] to
/// [stockUnitLabel] would answer wrongly on a list payload that carries neither. Absent
/// rather than false where the shelf was not loaded, so «the units agree» is never read out
/// of a payload that simply never asked.
@override@JsonKey(name: 'is_stocked_in_another_unit') final  bool? isStockedInAnotherUnit;
/// What this line weighs in kilograms, worked out by the server — see [Order.totalWeight],
/// which is the sum of these.
///
/// **Null means there is no weight to state**, never zero: the shelf is counted in pieces,
/// the line has not been weighed yet, or the payload did not carry the shelf at all.
@override final  String? weight;
/// The copy of the size's «سعر التكلفة» taken the day this order was made — what makes a
/// later change to the catalogue leave this order alone. Null on every line we make
/// ourselves, and **absent** for anybody without `products.view_cost`, so the screen gates
/// on the grant rather than on the null.
@override@JsonKey(name: 'unit_cost') final  String? unitCost;
/// What the line cost in total, written when the vendor handed the job over («جاهزة»). Null
/// before that: a price agreed with a vendor is not a cost incurred. Folded into [cogs] by
/// the server, so it is read here and never added in again.
@override@JsonKey(name: 'outsourcing_cost') final  String? outsourcingCost;
@override final  String? notes;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderItemCopyWith<_OrderItem> get copyWith => __$OrderItemCopyWithImpl<_OrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderItem&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productVariantId, productVariantId) || other.productVariantId == productVariantId)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.variantLabel, variantLabel) || other.variantLabel == variantLabel)&&(identical(other.productCode, productCode) || other.productCode == productCode)&&(identical(other.productImage, productImage) || other.productImage == productImage)&&(identical(other.pricingUnitLabel, pricingUnitLabel) || other.pricingUnitLabel == pricingUnitLabel)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.shortageQuantity, shortageQuantity) || other.shortageQuantity == shortageQuantity)&&(identical(other.shortageWarehouseQuantity, shortageWarehouseQuantity) || other.shortageWarehouseQuantity == shortageWarehouseQuantity)&&(identical(other.undeliveredQuantity, undeliveredQuantity) || other.undeliveredQuantity == undeliveredQuantity)&&(identical(other.undeliveredDisposition, undeliveredDisposition) || other.undeliveredDisposition == undeliveredDisposition)&&(identical(other.undeliveredDispositionLabel, undeliveredDispositionLabel) || other.undeliveredDispositionLabel == undeliveredDispositionLabel)&&(identical(other.restockedQuantity, restockedQuantity) || other.restockedQuantity == restockedQuantity)&&(identical(other.deliveryLoss, deliveryLoss) || other.deliveryLoss == deliveryLoss)&&(identical(other.billableQuantity, billableQuantity) || other.billableQuantity == billableQuantity)&&(identical(other.warehouseQuantity, warehouseQuantity) || other.warehouseQuantity == warehouseQuantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.materialCost, materialCost) || other.materialCost == materialCost)&&(identical(other.materialCostActual, materialCostActual) || other.materialCostActual == materialCostActual)&&(identical(other.stockPurchasedAt, stockPurchasedAt) || other.stockPurchasedAt == stockPurchasedAt)&&(identical(other.laborCost, laborCost) || other.laborCost == laborCost)&&(identical(other.overheadCost, overheadCost) || other.overheadCost == overheadCost)&&(identical(other.cogs, cogs) || other.cogs == cogs)&&(identical(other.unitMaterialCost, unitMaterialCost) || other.unitMaterialCost == unitMaterialCost)&&(identical(other.stockUnitLabel, stockUnitLabel) || other.stockUnitLabel == stockUnitLabel)&&(identical(other.isStockedInAnotherUnit, isStockedInAnotherUnit) || other.isStockedInAnotherUnit == isStockedInAnotherUnit)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.unitCost, unitCost) || other.unitCost == unitCost)&&(identical(other.outsourcingCost, outsourcingCost) || other.outsourcingCost == outsourcingCost)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,productId,productVariantId,productName,variantLabel,productCode,productImage,pricingUnitLabel,quantity,shortageQuantity,shortageWarehouseQuantity,undeliveredQuantity,undeliveredDisposition,undeliveredDispositionLabel,restockedQuantity,deliveryLoss,billableQuantity,warehouseQuantity,unitPrice,lineTotal,materialCost,materialCostActual,stockPurchasedAt,laborCost,overheadCost,cogs,unitMaterialCost,stockUnitLabel,isStockedInAnotherUnit,weight,unitCost,outsourcingCost,notes]);
}

@override
String toString() {
    return 'OrderItem(id: $id, productId: $productId, productVariantId: $productVariantId, productName: $productName, variantLabel: $variantLabel, productCode: $productCode, productImage: $productImage, pricingUnitLabel: $pricingUnitLabel, quantity: $quantity, shortageQuantity: $shortageQuantity, shortageWarehouseQuantity: $shortageWarehouseQuantity, undeliveredQuantity: $undeliveredQuantity, undeliveredDisposition: $undeliveredDisposition, undeliveredDispositionLabel: $undeliveredDispositionLabel, restockedQuantity: $restockedQuantity, deliveryLoss: $deliveryLoss, billableQuantity: $billableQuantity, warehouseQuantity: $warehouseQuantity, unitPrice: $unitPrice, lineTotal: $lineTotal, materialCost: $materialCost, materialCostActual: $materialCostActual, stockPurchasedAt: $stockPurchasedAt, laborCost: $laborCost, overheadCost: $overheadCost, cogs: $cogs, unitMaterialCost: $unitMaterialCost, stockUnitLabel: $stockUnitLabel, isStockedInAnotherUnit: $isStockedInAnotherUnit, weight: $weight, unitCost: $unitCost, outsourcingCost: $outsourcingCost, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$OrderItemCopyWith<$Res> implements $OrderItemCopyWith<$Res> {
  factory _$OrderItemCopyWith(_OrderItem value, $Res Function(_OrderItem) _then) = __$OrderItemCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'product_id') int productId,@JsonKey(name: 'product_variant_id') int productVariantId,@JsonKey(name: 'product_name') String productName,@JsonKey(name: 'variant_label') String variantLabel,@JsonKey(name: 'product_code') String? productCode,@JsonKey(name: 'product_image') ProductImage? productImage,@JsonKey(name: 'pricing_unit_label') String pricingUnitLabel, String quantity,@JsonKey(name: 'shortage_quantity') String? shortageQuantity,@JsonKey(name: 'shortage_warehouse_quantity') String? shortageWarehouseQuantity,@JsonKey(name: 'undelivered_quantity') String? undeliveredQuantity,@JsonKey(name: 'undelivered_disposition') String? undeliveredDisposition,@JsonKey(name: 'undelivered_disposition_label') String? undeliveredDispositionLabel,@JsonKey(name: 'restocked_quantity') String? restockedQuantity,@JsonKey(name: 'delivery_loss') String? deliveryLoss,@JsonKey(name: 'billable_quantity') String? billableQuantity,@JsonKey(name: 'warehouse_quantity') String? warehouseQuantity,@JsonKey(name: 'unit_price') String? unitPrice,@JsonKey(name: 'line_total') String? lineTotal,@JsonKey(name: 'material_cost') String? materialCost,@JsonKey(name: 'material_cost_actual') String? materialCostActual,@JsonKey(name: 'stock_purchased_at') String? stockPurchasedAt,@JsonKey(name: 'labor_cost') String? laborCost,@JsonKey(name: 'overhead_cost') String? overheadCost, String? cogs,@JsonKey(name: 'unit_material_cost') String? unitMaterialCost,@JsonKey(name: 'stock_unit_label') String? stockUnitLabel,@JsonKey(name: 'is_stocked_in_another_unit') bool? isStockedInAnotherUnit, String? weight,@JsonKey(name: 'unit_cost') String? unitCost,@JsonKey(name: 'outsourcing_cost') String? outsourcingCost, String? notes
});


@override $ProductImageCopyWith<$Res>? get productImage;

}
/// @nodoc
class __$OrderItemCopyWithImpl<$Res>
    implements _$OrderItemCopyWith<$Res> {
  __$OrderItemCopyWithImpl(this._self, this._then);

  final _OrderItem _self;
  final $Res Function(_OrderItem) _then;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? productVariantId = null,Object? productName = null,Object? variantLabel = null,Object? productCode = freezed,Object? productImage = freezed,Object? pricingUnitLabel = null,Object? quantity = null,Object? shortageQuantity = freezed,Object? shortageWarehouseQuantity = freezed,Object? undeliveredQuantity = freezed,Object? undeliveredDisposition = freezed,Object? undeliveredDispositionLabel = freezed,Object? restockedQuantity = freezed,Object? deliveryLoss = freezed,Object? billableQuantity = freezed,Object? warehouseQuantity = freezed,Object? unitPrice = freezed,Object? lineTotal = freezed,Object? materialCost = freezed,Object? materialCostActual = freezed,Object? stockPurchasedAt = freezed,Object? laborCost = freezed,Object? overheadCost = freezed,Object? cogs = freezed,Object? unitMaterialCost = freezed,Object? stockUnitLabel = freezed,Object? isStockedInAnotherUnit = freezed,Object? weight = freezed,Object? unitCost = freezed,Object? outsourcingCost = freezed,Object? notes = freezed,}) {
  return _then(_OrderItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,productVariantId: null == productVariantId ? _self.productVariantId : productVariantId // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,variantLabel: null == variantLabel ? _self.variantLabel : variantLabel // ignore: cast_nullable_to_non_nullable
as String,productCode: freezed == productCode ? _self.productCode : productCode // ignore: cast_nullable_to_non_nullable
as String?,productImage: freezed == productImage ? _self.productImage : productImage // ignore: cast_nullable_to_non_nullable
as ProductImage?,pricingUnitLabel: null == pricingUnitLabel ? _self.pricingUnitLabel : pricingUnitLabel // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,shortageQuantity: freezed == shortageQuantity ? _self.shortageQuantity : shortageQuantity // ignore: cast_nullable_to_non_nullable
as String?,shortageWarehouseQuantity: freezed == shortageWarehouseQuantity ? _self.shortageWarehouseQuantity : shortageWarehouseQuantity // ignore: cast_nullable_to_non_nullable
as String?,undeliveredQuantity: freezed == undeliveredQuantity ? _self.undeliveredQuantity : undeliveredQuantity // ignore: cast_nullable_to_non_nullable
as String?,undeliveredDisposition: freezed == undeliveredDisposition ? _self.undeliveredDisposition : undeliveredDisposition // ignore: cast_nullable_to_non_nullable
as String?,undeliveredDispositionLabel: freezed == undeliveredDispositionLabel ? _self.undeliveredDispositionLabel : undeliveredDispositionLabel // ignore: cast_nullable_to_non_nullable
as String?,restockedQuantity: freezed == restockedQuantity ? _self.restockedQuantity : restockedQuantity // ignore: cast_nullable_to_non_nullable
as String?,deliveryLoss: freezed == deliveryLoss ? _self.deliveryLoss : deliveryLoss // ignore: cast_nullable_to_non_nullable
as String?,billableQuantity: freezed == billableQuantity ? _self.billableQuantity : billableQuantity // ignore: cast_nullable_to_non_nullable
as String?,warehouseQuantity: freezed == warehouseQuantity ? _self.warehouseQuantity : warehouseQuantity // ignore: cast_nullable_to_non_nullable
as String?,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String?,lineTotal: freezed == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as String?,materialCost: freezed == materialCost ? _self.materialCost : materialCost // ignore: cast_nullable_to_non_nullable
as String?,materialCostActual: freezed == materialCostActual ? _self.materialCostActual : materialCostActual // ignore: cast_nullable_to_non_nullable
as String?,stockPurchasedAt: freezed == stockPurchasedAt ? _self.stockPurchasedAt : stockPurchasedAt // ignore: cast_nullable_to_non_nullable
as String?,laborCost: freezed == laborCost ? _self.laborCost : laborCost // ignore: cast_nullable_to_non_nullable
as String?,overheadCost: freezed == overheadCost ? _self.overheadCost : overheadCost // ignore: cast_nullable_to_non_nullable
as String?,cogs: freezed == cogs ? _self.cogs : cogs // ignore: cast_nullable_to_non_nullable
as String?,unitMaterialCost: freezed == unitMaterialCost ? _self.unitMaterialCost : unitMaterialCost // ignore: cast_nullable_to_non_nullable
as String?,stockUnitLabel: freezed == stockUnitLabel ? _self.stockUnitLabel : stockUnitLabel // ignore: cast_nullable_to_non_nullable
as String?,isStockedInAnotherUnit: freezed == isStockedInAnotherUnit ? _self.isStockedInAnotherUnit : isStockedInAnotherUnit // ignore: cast_nullable_to_non_nullable
as bool?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,unitCost: freezed == unitCost ? _self.unitCost : unitCost // ignore: cast_nullable_to_non_nullable
as String?,outsourcingCost: freezed == outsourcingCost ? _self.outsourcingCost : outsourcingCost // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductImageCopyWith<$Res>? get productImage {
    if (_self.productImage == null) {
    return null;
  }

  return $ProductImageCopyWith<$Res>(_self.productImage!, (value) {
    return _then(_self.copyWith(productImage: value));
  });
}
}


/// @nodoc
mixin _$OrderDesign {

 int get id; int get version; String get status;@JsonKey(name: 'status_label') String get statusLabel;@JsonKey(name: 'is_reviewed') bool get isReviewed;/// The file this version points at, from the customer's library.
///
/// Pointed at, never copied — so what is shown here is the same row the library shows, and
/// `file_url` is the signed link the server minted for *this* request. Absent when the
/// endpoint did not load the relation.
 CustomerDesign? get design;@JsonKey(name: 'rejection_reason') String? get rejectionReason; String? get notes;/// «ألوان الطباعة» — **this order's copy**, taken when the version was attached, and what
/// the press reads. Not `design.printColors`, which may have been edited since: the copy
/// follows the library only while the order still accepts artwork.
@JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> get printColors;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of OrderDesign
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDesignCopyWith<OrderDesign> get copyWith => _$OrderDesignCopyWithImpl<OrderDesign>(this as OrderDesign, _$identity);

  /// Serializes this OrderDesign to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderDesign;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDesign&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusLabel, _this.statusLabel) || other.statusLabel == _this.statusLabel)&&(identical(other.isReviewed, _this.isReviewed) || other.isReviewed == _this.isReviewed)&&(identical(other.design, _this.design) || other.design == _this.design)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.printColors, _this.printColors)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderDesign;
  return Object.hash(runtimeType,_this.id,_this.version,_this.status,_this.statusLabel,_this.isReviewed,_this.design,_this.rejectionReason,_this.notes,const DeepCollectionEquality().hash(_this.printColors),_this.createdAt);
}

@override
String toString() {
  final _this = this as OrderDesign;
  return 'OrderDesign(id: ${_this.id}, version: ${_this.version}, status: ${_this.status}, statusLabel: ${_this.statusLabel}, isReviewed: ${_this.isReviewed}, design: ${_this.design}, rejectionReason: ${_this.rejectionReason}, notes: ${_this.notes}, printColors: ${_this.printColors}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $OrderDesignCopyWith<$Res>  {
  factory $OrderDesignCopyWith(OrderDesign value, $Res Function(OrderDesign) _then) = _$OrderDesignCopyWithImpl;
@useResult
$Res call({
 int id, int version, String status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'is_reviewed') bool isReviewed, CustomerDesign? design,@JsonKey(name: 'rejection_reason') String? rejectionReason, String? notes,@JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> printColors,@JsonKey(name: 'created_at') DateTime? createdAt
});


$CustomerDesignCopyWith<$Res>? get design;

}
/// @nodoc
class _$OrderDesignCopyWithImpl<$Res>
    implements $OrderDesignCopyWith<$Res> {
  _$OrderDesignCopyWithImpl(this._self, this._then);

  final OrderDesign _self;
  final $Res Function(OrderDesign) _then;

/// Create a copy of OrderDesign
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,Object? status = null,Object? statusLabel = null,Object? isReviewed = null,Object? design = freezed,Object? rejectionReason = freezed,Object? notes = freezed,Object? printColors = null,Object? createdAt = freezed,}) {
  return _then(OrderDesign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,isReviewed: null == isReviewed ? _self.isReviewed : isReviewed // ignore: cast_nullable_to_non_nullable
as bool,design: freezed == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as CustomerDesign?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,printColors: null == printColors ? _self.printColors : printColors // ignore: cast_nullable_to_non_nullable
as List<PrintColor>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of OrderDesign
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerDesignCopyWith<$Res>? get design {
    if (_self.design == null) {
    return null;
  }

  return $CustomerDesignCopyWith<$Res>(_self.design!, (value) {
    return _then(_self.copyWith(design: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderDesign].
extension OrderDesignPatterns on OrderDesign {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderDesign value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderDesign() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderDesign value)  $default,){
final _that = this;
switch (_that) {
case _OrderDesign():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderDesign value)?  $default,){
final _that = this;
switch (_that) {
case _OrderDesign() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int version,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'is_reviewed')  bool isReviewed,  CustomerDesign? design, @JsonKey(name: 'rejection_reason')  String? rejectionReason,  String? notes, @JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> printColors, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderDesign() when $default != null:
return $default(_that.id,_that.version,_that.status,_that.statusLabel,_that.isReviewed,_that.design,_that.rejectionReason,_that.notes,_that.printColors,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int version,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'is_reviewed')  bool isReviewed,  CustomerDesign? design, @JsonKey(name: 'rejection_reason')  String? rejectionReason,  String? notes, @JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> printColors, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrderDesign():
return $default(_that.id,_that.version,_that.status,_that.statusLabel,_that.isReviewed,_that.design,_that.rejectionReason,_that.notes,_that.printColors,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int version,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'is_reviewed')  bool isReviewed,  CustomerDesign? design, @JsonKey(name: 'rejection_reason')  String? rejectionReason,  String? notes, @JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> printColors, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderDesign() when $default != null:
return $default(_that.id,_that.version,_that.status,_that.statusLabel,_that.isReviewed,_that.design,_that.rejectionReason,_that.notes,_that.printColors,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderDesign extends OrderDesign {
  const _OrderDesign({required this.id, required this.version, required this.status, @JsonKey(name: 'status_label') required this.statusLabel, @JsonKey(name: 'is_reviewed') this.isReviewed = false, this.design, @JsonKey(name: 'rejection_reason') this.rejectionReason, this.notes, @JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> printColors = const <PrintColor>[], @JsonKey(name: 'created_at') this.createdAt}): _printColors = printColors,super._();
  factory _OrderDesign.fromJson(Map<String, dynamic> json) => _$OrderDesignFromJson(json);

@override final  int id;
@override final  int version;
@override final  String status;
@override@JsonKey(name: 'status_label') final  String statusLabel;
@override@JsonKey(name: 'is_reviewed') final  bool isReviewed;
/// The file this version points at, from the customer's library.
///
/// Pointed at, never copied — so what is shown here is the same row the library shows, and
/// `file_url` is the signed link the server minted for *this* request. Absent when the
/// endpoint did not load the relation.
@override final  CustomerDesign? design;
@override@JsonKey(name: 'rejection_reason') final  String? rejectionReason;
@override final  String? notes;
/// «ألوان الطباعة» — **this order's copy**, taken when the version was attached, and what
/// the press reads. Not `design.printColors`, which may have been edited since: the copy
/// follows the library only while the order still accepts artwork.
 final  List<PrintColor> _printColors;
/// «ألوان الطباعة» — **this order's copy**, taken when the version was attached, and what
/// the press reads. Not `design.printColors`, which may have been edited since: the copy
/// follows the library only while the order still accepts artwork.
@override@JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> get printColors {
  if (_printColors is EqualUnmodifiableListView) return _printColors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_printColors);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of OrderDesign
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDesignCopyWith<_OrderDesign> get copyWith => __$OrderDesignCopyWithImpl<_OrderDesign>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderDesignToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDesign&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.isReviewed, isReviewed) || other.isReviewed == isReviewed)&&(identical(other.design, design) || other.design == design)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.printColors, _printColors)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,version,status,statusLabel,isReviewed,design,rejectionReason,notes,const DeepCollectionEquality().hash(_printColors),createdAt);
}

@override
String toString() {
    return 'OrderDesign(id: $id, version: $version, status: $status, statusLabel: $statusLabel, isReviewed: $isReviewed, design: $design, rejectionReason: $rejectionReason, notes: $notes, printColors: $printColors, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrderDesignCopyWith<$Res> implements $OrderDesignCopyWith<$Res> {
  factory _$OrderDesignCopyWith(_OrderDesign value, $Res Function(_OrderDesign) _then) = __$OrderDesignCopyWithImpl;
@override @useResult
$Res call({
 int id, int version, String status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'is_reviewed') bool isReviewed, CustomerDesign? design,@JsonKey(name: 'rejection_reason') String? rejectionReason, String? notes,@JsonKey(name: 'print_colors', fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> printColors,@JsonKey(name: 'created_at') DateTime? createdAt
});


@override $CustomerDesignCopyWith<$Res>? get design;

}
/// @nodoc
class __$OrderDesignCopyWithImpl<$Res>
    implements _$OrderDesignCopyWith<$Res> {
  __$OrderDesignCopyWithImpl(this._self, this._then);

  final _OrderDesign _self;
  final $Res Function(_OrderDesign) _then;

/// Create a copy of OrderDesign
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = null,Object? status = null,Object? statusLabel = null,Object? isReviewed = null,Object? design = freezed,Object? rejectionReason = freezed,Object? notes = freezed,Object? printColors = null,Object? createdAt = freezed,}) {
  return _then(_OrderDesign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,isReviewed: null == isReviewed ? _self.isReviewed : isReviewed // ignore: cast_nullable_to_non_nullable
as bool,design: freezed == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as CustomerDesign?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,printColors: null == printColors ? _self._printColors : printColors // ignore: cast_nullable_to_non_nullable
as List<PrintColor>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of OrderDesign
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerDesignCopyWith<$Res>? get design {
    if (_self.design == null) {
    return null;
  }

  return $CustomerDesignCopyWith<$Res>(_self.design!, (value) {
    return _then(_self.copyWith(design: value));
  });
}
}


/// @nodoc
mixin _$OrderActor {

 int get id; String get name;
/// Create a copy of OrderActor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderActorCopyWith<OrderActor> get copyWith => _$OrderActorCopyWithImpl<OrderActor>(this as OrderActor, _$identity);

  /// Serializes this OrderActor to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderActor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderActor&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderActor;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as OrderActor;
  return 'OrderActor(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $OrderActorCopyWith<$Res>  {
  factory $OrderActorCopyWith(OrderActor value, $Res Function(OrderActor) _then) = _$OrderActorCopyWithImpl;
@useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class _$OrderActorCopyWithImpl<$Res>
    implements $OrderActorCopyWith<$Res> {
  _$OrderActorCopyWithImpl(this._self, this._then);

  final OrderActor _self;
  final $Res Function(OrderActor) _then;

/// Create a copy of OrderActor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(OrderActor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderActor].
extension OrderActorPatterns on OrderActor {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderActor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderActor() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderActor value)  $default,){
final _that = this;
switch (_that) {
case _OrderActor():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderActor value)?  $default,){
final _that = this;
switch (_that) {
case _OrderActor() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderActor() when $default != null:
return $default(_that.id,_that.name);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name)  $default,) {final _that = this;
switch (_that) {
case _OrderActor():
return $default(_that.id,_that.name);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _OrderActor() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderActor implements OrderActor {
  const _OrderActor({required this.id, required this.name});
  factory _OrderActor.fromJson(Map<String, dynamic> json) => _$OrderActorFromJson(json);

@override final  int id;
@override final  String name;

/// Create a copy of OrderActor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderActorCopyWith<_OrderActor> get copyWith => __$OrderActorCopyWithImpl<_OrderActor>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderActorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderActor&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'OrderActor(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$OrderActorCopyWith<$Res> implements $OrderActorCopyWith<$Res> {
  factory _$OrderActorCopyWith(_OrderActor value, $Res Function(_OrderActor) _then) = __$OrderActorCopyWithImpl;
@override @useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class __$OrderActorCopyWithImpl<$Res>
    implements _$OrderActorCopyWith<$Res> {
  __$OrderActorCopyWithImpl(this._self, this._then);

  final _OrderActor _self;
  final $Res Function(_OrderActor) _then;

/// Create a copy of OrderActor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_OrderActor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrderTransitionRecord {

 int get id;/// Null exactly once per order: the row that records it being taken.
@JsonKey(name: 'from_status_label') String? get fromStatusLabel;/// Where the order landed, as a code — so a row can wear the status's own colour and glyph.
///
/// The label beside it is what gets *printed*; this is only ever asked for the legend, and
/// it falls back to [OrderStatus.unknown] — a status added on the server after this build
/// shipped still reads correctly in neutral rather than failing to parse the whole order.
@JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown) OrderStatus get toStatus;@JsonKey(name: 'to_status_label') String get toStatusLabel;/// What was typed when the order was moved — «العميل غيّر رأيه», «ناقص ٤٠ كيس».
///
/// This is the note of a *status*, which is what «ملاحظات الطلبية» is a page of: the order's
/// own note says what the job is, and each of these says what happened at one step of it.
 String? get reason;/// Who moved it. Null for a move made by a console command or a seeder — the column is
/// nullable for exactly that — and for a build of the API that did not load the relation.
///
/// It is the other half of [reason]: «تم الإلغاء — العميل غيّر رأيه» is a different fact
/// from the same sentence with a name against it, and the name is what makes the timeline
/// answerable rather than merely readable.
 OrderActor? get user;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of OrderTransitionRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderTransitionRecordCopyWith<OrderTransitionRecord> get copyWith => _$OrderTransitionRecordCopyWithImpl<OrderTransitionRecord>(this as OrderTransitionRecord, _$identity);

  /// Serializes this OrderTransitionRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderTransitionRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderTransitionRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromStatusLabel, _this.fromStatusLabel) || other.fromStatusLabel == _this.fromStatusLabel)&&(identical(other.toStatus, _this.toStatus) || other.toStatus == _this.toStatus)&&(identical(other.toStatusLabel, _this.toStatusLabel) || other.toStatusLabel == _this.toStatusLabel)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderTransitionRecord;
  return Object.hash(runtimeType,_this.id,_this.fromStatusLabel,_this.toStatus,_this.toStatusLabel,_this.reason,_this.user,_this.createdAt);
}

@override
String toString() {
  final _this = this as OrderTransitionRecord;
  return 'OrderTransitionRecord(id: ${_this.id}, fromStatusLabel: ${_this.fromStatusLabel}, toStatus: ${_this.toStatus}, toStatusLabel: ${_this.toStatusLabel}, reason: ${_this.reason}, user: ${_this.user}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $OrderTransitionRecordCopyWith<$Res>  {
  factory $OrderTransitionRecordCopyWith(OrderTransitionRecord value, $Res Function(OrderTransitionRecord) _then) = _$OrderTransitionRecordCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'from_status_label') String? fromStatusLabel,@JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown) OrderStatus toStatus,@JsonKey(name: 'to_status_label') String toStatusLabel, String? reason, OrderActor? user,@JsonKey(name: 'created_at') DateTime? createdAt
});


$OrderActorCopyWith<$Res>? get user;

}
/// @nodoc
class _$OrderTransitionRecordCopyWithImpl<$Res>
    implements $OrderTransitionRecordCopyWith<$Res> {
  _$OrderTransitionRecordCopyWithImpl(this._self, this._then);

  final OrderTransitionRecord _self;
  final $Res Function(OrderTransitionRecord) _then;

/// Create a copy of OrderTransitionRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromStatusLabel = freezed,Object? toStatus = null,Object? toStatusLabel = null,Object? reason = freezed,Object? user = freezed,Object? createdAt = freezed,}) {
  return _then(OrderTransitionRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fromStatusLabel: freezed == fromStatusLabel ? _self.fromStatusLabel : fromStatusLabel // ignore: cast_nullable_to_non_nullable
as String?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as OrderStatus,toStatusLabel: null == toStatusLabel ? _self.toStatusLabel : toStatusLabel // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as OrderActor?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of OrderTransitionRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderTransitionRecord].
extension OrderTransitionRecordPatterns on OrderTransitionRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderTransitionRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderTransitionRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderTransitionRecord value)  $default,){
final _that = this;
switch (_that) {
case _OrderTransitionRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderTransitionRecord value)?  $default,){
final _that = this;
switch (_that) {
case _OrderTransitionRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'from_status_label')  String? fromStatusLabel, @JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown)  OrderStatus toStatus, @JsonKey(name: 'to_status_label')  String toStatusLabel,  String? reason,  OrderActor? user, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderTransitionRecord() when $default != null:
return $default(_that.id,_that.fromStatusLabel,_that.toStatus,_that.toStatusLabel,_that.reason,_that.user,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'from_status_label')  String? fromStatusLabel, @JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown)  OrderStatus toStatus, @JsonKey(name: 'to_status_label')  String toStatusLabel,  String? reason,  OrderActor? user, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrderTransitionRecord():
return $default(_that.id,_that.fromStatusLabel,_that.toStatus,_that.toStatusLabel,_that.reason,_that.user,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'from_status_label')  String? fromStatusLabel, @JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown)  OrderStatus toStatus, @JsonKey(name: 'to_status_label')  String toStatusLabel,  String? reason,  OrderActor? user, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderTransitionRecord() when $default != null:
return $default(_that.id,_that.fromStatusLabel,_that.toStatus,_that.toStatusLabel,_that.reason,_that.user,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderTransitionRecord extends OrderTransitionRecord {
  const _OrderTransitionRecord({required this.id, @JsonKey(name: 'from_status_label') this.fromStatusLabel, @JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown) this.toStatus = OrderStatus.unknown, @JsonKey(name: 'to_status_label') required this.toStatusLabel, this.reason, this.user, @JsonKey(name: 'created_at') this.createdAt}): super._();
  factory _OrderTransitionRecord.fromJson(Map<String, dynamic> json) => _$OrderTransitionRecordFromJson(json);

@override final  int id;
/// Null exactly once per order: the row that records it being taken.
@override@JsonKey(name: 'from_status_label') final  String? fromStatusLabel;
/// Where the order landed, as a code — so a row can wear the status's own colour and glyph.
///
/// The label beside it is what gets *printed*; this is only ever asked for the legend, and
/// it falls back to [OrderStatus.unknown] — a status added on the server after this build
/// shipped still reads correctly in neutral rather than failing to parse the whole order.
@override@JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown) final  OrderStatus toStatus;
@override@JsonKey(name: 'to_status_label') final  String toStatusLabel;
/// What was typed when the order was moved — «العميل غيّر رأيه», «ناقص ٤٠ كيس».
///
/// This is the note of a *status*, which is what «ملاحظات الطلبية» is a page of: the order's
/// own note says what the job is, and each of these says what happened at one step of it.
@override final  String? reason;
/// Who moved it. Null for a move made by a console command or a seeder — the column is
/// nullable for exactly that — and for a build of the API that did not load the relation.
///
/// It is the other half of [reason]: «تم الإلغاء — العميل غيّر رأيه» is a different fact
/// from the same sentence with a name against it, and the name is what makes the timeline
/// answerable rather than merely readable.
@override final  OrderActor? user;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of OrderTransitionRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderTransitionRecordCopyWith<_OrderTransitionRecord> get copyWith => __$OrderTransitionRecordCopyWithImpl<_OrderTransitionRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderTransitionRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderTransitionRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.fromStatusLabel, fromStatusLabel) || other.fromStatusLabel == fromStatusLabel)&&(identical(other.toStatus, toStatus) || other.toStatus == toStatus)&&(identical(other.toStatusLabel, toStatusLabel) || other.toStatusLabel == toStatusLabel)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.user, user) || other.user == user)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromStatusLabel,toStatus,toStatusLabel,reason,user,createdAt);
}

@override
String toString() {
    return 'OrderTransitionRecord(id: $id, fromStatusLabel: $fromStatusLabel, toStatus: $toStatus, toStatusLabel: $toStatusLabel, reason: $reason, user: $user, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrderTransitionRecordCopyWith<$Res> implements $OrderTransitionRecordCopyWith<$Res> {
  factory _$OrderTransitionRecordCopyWith(_OrderTransitionRecord value, $Res Function(_OrderTransitionRecord) _then) = __$OrderTransitionRecordCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'from_status_label') String? fromStatusLabel,@JsonKey(name: 'to_status', unknownEnumValue: OrderStatus.unknown) OrderStatus toStatus,@JsonKey(name: 'to_status_label') String toStatusLabel, String? reason, OrderActor? user,@JsonKey(name: 'created_at') DateTime? createdAt
});


@override $OrderActorCopyWith<$Res>? get user;

}
/// @nodoc
class __$OrderTransitionRecordCopyWithImpl<$Res>
    implements _$OrderTransitionRecordCopyWith<$Res> {
  __$OrderTransitionRecordCopyWithImpl(this._self, this._then);

  final _OrderTransitionRecord _self;
  final $Res Function(_OrderTransitionRecord) _then;

/// Create a copy of OrderTransitionRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromStatusLabel = freezed,Object? toStatus = null,Object? toStatusLabel = null,Object? reason = freezed,Object? user = freezed,Object? createdAt = freezed,}) {
  return _then(_OrderTransitionRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fromStatusLabel: freezed == fromStatusLabel ? _self.fromStatusLabel : fromStatusLabel // ignore: cast_nullable_to_non_nullable
as String?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as OrderStatus,toStatusLabel: null == toStatusLabel ? _self.toStatusLabel : toStatusLabel // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as OrderActor?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of OrderTransitionRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
