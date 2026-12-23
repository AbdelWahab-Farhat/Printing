// dartz exports an `Order` of its own (its ordering typeclass, which this app never
// uses). Hidden rather than prefixed, so the model keeps the name the domain calls it.
import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_counts.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/orders_sort.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/bundle_tag_sync.dart';
import 'package:dayaa/features/orders/usecases/get_order_counts.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:flutter/foundation.dart';

/// The orders screen's ViewModel.
///
/// The debounce, the out-of-order guard, appending pages and keeping the list when a page fails
/// all come from [PagedCubit]. What is left is what makes this list about orders: which queue it
/// is narrowed to.
class OrdersCubit extends PagedCubit<Order> with BundleTagSync {
  OrdersCubit({required GetOrders getOrders, required GetOrderCounts getCounts})
    : _getOrders = getOrders,
      _getCounts = getCounts;

  final GetOrders _getOrders;
  final GetOrderCounts _getCounts;

  /// The number beside each row of the status filter.
  ///
  /// A `ValueNotifier` rather than part of the state, and the reason is what the numbers are
  /// for: they describe the *unfiltered* set, so they do not change when the user picks a
  /// queue. Folding them into `PagedState` would mean every page emission carried them and
  /// every queue change threw them away and re-fetched — a second request per tap to redraw
  /// numbers that had not moved.
  ///
  /// They follow the **search** instead, which is the one filter that does change what there is
  /// to count.
  final counts = ValueNotifier<OrderCounts>(const OrderCounts.empty());

  /// The term the counts were last fetched for, so a queue tap does not refetch them.
  String? _countedFor;
  bool _hasCounted = false;

  /// Which status the list is showing, or null for «الكل».
  ///
  /// Read by the filter button, which sits inside the same `BlocBuilder` as the list — so what
  /// the sheet says is selected and what is on screen cannot disagree.
  ///
  /// **One status, not a group.** The filter used to offer queues that stood for several
  /// statuses at once, which made «أرِني ما ينتظر عند شركة التوصيل» unaskable.
  OrderStatus? status;

  /// Which payment states the list is narrowed to. Empty means every one of them.
  ///
  /// **A set, and a second axis beside [status].** «جاهزة وغير مدفوعة» is one question with two
  /// answers applied at once, so this narrows the same list rather than replacing the status.
  Set<PaymentStatus> paymentStatuses = const <PaymentStatus>{};

  /// Whether the list is narrowed to the rush jobs. Null is «كلاهما».
  ///
  /// **A third axis, crossing the other two.** «جاهزة ومستعجلة» is one question with three
  /// parts, so this narrows the same list rather than replacing the status — exactly as the
  /// payment states do.
  bool? isUrgent;

  /// Whether the list is narrowed to «طلبيات التعويض». Null is «كلاهما». A fourth axis,
  /// crossing the others as urgency does.
  bool? isCompensation;

  /// `normal` or `instant` — bookings or counter sales (INSTANT-ORDERS-PLAN.md §13). Null is
  /// both. A fifth axis, crossing the others.
  String? orderType;

  /// Which end of the queue the list starts at.
  ///
  /// **Not a filter, and it has its own button** — see [OrderSortButton]. It changes nothing
  /// about *which* orders are on screen, only where the list starts, so it is set on its own
  /// rather than through [showFilters]. It still has to ride along with every page `loadMore`
  /// asks for: page two of «الأقدم أولاً» fetched the other way is a page of orders the reader
  /// has already seen, appended under the ones they have.
  OrdersSort sort = OrdersSort.fallback;

  /// Whether the list is narrowed by anything at all — what fills the filter button.
  ///
  /// The sort is deliberately absent: it narrows nothing, and the button beside the filter's
  /// already says which way the list runs.
  bool get isFiltered =>
      status != null ||
      paymentStatuses.isNotEmpty ||
      isUrgent != null ||
      isCompensation != null ||
      orderType != null;

  @override
  Object identityOf(Order item) => item.id;

  @override
  Future<Either<Failure, Paginated<Order>>> fetchPage({String? search, required int page}) {
    // The status rides along with every page, including the ones `loadMore` asks for: page two
    // of «نواقص» must not arrive as page two of everything.
    return _getOrders(
      search: search,
      statuses: [?status?.wire],
      paymentStatuses: paymentStatuses.map((status) => status.wire).toList(growable: false),
      isUrgent: isUrgent,
      isCompensation: isCompensation,
      sort: sort,
      page: page,
      orderType: orderType,
    );
  }

  /// Loads the page and, when the search has moved, the numbers beside the filter.
  ///
  /// The two are not awaited together: the list is what the user is waiting for, and holding it
  /// back until a count arrives would make every search feel slower to serve a number that is
  /// decoration on the same screen.
  @override
  Future<void> load({String? search}) async {
    unawaited(_refreshCounts(search));

    return super.load(search: search);
  }

  Future<void> _refreshCounts(String? search) async {
    if (_hasCounted && _countedFor == search) return;

    _hasCounted = true;
    _countedFor = search;

    final result = await _getCounts(search: search);

    if (isClosed) return;

    // A failed count leaves the last numbers standing rather than blanking them: the list beside
    // it is the answer the user came for, and a missing number is a smaller lie than a zero.
    result.fold((_) {}, (fresh) => counts.value = fresh);
  }

