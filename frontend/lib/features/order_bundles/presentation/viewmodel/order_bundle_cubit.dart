import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/carrier/models/nawris_parcel.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/ship_together.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_bundle_cubit.freezed.dart';
part 'order_bundle_state.dart';

/// One bundle: its orders, its totals, and the moves made on it.
///
/// **A refused write keeps the bundle.** Every action first marks the loaded bundle `busy`, then
/// either shows what the server answered or puts the refusal in `actionFailure` beside the same
/// bundle — the page says it in a snackbar and the screen underneath is untouched.
///
/// Registered as a factory with the bundle's id as `param1`, so each screen gets its own.
class OrderBundleCubit extends Cubit<OrderBundleState> {
  OrderBundleCubit({
    required int bundleId,
    required GetOrderBundle getBundle,
    required AttachOrdersToBundle attachOrders,
    required DetachOrderFromBundle detachOrder,
    required UpdateOrderBundleNotes updateNotes,
    required DeleteOrderBundle deleteBundle,
    required LodgeOrdersTogether lodgeTogether,
    required GetOrders getOrders,
  }) : _bundleId = bundleId,
       _getBundle = getBundle,
       _attachOrders = attachOrders,
       _detachOrder = detachOrder,
       _updateNotes = updateNotes,
       _deleteBundle = deleteBundle,
       _lodgeTogether = lodgeTogether,
       _getOrders = getOrders,
       super(const OrderBundleState.loading());

  final int _bundleId;
  final GetOrderBundle _getBundle;
  final AttachOrdersToBundle _attachOrders;
  final DetachOrderFromBundle _detachOrder;
  final UpdateOrderBundleNotes _updateNotes;
  final DeleteOrderBundle _deleteBundle;
  final LodgeOrdersTogether _lodgeTogether;
  final GetOrders _getOrders;

  /// The orders list's own maximum `per_page`.
  static const int _candidatesPerPage = 100;

