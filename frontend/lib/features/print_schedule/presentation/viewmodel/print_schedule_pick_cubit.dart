import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter/foundation.dart';

/// Where the pick page was opened from, which decides what it lists.
///
/// [readyToPrint] is the "Ready to print" list; [schedule] is "Add orders" inside the schedule,
/// which may also take orders that are already on the press.
enum PickSource {
  readyToPrint([OrderStatus.readyToPrint]),
  schedule([OrderStatus.readyToPrint, OrderStatus.printing]);

  const PickSource(this.statuses);

  final List<OrderStatus> statuses;
}

/// What the bar's buttons do with the selection.
enum PickAction { create, add, rollOver }

/// The ticked orders and the active schedule they are about to join.
///
/// [bags] and [kilos] are the sums of the ticked orders' `print_bags` and `print_kilos`, which
/// the server works out by the printed-line rule; the app never derives them from the lines.
@immutable
class PickSelection {
  const PickSelection({
    this.selected = const <int>{},
    this.bags = '0.000',
    this.kilos = '0.000',
    this.active,
    this.activeKnown = false,
    this.activeFailure,
    this.submitting = false,
  });

  final Set<int> selected;

  /// Total bags and kilos of the ticked orders, decimal strings.
  final String bags;
  final String kilos;

  /// The schedule writes go to, null when there is none or it has not been read yet.
  final PrintSchedule? active;

  /// False until the active read answered: until then the bar cannot say which buttons apply.
  final bool activeKnown;

  /// Why the last read of the active schedule failed, null when it did not. The bar shows it
  /// with a retry, since without the active schedule it cannot say which buttons apply.
  final Failure? activeFailure;

  final bool submitting;

  int get count => selected.length;

  /// Incomplete entries a roll-over carries: still on the press road.
  int get carriedCount => _incomplete.where(_isCarried).length;

  /// Incomplete entries a roll-over leaves behind: they left the press road.
  int get leftBehindCount => _incomplete.where((entry) => !_isCarried(entry)).length;

  Iterable<PrintScheduleEntry> get _incomplete =>
      active?.entries.where((entry) => !entry.completed) ?? const <PrintScheduleEntry>[];

  static bool _isCarried(PrintScheduleEntry entry) =>
      entry.status == OrderStatus.readyToPrint || entry.status == OrderStatus.printing;

  PickSelection copyWith({
    Set<int>? selected,
    String? bags,
    String? kilos,
    PrintSchedule? active,
    bool clearActive = false,
    bool? activeKnown,
    Failure? activeFailure,
    bool clearActiveFailure = false,
    bool? submitting,
  }) => PickSelection(
    selected: selected ?? this.selected,
    bags: bags ?? this.bags,
    kilos: kilos ?? this.kilos,
    active: clearActive ? null : (active ?? this.active),
    activeKnown: activeKnown ?? this.activeKnown,
    activeFailure: clearActiveFailure ? null : (activeFailure ?? this.activeFailure),
    submitting: submitting ?? this.submitting,
  );
}

/// The candidates list with a selection on top, and the three writes that use it.
///
/// **Extends [PagedCubit] and keeps the selection beside it** in [selection]: the paging state
/// is the list's, and a tick must not rebuild or reload it. The active schedule is held here
/// because every write needs its id and `version`, and because it decides which buttons the
/// bar shows.
class PrintSchedulePickCubit extends PagedCubit<Order> {
  PrintSchedulePickCubit({
    required this.source,
    required GetPrintScheduleCandidates getCandidates,
    required GetActivePrintSchedule getActive,
    required CreatePrintSchedule create,
    required AddOrdersToPrintSchedule add,
    required RollOverPrintSchedule rollOver,
  }) : _getCandidates = getCandidates,
       _getActive = getActive,
       _create = create,
       _add = add,
       _rollOver = rollOver;

  final PickSource source;
  final GetPrintScheduleCandidates _getCandidates;
  final GetActivePrintSchedule _getActive;
  final CreatePrintSchedule _create;
  final AddOrdersToPrintSchedule _add;
  final RollOverPrintSchedule _rollOver;

  final ValueNotifier<PickSelection> selection = ValueNotifier(const PickSelection());

  /// Selection order is kept: the server appends the orders in the order given, so what was
  /// ticked first is printed first.
  final Map<int, Order> _picked = {};

  @override
  Object identityOf(Order item) => item.id;

  @override
  Future<Either<Failure, Paginated<Order>>> fetchPage({String? search, required int page}) =>
      _getCandidates(statuses: source.statuses, search: search, page: page);

  /// Loads the list and the active schedule side by side.
  Future<void> start() async {
    await Future.wait([load(), loadActive()]);
  }

  /// Pull to refresh and the retry both land here: the list and the active schedule are read
  /// together, because a stale active schedule is what makes the bar offer the wrong button.
  Future<void> reload() async {
    await Future.wait([refresh(), loadActive()]);
  }

  /// Reads the active schedule. A failed read keeps what was known and records why, so the bar
  /// can say so and offer a retry rather than sit silent.
  Future<void> loadActive() async {
    final result = await _getActive();
    if (isClosed) return;

    result.fold(
      (failure) => selection.value = selection.value.copyWith(activeFailure: failure),
      (active) => selection.value = selection.value.copyWith(
        active: active,
        clearActive: active == null,
        activeKnown: true,
        clearActiveFailure: true,
      ),
    );
  }

  void toggle(Order order) {
    if (_picked.remove(order.id) == null) _picked[order.id] = order;

    var bags = BigInt.zero;
    var kilos = BigInt.zero;
    for (final picked in _picked.values) {
      bags += thousandths(picked.printBags ?? '0');
      kilos += thousandths(picked.printKilos ?? '0');
    }

    selection.value = selection.value.copyWith(
      selected: {..._picked.keys},
      bags: fromThousandths(bags),
      kilos: fromThousandths(kilos),
    );
  }

  /// Sends the selection and answers what the server answered. The caller leaves the screen only
  /// on a `Right`; on a `Left` the selection stays, so one retry costs nothing.
  Future<Either<Failure, PrintSchedule>> submit(PickAction action) async {
    final current = selection.value;
    final active = current.active;

    if (current.submitting || _picked.isEmpty) {
      return const Left(Failure.unexpected(message: 'حدّد طلبية واحدة على الأقل'));
    }
    if (action != PickAction.create && active == null) {
      return const Left(Failure.unexpected(message: 'لا يوجد جدول نشط'));
    }

    selection.value = current.copyWith(submitting: true);
    final ids = [..._picked.keys];

    final result = switch (action) {
      PickAction.create => await _create(ids),
      PickAction.add => await _add(active!.id, active.version, ids),
      PickAction.rollOver => await _rollOver(active!.id, active.version, ids),
    };

    if (isClosed) return result;
    selection.value = selection.value.copyWith(submitting: false);

    // Any refusal may mean the schedule is not what this page thinks: another admin created
    // or closed it, or it moved on (409). Read it again so the next try is made against what
    // the server holds, and the bar offers the button that now applies.
    if (result.isLeft()) await loadActive();

    return result;
  }

  @override
  Future<void> close() {
    selection.dispose();

    return super.close();
  }
}
