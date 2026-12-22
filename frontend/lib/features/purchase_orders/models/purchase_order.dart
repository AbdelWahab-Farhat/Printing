import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart'
    show Currency;
import 'package:dayaa/features/vendors/models/stock_arrival.dart';
import 'package:dayaa/features/warehouses/models/warehouse_stock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order.freezed.dart';
part 'purchase_order.g.dart';

/// Where a purchase order is, and the only moves it may make from there.
///
/// **The app keeps its own copy of this map, and that is the one place this feature differs
/// from orders.** `OrderResource` publishes `available_transitions` already narrowed to what the
/// signed-in user may do, so the order screen holds no rules at all. `PurchaseOrderResource`
/// publishes only `status` — so the buttons here are drawn from [allowedNext], which mirrors
/// `PurchaseOrderStatus.php`. The server refuses anything wrong either way; this copy decides
/// only what is *offered*, and `purchase_order_status_contract_test.dart` reads the PHP so the
/// two cannot drift silently.
enum PurchaseOrderStatus {
  @JsonValue('new')
  fresh('new', 'جديد'),
  @JsonValue('arrived')
  arrived('arrived', 'قيد الاستلام'),
  @JsonValue('completed')
  completed('completed', 'مكتمل'),
  @JsonValue('cancelled')
  cancelled('cancelled', 'ملغى'),

  /// A status this build has never heard of. Reached through `unknownEnumValue`, so one new
  /// case on the server does not turn a whole page into a parse failure.
  unknown('', '');

  const PurchaseOrderStatus(this.wire, this.label);

  final String wire;

  /// Mirrors the server's own `label()`. Held here because, unlike an order, a purchase order
  /// does not travel with `status_label` on every screen that names a status — the picker in
  /// the filter has to name all four before any order is loaded.
  final String label;

  /// Mirrors `PurchaseOrderStatus::allowedNext()` exactly, including the move no button
  /// offers — see [offeredNext]. Kept faithful so the contract test compares like with like.
  List<PurchaseOrderStatus> get allowedNext => switch (this) {
    PurchaseOrderStatus.fresh => const [
      PurchaseOrderStatus.arrived,
      PurchaseOrderStatus.cancelled,
    ],
    PurchaseOrderStatus.arrived => const [
      PurchaseOrderStatus.completed,
      PurchaseOrderStatus.cancelled,
    ],
    _ => const [],
  };

  /// The moves a person may actually make — cancelling, and nothing else.
  ///
  /// **Two of the machine's moves are deliberately on no button, for different reasons.**
  ///
  /// «مكتمل» is refused by the endpoint. `allowedNext()` lists it because completion *is* a legal
  /// next state, but it is reached by booking in a shipment — any shipment, however short, see
  /// [isReceivable] — and `ChangePurchaseOrderStatusRequest` accepts only `arrived` and
  /// `cancelled`. A button for it would ask the server for something it answers «لا يمكن تحويل
  /// أمر الشراء إلى هذه الحالة يدوياً», on a screen that offered it.
  ///
  /// «قيد الاستلام» is accepted by the endpoint, and nothing needs it. A shipment may be booked
  /// in straight from «جديد» — see [isReceivable] — and it lands the order on «مكتمل» either way,
  /// never here. So a «إرسال للمورد» button opened nothing; all it did was end [isEditable]
  /// before any goods had turned up, which is a cost with no matching gain.
  ///
  /// So the map is mirrored faithfully above and narrowed here, in one place, with the reasons
  /// written down.
  List<PurchaseOrderStatus> get offeredNext => allowedNext
      .where((status) => status == PurchaseOrderStatus.cancelled)
      .toList(growable: false);

  /// Nothing follows it, and no *transition* leads back out.
  ///
  /// **Not «nothing reopens it», which it used to say.** A completed order can be reopened —
  /// not by a move on this machine, but by undoing the receipt underneath it, which takes the
  /// stock back off the shelf and leaves the order on «قيد الاستلام» to be received again. That
  /// is a correction to the ledger that happens to reopen the paperwork, so it belongs on the
  /// speed dial beside «تسجيل شحنة» and never in [offeredNext] — see `PurchaseOrder`'s
  /// `canReverseReceipt`.
  bool get isFinal =>
      this == PurchaseOrderStatus.completed ||
      this == PurchaseOrderStatus.cancelled;

  /// Whether the document and its lines may still be changed. «جديد» alone, mirroring
  /// `isEditable()` — once anything has arrived, the paperwork is what the shipment was checked
  /// against.
  bool get isEditable => this == PurchaseOrderStatus.fresh;

