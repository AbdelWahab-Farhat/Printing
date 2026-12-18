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

  /// Entries not yet finished: what a close leaves behind and a roll-over looks at.
  Iterable<PrintScheduleEntry> get incompleteEntries => entries.where((entry) => !entry.completed);

  /// Incomplete entries a roll-over carries: their order is still on the press road.
  int get carriedCount => incompleteEntries.where(_onPressRoad).length;

  /// Incomplete entries a roll-over leaves in the closed schedule: their order left the road.
  int get leftBehindCount => incompleteEntries.where((entry) => !_onPressRoad(entry)).length;

  static bool _onPressRoad(PrintScheduleEntry entry) =>
      entry.status == OrderStatus.readyToPrint || entry.status == OrderStatus.printing;
}

/// The two progress figures — orders and bags — with the kilos beside them.
///
/// The server computes them (live while active, frozen at close), floors the percentages and
/// sends decimals as strings, so nothing is recomputed here.
@freezed
abstract class PrintScheduleFigures with _$PrintScheduleFigures {
  const factory PrintScheduleFigures({
    @JsonKey(name: 'orders_total') required int ordersTotal,
    @JsonKey(name: 'orders_completed') required int ordersCompleted,
    @JsonKey(name: 'orders_remaining') required int ordersRemaining,
    @JsonKey(name: 'orders_percent') required int ordersPercent,
    @JsonKey(name: 'bags_total') required String bagsTotal,
    @JsonKey(name: 'bags_printed') required String bagsPrinted,
    @JsonKey(name: 'bags_remaining') required String bagsRemaining,
    @JsonKey(name: 'bags_percent') required int bagsPercent,
    @JsonKey(name: 'kilos_total') required String kilosTotal,
    @JsonKey(name: 'kilos_printed') required String kilosPrinted,
    @JsonKey(name: 'carried_over') @Default(0) int carriedOver,
  }) = _PrintScheduleFigures;

  factory PrintScheduleFigures.fromJson(Map<String, dynamic> json) =>
      _$PrintScheduleFiguresFromJson(json);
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
    @Default('0.000') String bags,
    @Default('0.000') String kilos,
    @JsonKey(name: 'carried_in') @Default(false) bool carriedIn,
    @JsonKey(name: 'carried_over') @Default(false) bool carriedOver,
    Order? order,
  }) = _PrintScheduleEntry;

  factory PrintScheduleEntry.fromJson(Map<String, dynamic> json) =>
      _$PrintScheduleEntryFromJson(json);
}