  /// Closing twice is not an error.
  ///
  /// `Cubit.close()` is idempotent, and callers rely on it — `bloc_test` closes the cubit it
  /// built, and a `tearDown` that also closes it is the ordinary way these tests are written.
  /// `ValueNotifier.dispose()` is *not* idempotent and throws on the second call, so without
  /// this flag the notifier would take a safe operation and make it throw.
  bool _countsDisposed = false;

  @override
  Future<void> close() {
    if (!_countsDisposed) {
      _countsDisposed = true;
      counts.dispose();
    }

    return super.close();
  }

  /// Narrows the list to one status, or widens it back to «الكل» with null.
  ///
  /// The search term survives: somebody who typed a customer's name and then tapped «راجع مكتب»
  /// is asking a narrower question, not starting a new one.
  Future<void> showStatus(OrderStatus? next) async {
    if (next == status) return;

    status = next;
    await load(search: currentSearch);
  }

  /// Applies every narrowing axis at once — the status, the payment states and urgency.
  ///
  /// One call rather than three, because the sheet answers them together — and three calls
  /// would fetch the list three times for a single tap on «تطبيق», with two results thrown
  /// away. The sort is not here: it is one tap on a button of its own, see [showSort].
  Future<void> showFilters({
    required OrderStatus? status,
    required Set<PaymentStatus> paymentStatuses,
    required bool? isUrgent,
    bool? isCompensation,
    String? orderType,
  }) async {
    if (status == this.status &&
        setEquals(paymentStatuses, this.paymentStatuses) &&
        isUrgent == this.isUrgent &&
        isCompensation == this.isCompensation &&
        orderType == this.orderType) {
      return;
    }

    this.status = status;
    this.paymentStatuses = paymentStatuses;
    this.isUrgent = isUrgent;
    this.isCompensation = isCompensation;
    this.orderType = orderType;

    await load(search: currentSearch);
  }

  /// Turns the list round.
  ///
  /// Everything else survives it — the search, the status, the payment states, the urgency:
  /// somebody asking «أرِني الجاهزة، الأقدم أولاً» is asking one question in two taps, not
  /// starting again.
  Future<void> showSort(OrdersSort next) async {
    if (next == sort) return;

    sort = next;
    await load(search: currentSearch);
  }

  /// Whether an order matches the three narrowing axes on screen — the status, the payment
  /// states and urgency.
  ///
  /// **Split out of [belongs] so الأرشيف can share it and still disagree about one thing.** The
  /// archive asks these same three questions of the same rows; what it answers differently is
  /// which side of the soft-delete line an order has to be on. Written once here, a fourth axis
  /// added tomorrow reaches both lists — which is exactly what a second copy would not do.
  @protected
  bool matchesFilters(Order item) =>
      (status == null || item.status == status) &&
      (paymentStatuses.isEmpty || paymentStatuses.contains(item.paymentStatus)) &&
      // The third axis, and it moves for the same reason: an order that has just been marked
      // urgent belongs in «المستعجلة فقط», and one that has just been calmed down leaves it.
      // The *sort* is deliberately not consulted — a patched row keeps its place rather than
      // jumping the queue, because nothing about it moved except the flag.
      (isUrgent == null || item.isUrgent == isUrgent) &&
      // The fourth axis: an order switched to or from «تعويض» joins or leaves the narrowed list.
      (isCompensation == null || item.isCompensation == isCompensation) &&
      (orderType == null || item.orderType == orderType);

  /// Whether an order still belongs under the filters on screen.
  ///
  /// Every axis, for the same reason: an order that has just been paid off while «غير مدفوعة»
  /// is selected should leave that list, exactly as one marked delivered leaves «جاهزة».
  /// [PagedCubit.replace] drops the row when this says no.
  ///
  /// **And an archived order leaves it too.** Deleting one on its detail screen hands the
  /// trashed row straight back here, and this is the line that takes it off الطلبيات — with no
  /// request, because the list already holds the answer. [ArchivedOrdersCubit] is this same
  /// class with that one comparison turned round.
  @override
  bool belongs(Order item) => matchesFilters(item) && !item.isArchived;

  /// Replaces one row in place, without a round trip — and re-reads the numbers beside the
  /// filter, which are the one thing on this screen a status change makes stale everywhere at
  /// once.
  ///
  /// **Only when the row actually moved.** A patch that matched nothing — an order from a page
  /// this screen has not loaded — leaves the counts describing exactly what they described
  /// before, and asking for them again would be the request this whole arrangement removes.
  @override
  bool replace(Order updated) {
    if (!super.replace(updated)) return false;

    _recount();

    return true;
  }

  /// The numbers move with a change to several rows for the same reason they do in [replace].
  @override
  bool patchAll(Order Function(Order item) change) {
    if (!super.patchAll(change)) return false;

    _recount();

    return true;
  }

  void _recount() {
    _hasCounted = false;
    unawaited(_refreshCounts(currentSearch));
  }
}

/// The state this screen switches on.
typedef OrdersState = PagedState<Order>;
typedef OrdersInitial = PagedInitial<Order>;
typedef OrdersLoading = PagedLoading<Order>;
typedef OrdersLoaded = PagedLoaded<Order>;
typedef OrdersFailure = PagedFailure<Order>;
