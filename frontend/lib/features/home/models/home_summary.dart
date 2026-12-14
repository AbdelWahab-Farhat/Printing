import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_summary.freezed.dart';
part 'home_summary.g.dart';

/// The numbers the home screen opens on.
///
/// One object rather than four counts and a list passed around separately: they are read
/// together, they go stale together, and a screen showing yesterday's order count beside
/// today's customer count is worse than showing neither.
@freezed
abstract class HomeSummary with _$HomeSummary {
  const factory HomeSummary({
    @JsonKey(name: 'total_orders') required int totalOrders,
    @JsonKey(name: 'customers_count') required int customersCount,
    @JsonKey(name: 'daily_orders') required int dailyOrders,
    @JsonKey(name: 'monthly_orders') required int monthlyOrders,

    /// How the work in progress is split up.
    ///
    /// A list, not a field per status, because the set of statuses is the business's to change:
    /// adding "بانتظار الطباعة" should be a row from the server, not a release of the app.
    @Default(<OrderStatusCount>[]) List<OrderStatusCount> statuses,

    /// The board's sections, in reading order. Each status names its own in
    /// [OrderStatusCount.group]. Empty on an API that predates them; the board then draws every
    /// status under one heading rather than hiding any.
    @JsonKey(name: 'status_groups') @Default(<StatusGroup>[]) List<StatusGroup> statusGroups,

    /// Where the money stands, one row per payment state.
    ///
    /// **A second axis beside [statuses], not a slice of it.** An order can be finished and
    /// unpaid, or paid before it is printed, so «كم طلبية لم تُدفع» is unanswerable from the
    /// counts above — which is why it arrives as its own list rather than as another status.
    ///
    /// Defaulted, so a build of the API that predates payments still parses.
    @Default(<OrderStatusCount>[]) List<OrderStatusCount> payments,

    /// «بانتظار رسالة الجاهزية» — how many orders are made and waiting for somebody to tell
    /// their customer so.
    ///
    /// **Null is «هذا ليس عملك», not zero.** The server omits the key entirely for a reader
    /// without `orders.ready_message`, so the box is not drawn at all rather than drawn empty in
    /// a job that belongs to one person. Null again on a build of the API that predates it.
    ///
    /// One number and its Arabic, not a list: it is a single queue, and the label travels with
    /// it because the screen it opens is titled with the box's own word.
    @JsonKey(name: 'ready_message') ReadyMessageQueue? readyMessage,

    /// «طلبيات راجعة بانتظار التواصل» — orders in a return whose customer nobody has asked yet.
    /// Same grant and same «null is not your job» as [readyMessage].
    @JsonKey(name: 'return_message') ReadyMessageQueue? returnMessage,

    /// «طلبيات بها نواقص» — open orders with goods still missing, each counted once. Null for a
    /// reader who cannot open the orders list, like the two queues above.
    ReadyMessageQueue? shortage,

    /// The branch counter's board — «طلب فوري» and its counters (INSTANT-ORDERS-PLAN.md §11).
    /// Null for a reader without `instant_orders.view`, and on an API that predates it.
    InstantBoard? instant,
  }) = _HomeSummary;

  const HomeSummary._();

  factory HomeSummary.fromJson(Map<String, dynamic> json) => _$HomeSummaryFromJson(json);

  /// Nothing has happened yet — a brand-new shop, not a failure to load.
  bool get isEmpty => totalOrders == 0 && customersCount == 0;
}

/// The orders waiting for somebody to tell their customer they are ready.
///
/// Its own object rather than a bare `int`, so the Arabic arrives with the number exactly as it
/// does on every other card of this screen — this app holds no table of its own words.
@freezed
abstract class ReadyMessageQueue with _$ReadyMessageQueue {
  const factory ReadyMessageQueue({
    required int count,
    required String label,
  }) = _ReadyMessageQueue;

  factory ReadyMessageQueue.fromJson(Map<String, dynamic> json) =>
      _$ReadyMessageQueueFromJson(json);
}