  /// Reads the bundle. Over a bundle already on screen it refreshes in place: a refused read
  /// then lands in `actionFailure`, so the page is not replaced by an error. The bundle counts as
  /// `outdated` from the asking until an answer lands.
  Future<void> load() async {
    if (isClosed) return;

    final current = state;
    // The first read starts from `loading` already, so there is nothing to announce.
    if (current is OrderBundleLoaded) {
      emit(current.copyWith(outdated: true));
    } else if (current is! OrderBundleLoading) {
      emit(const OrderBundleState.loading());
    }

    final result = await _getBundle(_bundleId);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        current is OrderBundleLoaded
            ? _refused(current, failure)
            : OrderBundleState.failure(failure),
      ),
      (bundle) => emit(_shown(bundle)),
    );
  }

  /// Opens or folds one order's card. Allowed while a move is under way: it changes nothing on
  /// the server.
  void toggleOrder(int orderId) {
    final current = state;
    if (current is! OrderBundleLoaded) return;

    final unfolded = {...current.unfolded};
    if (!unfolded.remove(orderId)) unfolded.add(orderId);

    emit(current.copyWith(unfolded: unfolded));
  }

  /// [bundle] as just read, with the cards that are open **now**, not those open when the request
  /// left, minus any order it no longer holds.
  OrderBundleState _shown(OrderBundle bundle) {
    final latest = state;
    final held = {for (final order in bundle.orders) order.id};

    return OrderBundleState.loaded(
      bundle: bundle,
      unfolded: latest is OrderBundleLoaded ? latest.unfolded.intersection(held) : const {},
    );
  }

  /// What is on screen, with the refusal over it. [before] stands in only if the screen has since
  /// stopped showing a bundle.
  OrderBundleState _refused(OrderBundleLoaded before, Failure failure) {
    final latest = state;

    return (latest is OrderBundleLoaded ? latest : before).copyWith(
      busy: false,
      actionFailure: failure,
    );
  }

  /// Attaches [orderIds]. **Answers the orders the server wants a yes for** when joining would
  /// move them from «استلام مكتب» to «إعادة إرسال» (ORDER-BUNDLES-DESIGN.md §11): nothing was
  /// written, no failure is shown, and the page asks and calls again with [confirmBundleResend].
  Future<List<String>?> attach(List<int> orderIds, {bool confirmBundleResend = false}) async {
    List<String>? question;

    await _act(
      (bundle) async {
        final result = await _attachOrders(
          _bundleId,
          orderIds,
          confirmBundleResend: confirmBundleResend,
        );
        question = result.fold(bundleResendCodesOf, (_) => null);

        // The question is not a failure to show: the bundle answer stands as it was.
        return question == null ? result : Right<Failure, OrderBundle>(bundle);
      },
      (_, answer) => answer,
    );

    return question;
  }

  Future<void> detach(int orderId) =>
      _act((bundle) => _detachOrder(_bundleId, orderId), (_, answer) => answer);

  /// The notes answer carries no orders, so they are kept from what is on screen.
  Future<void> updateNotes(String? notes) => _act(
    (bundle) => _updateNotes(_bundleId, notes),
    (current, answer) => current.copyWith(notes: answer.notes),
  );

  Future<void> delete() async {
    final current = state;
    if (current is! OrderBundleLoaded) return;

    emit(current.copyWith(busy: true, actionFailure: null));
    final result = await _deleteBundle(_bundleId);
    if (isClosed) return;

    result.fold(
      (failure) => emit(_refused(current, failure)),
      (_) => emit(const OrderBundleState.deleted()),
    );
  }

  /// Sends the orders [shipTogetherPlan] says can go as one parcel, then re-reads the bundle.
  ///
  /// Moves no status — the orders stay «جاهزة» until the carrier reports the courier has the
  /// parcel — so the re-read is for the parcel code on each card. Answers the parcel, or null
  /// when the server refused (the refusal is in `actionFailure`).
  Future<NawrisParcel?> shipTogether() async {
    final current = state;
    if (current is! OrderBundleLoaded) return null;

    final plan = shipTogetherPlan(current.bundle.orders);
    if (!plan.canShip) return null;

    emit(current.copyWith(busy: true, actionFailure: null));
    final result = await _lodgeTogether(plan.ready.map((o) => o.id).toList(growable: false));

    NawrisParcel? parcel;
    Failure? refusal;
    result.fold((failure) => refusal = failure, (sent) => parcel = sent);

    if (refusal case final refusal?) {
      if (!isClosed) emit(_refused(current, refusal));
      return null;
    }

    await load();
    return parcel;
  }

  /// This customer's orders that can still join: in no bundle, not finished, not archived and
  /// not instant sales. Reads every page, because the sheet that shows them has no paging.
  ///
  /// The server is asked for open, normal orders only, in pages of [_candidatesPerPage] (the
  /// list endpoint's ceiling), so a customer's long history is not read just to be thrown away.
  /// The same rule is still applied here, for what the filters cannot say (bundle, archive).
  Future<Either<Failure, List<Order>>> attachCandidates() async {
    final current = state;
    if (current is! OrderBundleLoaded) return const Right(<Order>[]);

    final open = OrderStatus.inProgress.map((status) => status.wire).toList(growable: false);
    final candidates = <Order>[];
    var page = 1;
    while (true) {
      final result = await _getOrders(
        customerId: current.bundle.customerId,
        statuses: open,
        orderType: 'normal',
        page: page,
        perPage: _candidatesPerPage,
      );

      Failure? refusal;
      var more = false;
      result.fold((failure) => refusal = failure, (paged) {
        more = paged.meta.hasMore;
        candidates.addAll(
          paged.items.where(
            (o) => o.bundle == null && !o.isClosed && !o.isArchived && !o.isInstant,
          ),
        );
      });

      if (refusal != null) return Left(refusal!);
      if (!more) return Right(candidates);
      page += 1;
    }
  }

  Future<void> _act(
    Future<Either<Failure, OrderBundle>> Function(OrderBundle bundle) call,
    OrderBundle Function(OrderBundle current, OrderBundle answer) merge,
  ) async {
    final current = state;
    if (current is! OrderBundleLoaded) return;

    emit(current.copyWith(busy: true, actionFailure: null));
    final result = await call(current.bundle);
    if (isClosed) return;

    result.fold(
      (failure) => emit(_refused(current, failure)),
      (answer) => emit(_shown(merge(current.bundle, answer))),
    );
  }
}