  /// Whether a shipment may still be booked in against it.
  ///
  /// **Including «جديد»**, which surprises people: there is no need to «send» an order before
  /// the goods turn up, and requiring it would have staff pressing a button to describe
  /// something that already happened.
  ///
  /// **And excluding «مكتمل», which is now the state a first shipment leaves behind** — «تسجيل
  /// شحنات دوما يخليها مكتملة حتى لو في نواقص وتسجل كنواقص», the owner on 2026-09-06. So the
  /// receive button shows once and then goes: whatever the supplier still owes is read off the
  /// lines as «متبقٍ», and goods that turn up later are their own arrival, booked through the
  /// stock-arrivals screen rather than against this order.
  bool get isReceivable =>
      this == PurchaseOrderStatus.fresh || this == PurchaseOrderStatus.arrived;

  static PurchaseOrderStatus fromWire(String? wire) =>
      values.firstWhere((status) => status.wire == wire, orElse: () => unknown);

  /// Everything a person may filter by. [unknown] is what the app *reads*, never what it offers.
  static List<PurchaseOrderStatus> get choices =>
      values.where((status) => status != unknown).toList(growable: false);

  /// Everything still owed a move — «أوامر الشراء الجارية».
  ///
  /// **Derived from [isFinal] rather than listed**, so a fifth status added to this enum joins
  /// this queue by default. That is the right default: a new state is work until somebody says
  /// otherwise, and two hand-written lists over one machine are two things to keep in step.
  ///
  /// **«جديد» is in it**, which is the decision worth writing down: a draft nobody sent is stock
  /// the shop decided to buy and has not bought, and one forgotten there for a month is exactly
  /// what this queue exists to surface. See VENDOR-PURCHASE-ORDERS-SECTION.md §١.
  static List<PurchaseOrderStatus> get inProgress =>
      choices.where((status) => !status.isFinal).toList(growable: false);

  /// What arrived in full — «أوامر الشراء المكتملة».
  ///
  /// «مكتمل» alone. Named apart from the case it contains because a static getter cannot share
  /// a name with an enum constant; it is a group of one today and stays a group because the
  /// screens ask it as one.
  static List<PurchaseOrderStatus> get fulfilled =>
      choices.where((status) => status == completed).toList(growable: false);

  /// What was called off — «أوامر الشراء الملغاة».
  ///
  /// **Its own box, beside the other two rather than folded into either.** It is not in progress
  /// — nobody will work on it — and not completed — nothing arrived. Written as a filter over
  /// every cancellation rather than as `[cancelled]`, so a second kind of cancellation added
  /// later lands here instead of quietly disappearing from all three groups.
  static List<PurchaseOrderStatus> get cancellations =>
      choices.where((status) => status == cancelled).toList(growable: false);
}

