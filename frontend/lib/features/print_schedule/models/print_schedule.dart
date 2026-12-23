import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'print_schedule.freezed.dart';
part 'print_schedule.g.dart';

/// Whether a schedule is still the one being worked or a record of a past one.
enum PrintScheduleStatus {
  @JsonValue('active')
  active,
  @JsonValue('closed')
  closed,
}

/// The two lists the schedule screen splits its entries into.
///
/// A way to show the entries, never a status of the order: only [PrintScheduleEntry.completed],
/// which the server decides, says which list an entry is in.
enum PrintScheduleTab { inProgress, done }

/// `28.6` → `28.6%`, `67.0` → `67%`: the decimal is shown only when there is one.
String percentLabel(double value) {
  final whole = value.truncateToDouble() == value;

  return '${whole ? value.toStringAsFixed(0) : value.toStringAsFixed(1)}%';
}

/// One print schedule ("Print schedule"): the ordered list the press works down.
///
/// [version] is what every write sends back; a stale one is refused with a 409 and the screen
/// reloads. [entries] is empty on a list row and filled on the detail.
@freezed
abstract class PrintSchedule with _$PrintSchedule {
  const factory PrintSchedule({
    required int id,
    required int number,
    @JsonKey(unknownEnumValue: PrintScheduleStatus.closed) required PrintScheduleStatus status,
    required int version,
    @JsonKey(name: 'opened_at') DateTime? openedAt,
    @JsonKey(name: 'opened_by') OrderActor? openedBy,
    @JsonKey(name: 'closed_at') DateTime? closedAt,
    @JsonKey(name: 'closed_by') OrderActor? closedBy,
    required PrintScheduleFigures figures,
    @Default(<PrintScheduleEntry>[]) List<PrintScheduleEntry> entries,
  }) = _PrintSchedule;

  const PrintSchedule._();

  factory PrintSchedule.fromJson(Map<String, dynamic> json) => _$PrintScheduleFromJson(json);

  /// The number as it is said out loud: `024`.
  String get displayNumber => number.toString().padLeft(3, '0');

  bool get isActive => status == PrintScheduleStatus.active;

  /// The entries of [tab], in their saved order. Every entry is in exactly one tab.
  List<PrintScheduleEntry> entriesOf(PrintScheduleTab tab) => [
    for (final entry in entries)
      if (entry.completed == (tab == PrintScheduleTab.done)) entry,
  ];

  /// Entries not yet finished: what a close leaves behind and a roll-over looks at.
  Iterable<PrintScheduleEntry> get incompleteEntries => entries.where((entry) => !entry.completed);

  /// Incomplete entries a roll-over carries: their order is still on the press road.
  int get carriedCount => incompleteEntries.where(_onPressRoad).length;

  /// Incomplete entries a roll-over leaves in the closed schedule: their order left the road.
  List<PrintScheduleEntry> get leftBehindEntries =>
      incompleteEntries.where((entry) => !_onPressRoad(entry)).toList(growable: false);

  /// An archived order keeps its last status, so the status alone would count it as carried.
  static bool _onPressRoad(PrintScheduleEntry entry) =>
      !entry.archived &&
      (entry.status == OrderStatus.readyToPrint || entry.status == OrderStatus.printing);
}

/// The two progress figures — orders and bags — with the kilos beside them.
///
/// The server computes them (live while active, frozen at close), rounds the percentages to one
/// decimal and sends quantities as strings, so nothing is recomputed here.
@freezed
abstract class PrintScheduleFigures with _$PrintScheduleFigures {
  const factory PrintScheduleFigures({
    @JsonKey(name: 'orders_total') required int ordersTotal,
    @JsonKey(name: 'orders_completed') required int ordersCompleted,
    @JsonKey(name: 'orders_remaining') required int ordersRemaining,
    @JsonKey(name: 'orders_percent') required double ordersPercent,
    @JsonKey(name: 'bags_total') required String bagsTotal,
    @JsonKey(name: 'bags_printed') required String bagsPrinted,
    @JsonKey(name: 'bags_remaining') required String bagsRemaining,
    @JsonKey(name: 'bags_percent') required double bagsPercent,
    @JsonKey(name: 'kilos_total') required String kilosTotal,
    @JsonKey(name: 'kilos_printed') required String kilosPrinted,
    @JsonKey(name: 'carried_over') @Default(0) int carriedOver,
  }) = _PrintScheduleFigures;

  const PrintScheduleFigures._();

  factory PrintScheduleFigures.fromJson(Map<String, dynamic> json) =>
      _$PrintScheduleFiguresFromJson(json);

  String get kilosRemaining => subtractDecimals(kilosTotal, kilosPrinted);
}

/// One order's place in a schedule.
///
/// [order] is the full card and is sent only for an active schedule, and only to a reader who
/// also has `orders.view`; a closed one is a record and carries just what was true at close, so
/// the order-derived fields can be null too (an order archived out from under it).
@freezed
abstract class PrintScheduleEntry with _$PrintScheduleEntry {
  const factory PrintScheduleEntry({
    required int id,
    required int position,
    @JsonKey(name: 'order_id') required int orderId,
    @JsonKey(name: 'order_code') String? orderCode,
    @JsonKey(name: 'customer_code') String? customerCode,
    @JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus? status,
    @Default(false) bool completed,

    /// The order was deleted. It keeps its last status, which is why this is sent beside it.
    @Default(false) bool archived,
    @Default('0.000') String bags,
    @Default('0.000') String kilos,
    @JsonKey(name: 'carried_in') @Default(false) bool carriedIn,
    @JsonKey(name: 'carried_over') @Default(false) bool carriedOver,
    Order? order,
  }) = _PrintScheduleEntry;

  factory PrintScheduleEntry.fromJson(Map<String, dynamic> json) =>
      _$PrintScheduleEntryFromJson(json);
}