/// The counter's board: whether the employee may sell, where, and what is waiting.
///
/// **Hiding a counter never hides an order** — the search still finds every one (§11).
@freezed
abstract class InstantBoard with _$InstantBoard {
  const factory InstantBoard({
    @JsonKey(name: 'can_create') @Default(false) bool canCreate,

    /// The active branches this employee may sell from. Empty draws «طلب فوري» disabled.
    @Default(<BranchRef>[]) List<BranchRef> branches,

    /// جديدة، تم الاستلام، إلغاء تام، تم التسوية — the instant orders by status.
    @Default(<OrderStatusCount>[]) List<OrderStatusCount> statuses,

    /// Instant orders still «جديدة» past [lateAfterHours].
    @JsonKey(name: 'late_count') @Default(0) int lateCount,
    @JsonKey(name: 'late_after_hours') @Default(24) int lateAfterHours,

    /// «استلام مكتب» orders waiting at the employee's own branches.
    @JsonKey(name: 'pickup_count') @Default(0) int pickupCount,

    /// What may be sold at the counter, with each size's list price — the «البيع الفوري» card.
    /// Empty for a reader who may not sell.
    @Default(<InstantProduct>[]) List<InstantProduct> products,
  }) = _InstantBoard;

  const InstantBoard._();

  factory InstantBoard.fromJson(Map<String, dynamic> json) => _$InstantBoardFromJson(json);

  /// Whether the «طلب فوري» button can be pressed at all.
  bool get canSell => canCreate && branches.isNotEmpty;
}

/// A product the counter may sell, as the home card lists it.
@freezed
abstract class InstantProduct with _$InstantProduct {
  const factory InstantProduct({
    required int id,
    required String name,

    /// «كجم» or «قطعة» — the unit every price of this product is per.
    @JsonKey(name: 'unit_label') @Default('') String unitLabel,
    @Default(<InstantProductVariant>[]) List<InstantProductVariant> variants,
  }) = _InstantProduct;

  factory InstantProduct.fromJson(Map<String, dynamic> json) => _$InstantProductFromJson(json);
}

/// One size of an [InstantProduct] and its list price.
@freezed
abstract class InstantProductVariant with _$InstantProductVariant {
  const factory InstantProductVariant({
    required int id,
    required String label,
    @JsonKey(name: 'width_cm') int? widthCm,
    @JsonKey(name: 'height_cm') int? heightCm,

    /// The price at the smallest quantity, as the server's decimal string. Null while the size
    /// has no price yet.
    @JsonKey(name: 'unit_price') String? unitPrice,
  }) = _InstantProductVariant;

  factory InstantProductVariant.fromJson(Map<String, dynamic> json) =>
      _$InstantProductVariantFromJson(json);
}

/// One section of the status board: its key and its Arabic.
@freezed
abstract class StatusGroup with _$StatusGroup {
  const factory StatusGroup({required String key, required String label}) = _StatusGroup;

  factory StatusGroup.fromJson(Map<String, dynamic> json) => _$StatusGroupFromJson(json);
}

/// A branch by id and name.
@freezed
abstract class BranchRef with _$BranchRef {
  const factory BranchRef({required int id, required String name}) = _BranchRef;

  factory BranchRef.fromJson(Map<String, dynamic> json) => _$BranchRefFromJson(json);
}

/// One status and how many orders sit in it.
@freezed
abstract class OrderStatusCount with _$OrderStatusCount {
  const factory OrderStatusCount({
    /// The machine name to switch on once these become our own statuses — `pending`,
    /// `rejected`. Kept apart from [label] so the UI never compares against Arabic text.
    required String status,

    /// The Arabic label to show, sent by the server so the app holds no translation table.
    required String label,

    required int count,

    /// The key of the [StatusGroup] this status is drawn under. Null on the payment and instant
    /// lists, which have no sections, and on an API that predates them.
    String? group,
  }) = _OrderStatusCount;

  factory OrderStatusCount.fromJson(Map<String, dynamic> json) => _$OrderStatusCountFromJson(json);
}