/// Paperwork raised against a supplier: what we asked for, how much of it has turned up, and
/// what it costs.
///
/// **The cost is what we pay a vendor, which no catalogue can answer.** A sale is priced from
/// the product's own tiers; a purchase is priced by whoever we are buying from, so the cost is
/// typed per line and has no fallback to quote against. [totalAmount] is derived by the server
/// from those lines and never added up here.
///
/// **And the invoice is not the whole cost.** Delivery, unloading and customs are charged on the
/// order rather than on any one line, so the server holds them in [additionalCosts] and spreads
/// them across the lines in proportion to what each is worth — see [PurchaseOrderItem]'s
/// `final` figures. That is the number a job's margin is worked out against, so it is the number
/// the screens lead with.
@freezed
abstract class PurchaseOrder with _$PurchaseOrder {
  const factory PurchaseOrder({
    required int id,
    @JsonKey(name: 'vendor_id') required int vendorId,

    /// Present on every screen that lists or opens one; absent from the reply to a status
    /// change, which is why the detail screen re-reads rather than trusting what came back.
    ArrivalRef? vendor,

    /// Nullable: a warehouse can be deleted once it is empty, and an order that named it keeps
    /// its key pointing at nothing. Receiving refuses in that case rather than guessing.
    @JsonKey(name: 'warehouse_id') int? warehouseId,
    ArrivalRef? warehouse,

    @JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown)
    required PurchaseOrderStatus status,

    /// The Arabic the server chose. Rendered as-is wherever *this* order is on screen, so a
    /// status added on the server still reads correctly here.
    @JsonKey(name: 'status_label') required String statusLabel,

    /// `LYD` or `USD` — every amount on the order is in it (USD-ACCOUNTS.md §٤). Picked when the
    /// order is raised and never changed. Read it through [currency].
    @JsonKey(name: 'currency') @Default('LYD') String currencyCode,

    /// Dinars per dollar a dollar order's stock was priced at when it was received
    /// (USD-ACCOUNTS.md §٥). Null until then, and always on a dinar order.
    @JsonKey(name: 'arrival_rate') String? arrivalRate,

    /// «سعر النظام» — what the receive screen opens its rate field on. Sent on a dollar order
    /// alone, and null until the owner writes one.
    @JsonKey(name: 'system_usd_rate') String? systemUsdRate,

    /// Dinars per dollar the funded lines were bought at — asked when the order was funded. The
    /// funded goods keep it at arrival (USD-ACCOUNTS.md §٥).
    @JsonKey(name: 'funding_rate') String? fundingRate,

    /// The funding rate and the arrival rate disagree. Nothing is booked for it — the owner's
    /// decision of 2026-11-10 — so this is what the order's screen says.
    @JsonKey(name: 'rate_difference')
    PurchaseOrderRateDifference? rateDifference,

    /// Plain `YYYY-MM-DD`, not a timestamp — the day the order was placed, not an instant.
    @JsonKey(name: 'order_date') required String orderDate,
    @JsonKey(name: 'expected_date') String? expectedDate,

    String? notes,

    /// What the whole order costs, summed by the server from its lines.
    ///
    /// Null on an order raised before cost tracking existed — which is «غير مسجّل», not «صفر»,
    /// and the screens say so rather than drawing a free purchase.
    ///
    /// **Already inclusive of [totalAdditionalCost].** Each line's `final_total_cost` carries its
    /// allocated share, and this is the sum of those — so the two are never added together on
    /// screen, only shown as a total and the part of it that was not goods.
    @JsonKey(name: 'total_amount') String? totalAmount,

    /// Delivery, unloading, customs — what the order cost beyond the goods themselves, summed
    /// by the server from [additionalCosts].
    @JsonKey(name: 'total_additional_cost') String? totalAdditionalCost,

    /// What the vendor is owed — [totalAmount] less every cost paid to somebody else (a drawer,
    /// or a «التزام»). The figure the vendor's account reads; null where [totalAmount] is.
    @JsonKey(name: 'vendor_amount') String? vendorAmount,

    /// The order-level costs one by one, as they were typed.
    ///
    /// **Sent with the list as well as with a single order**, so the edit form always opens on
    /// the full current set — which matters, because saving replaces the set wholesale and a
    /// form that opened on half of it would delete the rest.
    @JsonKey(name: 'additional_costs')
    @Default(<PurchaseOrderAdditionalCost>[])
    List<PurchaseOrderAdditionalCost> additionalCosts,

    /// Present when one order was fetched, and on the list. Absent from a status change.
    @Default(<PurchaseOrderItem>[]) List<PurchaseOrderItem> items,

    /// The deals financing this order — **one per group of lines**, because the claim the
    /// receipt reads is per line and one lorry may be paid for by two sets of partners.
    ///
    /// Sent with a single order only, and empty on the ordinary one the company bought for
    /// itself. Each carries the money each man put in beside the percentage it produced.
    @JsonKey(name: 'investor_funding')
    @Default(<PurchaseOrderFunding>[])
    List<PurchaseOrderFunding> investorFunding,

    /// The investors' share of profit a deal struck on this order would be born with — the
    /// company default, sent so the funding screen shows the number rather than implying it.
    @JsonKey(name: 'default_investor_profit_share_percent')
    String? defaultInvestorProfitSharePercent,

    /// When the ordinary 24-hour window on undoing this order's receipt closes.
    ///
    /// Null when there is no live receipt behind it — anything not «مكتمل», or a receipt already
    /// undone. **Sent on the detail endpoint only**, so the list carries neither this nor
    /// [canReverseReceipt] and nothing drawn from a list row may reach for them.
    @JsonKey(name: 'receipt_reversible_until') DateTime? receiptReversibleUntil,

    /// Whether **this** caller may undo the receipt right now — the clock, or the grant that
    /// waives it, already folded together by the server.
    ///
    /// The same order answers `false` to a storekeeper on day three and `true` to a manager
    /// holding `purchase_orders.reverse_receipt_any_time`. **Read it; never re-derive it from
    /// [receiptReversibleUntil]**, or the two disagree the day the window changes.
    ///
    /// **Defaults to `false`, and that default is the point.** The list omits the key, and a
    /// missing answer has to read as «no» rather than as «unknown, so offer the button».
    @JsonKey(name: 'can_reverse_receipt')
    @Default(false)
    bool canReverseReceipt,

    /// Goods handed back to the vendor, newest first — the ones taken back too.
    @Default(<PurchaseOrderReturn>[]) List<PurchaseOrderReturn> returns,

    /// `none`, `partial` or `full` — read off the server, never recounted here.
    @JsonKey(name: 'return_state') @Default('none') String returnState,

    /// Whether this caller may hand goods back right now. Defaults to `false`: the list omits it,
    /// and a missing answer reads as «no» rather than «unknown, so offer the button».
    @JsonKey(name: 'can_return') @Default(false) bool canReturn,

    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _PurchaseOrder;

  const PurchaseOrder._();

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderFromJson(json);

  /// Who it was raised against, however much of them arrived with it.
  String get vendorName => vendor?.name ?? 'مورد #$vendorId';

  /// The currency of every amount on it. An older server sends none: dinars.
  Currency get currency => Currency.fromWire(currencyCode);

  /// Raised in dollars: paid from a dollar account, and received at a rate that prices its stock
  /// in dinars. Funding by investors waits for an owner's decision (USD-ACCOUNTS.md §١١), so the
  /// screens do not offer it.
  bool get isDollar => currency == Currency.usd;

  String get warehouseName => warehouse?.name ?? 'بلا مخزن';

  /// Whether anything at all has been booked in against it yet.
  bool get hasReceipts => items.any((item) => item.hasReceipts);

  /// Some, but not all, of what arrived has gone back to the vendor.
  bool get isPartlyReturned => returnState == 'partial';

  /// Everything that arrived has gone back.
  bool get isFullyReturned => returnState == 'full';

  /// Whether anything beyond the goods was charged on this order.
  ///
  /// Read off the list rather than off [totalAdditionalCost]: most orders have none, and a
  /// «التكاليف الإضافية» section drawn empty — or a «٠ د.ل» row — is a question on every screen
  /// that has no answer worth reading.
  bool get hasAdditionalCosts => additionalCosts.isNotEmpty;

  /// The costs typed when the order was raised.
  List<PurchaseOrderAdditionalCost> get plannedCosts => [
    for (final cost in additionalCosts)
      if (!cost.isArrivalCost) cost,
  ];

  /// The costs typed on the receive screen — «تكاليف الوصول».
  List<PurchaseOrderAdditionalCost> get arrivalCosts => [
    for (final cost in additionalCosts)
      if (cost.isArrivalCost) cost,
  ];

  /// Whether some of its costs were paid to somebody other than the vendor, so what the vendor
  /// is owed differs from the order's total and is worth its own row.
  bool get hasCostsPaidElsewhere =>
      additionalCosts.any((cost) => !cost.isOnVendorBill);
}

/// A dollar order funded at one rate and received at another — USD-ACCOUNTS.md §٥.
///
/// Every figure is the server's. [perDollar] and [dinars] are sizes; which way they went is
/// [direction] — `higher` when the dollars cost more at arrival than when they were funded.
@freezed
abstract class PurchaseOrderRateDifference with _$PurchaseOrderRateDifference {
  const factory PurchaseOrderRateDifference({
    @JsonKey(name: 'funding_rate') required String fundingRate,
    @JsonKey(name: 'arrival_rate') required String arrivalRate,
    @JsonKey(name: 'per_dollar') required String perDollar,
    required String direction,

    /// The funded lines' dollars — what the gap is counted on.
    @JsonKey(name: 'funded_dollars') required String fundedDollars,

    /// [perDollar] × [fundedDollars], in dinars.
    required String dinars,
  }) = _PurchaseOrderRateDifference;

  const PurchaseOrderRateDifference._();

  factory PurchaseOrderRateDifference.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderRateDifferenceFromJson(json);

  /// The dollars cost more at arrival than when they were funded.
  bool get isHigher => direction == 'higher';
}

/// One order-level cost not tied to any line — delivery, unloading, customs.
///
/// **Spread across the lines by the server, not shown as a separate bill.** Each line's
/// `final_total_cost` already carries its share; this is the itemised split, kept so the detail
/// screen can answer «why is this line dearer than the invoice said».
@freezed
abstract class PurchaseOrderAdditionalCost with _$PurchaseOrderAdditionalCost {
  const factory PurchaseOrderAdditionalCost({
    required int id,
    required String name,

    /// A string like every other money field here: `'10.00'` as the server stored it.
    required String amount,

    /// `LYD` or `USD` — the order's on the vendor's bill, the drawer's when paid from one
    /// (USD-ACCOUNTS.md §٧). [amount] is in it. Read it through [currency].
    @JsonKey(name: 'currency') @Default('LYD') String currencyCode,

    /// The receipt it was typed on; null on a cost planned when the order was raised.
    @JsonKey(name: 'stock_arrival_id') int? stockArrivalId,

    /// Who was paid. Null is the vendor's bill; otherwise the drawer that paid it, or the
    /// «التزام» it is owed to ([treasuryAccount]'s `kind` is `payable`).
    @JsonKey(name: 'treasury_account_id') int? treasuryAccountId,
    @JsonKey(name: 'treasury_account') PaymentAccountRef? treasuryAccount,

    /// What can still come back. The server reads it off the treasury, so a deal's share of the
    /// cost is never in it. Absent everywhere but one order's own screen.
    @JsonKey(name: 'refundable_amount') String? refundableAmount,

    /// Every refund on this cost, newest first — the ones taken back too.
    @Default(<PurchaseOrderCostRefund>[]) List<PurchaseOrderCostRefund> refunds,
  }) = _PurchaseOrderAdditionalCost;

  const PurchaseOrderAdditionalCost._();

  factory PurchaseOrderAdditionalCost.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderAdditionalCostFromJson(json);

  /// `'10.00'` → `'10'`, ready for a widget.
  String get amountLabel => groupedDecimal(amount);

  /// What [amount] is in. An older server sends none: dinars.
  Currency get currency => Currency.fromWire(currencyCode);

  bool get isArrivalCost => stockArrivalId != null;

  bool get isOnVendorBill => treasuryAccountId == null;

  /// Whether the account that paid is a manual «التزام» rather than a drawer.
  bool get isOwedToPayable => treasuryAccount?.kind == 'payable';

  /// Whether any of it is still out of its account.
  bool get hasRefundableAmount =>
      (double.tryParse(refundableAmount ?? '') ?? 0) > 0;

  /// «على فاتورة المورد» · «دُفعت من الخزنة» · «علينا لـ المخلّص».
  String get paidByLabel {
    if (isOnVendorBill) return 'على فاتورة المورد';

    final name = treasuryAccount?.name ?? 'حساب #$treasuryAccountId';

    return isOwedToPayable ? 'علينا لـ$name' : 'دُفعت من $name';
  }
}

/// Money that came back on a cost, and why. Taken back by stamping, so it stays on the list.
@freezed
abstract class PurchaseOrderCostRefund with _$PurchaseOrderCostRefund {
  const factory PurchaseOrderCostRefund({
    required int id,
    required String amount,
    required String reason,
    @JsonKey(name: 'recorded_by_name') String? recordedByName,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'is_reversed') @Default(false) bool isReversed,
    @JsonKey(name: 'reversal_reason') String? reversalReason,
  }) = _PurchaseOrderCostRefund;

  const PurchaseOrderCostRefund._();

  factory PurchaseOrderCostRefund.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderCostRefundFromJson(json);

  String get amountLabel => groupedDecimal(amount);
}

/// Goods handed back to the vendor, and how the money was reckoned. Taken back by stamping, so a
/// reversed return stays on the list.
@freezed
abstract class PurchaseOrderReturn with _$PurchaseOrderReturn {
  const factory PurchaseOrderReturn({
    required int id,
    ArrivalRef? warehouse,

    /// `item_price`, `with_cost_share` or `custom`.
    @JsonKey(name: 'refund_mode') required String refundMode,
    @JsonKey(name: 'refund_mode_label') String? refundModeLabel,

    /// In the order's currency.
    @JsonKey(name: 'refund_amount') required String refundAmount,

    /// Dinars: what left the shelf at layer cost, and what the return lost against it.
    @JsonKey(name: 'stock_value') @Default('0.00') String stockValue,
    @JsonKey(name: 'lost_value') @Default('0.00') String lostValue,

    /// The part of it on the fund's goods, and who took it; null when the return held none.
    @JsonKey(name: 'fund_lost_value') String? fundLostValue,
    @JsonKey(name: 'loss_borne_by_label') String? lossBorneByLabel,
    String? rate,
    required String reason,
    @JsonKey(name: 'returned_at') DateTime? returnedAt,
    @JsonKey(name: 'recorded_by_name') String? recordedByName,
    @JsonKey(name: 'is_reversed') @Default(false) bool isReversed,
    @JsonKey(name: 'reversal_reason') String? reversalReason,
    @Default(<PurchaseOrderReturnLine>[]) List<PurchaseOrderReturnLine> items,
  }) = _PurchaseOrderReturn;

  const PurchaseOrderReturn._();

  factory PurchaseOrderReturn.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderReturnFromJson(json);

  String get refundAmountLabel => groupedDecimal(refundAmount);
}

/// One line of a return: which shelf, how many, and its share of the money.
@freezed
abstract class PurchaseOrderReturnLine with _$PurchaseOrderReturnLine {
  const factory PurchaseOrderReturnLine({
    @JsonKey(name: 'purchase_order_item_id') required int purchaseOrderItemId,
    @JsonKey(name: 'stock_item_id') required int stockItemId,
    @JsonKey(name: 'stock_item_name') String? stockItemName,
    required String quantity,
    @JsonKey(name: 'refund_amount') required String refundAmount,
  }) = _PurchaseOrderReturnLine;

  factory PurchaseOrderReturnLine.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderReturnLineFromJson(json);
}

/// One line: a shelf, how much was ordered, and how much of it has turned up.
///
/// **A line names a stock item, not a product's size — and there is exactly one line per item.**
/// «كيس شحن سادة 25*35» and «كيس شحن مطبوع 25*35» are two catalogue rows and one pile of bags, so
/// buying "both" is buying one thing twice. The server now carries a unique index
/// (`purchase_order_items_one_line_per_item`) as well as the `distinct` rule that used to stand
/// alone, so a second line for the same shelf is refused rather than quietly stored — which is why
/// the form refuses to build one in the first place.
@freezed
abstract class PurchaseOrderItem with _$PurchaseOrderItem {
  const factory PurchaseOrderItem({
    required int id,
    @JsonKey(name: 'stock_item_id') required int stockItemId,

    /// The shelf itself, in the six fields the server flattens it into — **borrowed from the
    /// warehouse model rather than copied**, because a purchase-order line, an arrival line and a
    /// balance row all meet the identical shape, and three classes holding it would be three
    /// things to keep in step. It carries no `product_name` and no `image_url`, deliberately:
    /// two products draw on one pile.
    ///
    /// Nullable because it is `whenLoaded`, though every purchase order the API publishes carries
    /// it — `PurchaseOrderListQuery` and the show endpoint both eager-load `items.stockItem`. A
    /// missing key draws a fallback rather than failing the page.
    @JsonKey(name: 'stock_item') StockItemRef? stockItem,

    /// Strings, like every quantity in this app: `'10.000'` as the server stored it. Parsing
    /// one to show it is how a decimal quietly becomes `10.0`.
    @JsonKey(name: 'quantity_ordered') required String quantityOrdered,
    @JsonKey(name: 'quantity_received') required String quantityReceived,

    /// Computed by the server, never here — a client that subtracted would be a second opinion
    /// about arithmetic every screen reads as «is anything still coming».
    ///
    /// **Floored at zero.** A line the supplier overshipped owes nothing; what came over the
    /// order is [quantityOverReceived], not a negative remainder.
    @JsonKey(name: 'quantity_remaining') required String quantityRemaining,

    /// What arrived beyond what was ordered — `'0.000'` on the ordinary line.
    ///
    /// **Suppliers overship, and the goods are on the shelf either way.** A run of bags comes
    /// off the machine heavy and the whole lot turns up, so the receipt is booked in whole and
    /// the surplus is named here rather than refused at the door. Sent by the server like every
    /// other quantity on this line, and defaulted for a response older than the field.
    @JsonKey(name: 'quantity_over_received')
    @Default('0.000')
    String quantityOverReceived,

    /// What the vendor charged for this line, and that divided by the quantity.
    ///
    /// **[baseTotalCost] is the one that was typed**; the server derives [baseUnitCost] from it,
    /// never the other way around. Null only on a line written before cost tracking existed.
    /// **Zero is a real answer** — a free replacement from the vendor costs nothing and is not
    /// the same as nobody having said.
    @JsonKey(name: 'base_total_cost') String? baseTotalCost,
    @JsonKey(name: 'base_unit_cost') String? baseUnitCost,

    /// This line's share of the order's delivery, unloading and customs, worked out by the
    /// server in proportion to what the line is worth.
    @JsonKey(name: 'allocated_additional_cost') String? allocatedAdditionalCost,

    /// The landed cost — [baseTotalCost] plus [allocatedAdditionalCost].
    ///
    /// **This is what the goods actually cost us**, and what every screen leads with. Null on a
    /// line the allocator never ran over, where the base figures are all there is.
    @JsonKey(name: 'final_unit_cost') String? finalUnitCost,
    @JsonKey(name: 'final_total_cost') String? finalTotalCost,

    /// Null until received. The line's share of the costs typed on the receive screen, and the
    /// unit cost its stock actually entered at — over what **arrived**, so it can differ from
    /// [finalUnitCost] on a short or an over shipment.
    @JsonKey(name: 'arrival_additional_cost') String? arrivalAdditionalCost,
    @JsonKey(name: 'landed_unit_cost') String? landedUnitCost,

    /// Handed back to the vendor and not taken back since. `'0'` where the server sends none.
    @JsonKey(name: 'quantity_returned') @Default('0') String quantityReturned,

    /// What this line is counted in, snapshotted from the **stock item** when the line was
    /// written — `CreatePurchaseOrder` force-fills it from `stockItem->unit` and never trusts a
    /// unit sent by a client, so a request cannot post one the shelf disagrees with.
    ///
    /// Null on a line older than the column, and everything built from it then says nothing
    /// rather than guessing — see [PurchaseLineUnit].
    String? unit,
    @JsonKey(name: 'unit_label') String? unitLabel,
  }) = _PurchaseOrderItem;

  const PurchaseOrderItem._();

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderItemFromJson(json);

  /// «كيس شحن 25*35» — the server's own `display_name`, drawn as sent.
  ///
  /// **No product name, deliberately.** Two products draw on this line's shelf, so naming either
  /// of them would be picking one arbitrarily — and a buyer chasing a delivery would quote a
  /// product the vendor was never sold.
  String get title => stockItem?.displayName ?? 'مادة #$stockItemId';

  /// `S7` — the shelf's own code, in the space a product name and photograph used to occupy. The
  /// one part of a line safe to read down a phone line to a supplier.
  ///
  /// Null on a line that arrived without its item: nothing to print beats a code invented here.
  String? get itemCode => stockItem?.code;

  String get orderedLabel => groupedDecimal(quantityOrdered);

  String get receivedLabel => groupedDecimal(quantityReceived);

  String get remainingLabel => groupedDecimal(quantityRemaining);

  String get overReceivedLabel => groupedDecimal(quantityOverReceived);

  /// What this line's numbers are counted in, and the words built from it.
  PurchaseLineUnit get lineUnit => PurchaseLineUnit(unitLabel);

  /// «٥٠٠ كجم», or a bare «٥٠٠» on a line older than the unit column.
  String get orderedWithUnit => lineUnit.amount(orderedLabel);

  String get receivedWithUnit => lineUnit.amount(receivedLabel);

  String get remainingWithUnit => lineUnit.amount(remainingLabel);

  /// «٢٠٠ كجم» over the order.
  String get overReceivedWithUnit => lineUnit.amount(overReceivedLabel);

  /// «للكجم» — what a unit cost is *per*, as it reads after the amount.
  String get perUnitSuffix => lineUnit.per;

  /// «الكمية المطلوبة (كجم)».
  String get quantityFieldLabel => lineUnit.quantityField;

  bool get hasReceipts => (double.tryParse(quantityReceived) ?? 0) > 0;

  /// Whether any of this line has gone back to the vendor.
  bool get hasReturns => (double.tryParse(quantityReturned) ?? 0) > 0;

  /// «٢٠ كجم» — what went back, with the line's unit.
  String get returnedWithUnit =>
      lineUnit.amount(groupedDecimal(quantityReturned));

  bool get isOutstanding => (double.tryParse(quantityRemaining) ?? 0) > 0;

  /// Whether more of this line turned up than was ever ordered.
  ///
  /// **Not a failure**, and not drawn as one: the shipment was booked in and the extra is on the
  /// shelf. The screens say so in the informational tone rather than the red one.
  bool get isOverReceived => (double.tryParse(quantityOverReceived) ?? 0) > 0;

  /// Whether a cost was ever recorded against this line.
  ///
  /// **False only on a line older than cost tracking.** A cost of *zero* is a recorded answer —
  /// a free replacement from the vendor — so it renders as «0» rather than «غير مسجّلة».
  bool get hasCost => baseTotalCost != null;

  /// What one of these really cost, ready for a widget.
  ///
  /// **The landed figure when there is one, the base when there is not.** A line the allocator
  /// never ran over has no `final_unit_cost`, and its base cost is a true answer — printing it
  /// beats printing nothing on paperwork somebody is trying to check against a quote.
  String get unitCostLabel =>
      groupedDecimal(finalUnitCost ?? baseUnitCost ?? '0');

  /// What one of these entered the stock at, once received.
  String get landedCostLabel => groupedDecimal(landedUnitCost ?? '0');

  /// Whether the stock entered at something other than the planned unit cost — arrival costs
  /// came on top, or the shipment was short or over. **Equal is not worth a second line**: it is
  /// the price printed above it.
  bool get landedDiffersFromPlanned =>
      landedUnitCost != null &&
      double.tryParse(landedUnitCost!) !=
          double.tryParse(finalUnitCost ?? baseUnitCost ?? '');

  /// What the whole line really cost, on the same rule as [unitCostLabel].
  String get totalCostLabel =>
      groupedDecimal(finalTotalCost ?? baseTotalCost ?? '0');

  /// What the vendor invoiced for this line, before anything was spread onto it.
  String get baseTotalCostLabel => groupedDecimal(baseTotalCost ?? '0');

  /// This line's share of the order's additional costs.
  String get allocatedCostLabel =>
      groupedDecimal(allocatedAdditionalCost ?? '0');

  /// Whether any of the order's additional costs landed here.
  ///
  /// **Zero is not worth splitting out.** Most orders carry no delivery or customs at all, and
  /// «الأساسي ٧٥ د.ل + إضافي ٠ د.ل» on every line of every one of them is a sentence that says
  /// the price twice and explains nothing.
  bool get hasAllocatedCost =>
      (double.tryParse(allocatedAdditionalCost ?? '0') ?? 0) > 0;

  /// This line's share of the costs paid when the goods arrived.
  String get arrivalCostLabel => groupedDecimal(arrivalAdditionalCost ?? '0');

  /// Whether any of the arrival costs landed here — zero is not worth a row, as with
  /// [hasAllocatedCost].
  bool get hasArrivalCost =>
      (double.tryParse(arrivalAdditionalCost ?? '0') ?? 0) > 0;
}

/// What a purchase-order line is counted in, and every phrase this app builds out of it.
///
/// **A quantity on a buying screen without its unit is a number nobody can act on.** «٥٠٠»
/// against «لفة نايلون شفاف» is five hundred *kilograms* — that shelf is counted by weight — and
/// a buyer reading it as five hundred rolls orders about a tonne of the wrong thing. The server
/// sends `unit_label` on every line; this is what stops the screens dropping it.
///
/// **The unit is the shelf's, not the product's.** It used to be snapshotted from the product's
/// `stock_unit`, which two products sharing one pile could disagree about; that column is gone and
/// `stock_items.unit` replaced it. `pricing_unit` — what the *customer* is charged by — is a
/// different question and is deliberately not this.
///
/// **One place for the wording, and the Arabic is the reason.** Three surfaces print these — the
/// form's quantity box, the line on the order, the receiving sheet — and «لل» + «كجم» is
/// exactly the kind of join that comes out «لل كجم» on the third copy. It also keeps the
/// form and the saved line saying the same word: a form that asks in one unit and a screen that
/// reports the answer in another is the failure this exists to prevent.
///
/// The cost box is deliberately *not* here: it asks for the line's total, which is money and not
/// a quantity, so it names no unit at all.
///
/// A plain class rather than Freezed: it never crosses the wire and holds one nullable string.
@immutable
class PurchaseLineUnit {
  const PurchaseLineUnit(this.label);

  /// «كجم», «قطعة», or null on a line older than the unit column.
  final String? label;

  /// «٥٠٠ كجم», or a bare «٥٠٠» when there is no unit to name.
  ///
  /// **Bare, never guessed.** Falling back to «قطعة» is precisely how a weight comes to be read
  /// as a count, and it would be wrong silently.
  String amount(String value) => label == null ? value : '$value $label';

  /// «للكجم» — what a unit cost is *per*, as it reads after the amount. «للوحدة» when
  /// unknown: vague, but true of any unit.
  String get per => label == null ? 'للوحدة' : 'لل$label';

  /// «الكمية المطلوبة (كجم)».
  ///
  /// The unit in brackets rather than inside the sentence: it is a note about what the box
  /// expects, not part of what is being asked for.
  String get quantityField =>
      label == null ? 'الكمية المطلوبة' : 'الكمية المطلوبة ($label)';

  /// «الكمية التي وصلت (كجم)» — the box a storeman types a weighbridge figure into.
  String get receivedField =>
      label == null ? 'الكمية التي وصلت' : 'الكمية التي وصلت ($label)';

  @override
  bool operator ==(Object other) =>
      other is PurchaseLineUnit && other.label == label;

  @override
  int get hashCode => label.hashCode;
}

/// One deal financing a purchase order, as its own screen shows it.
///
/// **The percentage is not a second opinion about the money.** Both were written in the same
/// breath by the funding screen — the amounts are the percentages — and they are drawn side by
/// side so nobody has to take either on trust.
@freezed
abstract class PurchaseOrderFunding with _$PurchaseOrderFunding {
  const factory PurchaseOrderFunding({
    @JsonKey(name: 'deal_id') required int dealId,
    required String code,

    /// **الصندوقُ ليس شراكةً على هذا اللوري.** لا ممولين يُعدّون ولا نسبٌ جُمّدت — دفع الثمنَ
    /// كلَّه من خزينته — فبطاقتُه تقول ما اشتراه وتفتح لوحةَ الصندوق، لا صفحةَ صفقة.
    @JsonKey(name: 'is_fund') @Default(false) bool isFund,
    required String status,
    @JsonKey(name: 'status_label') required String statusLabel,

    /// The investors' share of *this* deal's profit — the company keeps the rest.
    @JsonKey(name: 'investor_profit_share_percent')
    required String investorProfitSharePercent,

    /// The order's lines this deal paid for. A deal that took the whole lorry names them all.
    @JsonKey(name: 'stock_item_ids') @Default(<int>[]) List<int> stockItemIds,

    @Default(<PurchaseOrderFunder>[]) List<PurchaseOrderFunder> investors,
  }) = _PurchaseOrderFunding;

  const PurchaseOrderFunding._();

  factory PurchaseOrderFunding.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderFundingFromJson(json);
}

/// One partner in a deal: what he put in, and the share of the investors' half it bought him.
@freezed
abstract class PurchaseOrderFunder with _$PurchaseOrderFunder {
  const factory PurchaseOrderFunder({
    @JsonKey(name: 'investor_id') required int investorId,
    required String name,
    @JsonKey(name: 'committed_amount') required String committedAmount,
    @JsonKey(name: 'share_percent') required String sharePercent,
  }) = _PurchaseOrderFunder;

  const PurchaseOrderFunder._();

  factory PurchaseOrderFunder.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderFunderFromJson(json);
}
