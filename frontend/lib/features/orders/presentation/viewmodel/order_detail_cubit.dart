// `show Either` rather than `hide Order`: dartz also exports a `State`, and only the one type
// this file names is worth taking.
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/delivery_payer_change.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/status_undo_plan.dart';
import 'package:dayaa/features/orders/models/status_undo_result.dart';
import 'package:dayaa/features/orders/usecases/archive_order.dart';
import 'package:dayaa/features/orders/usecases/change_delivery_payer.dart';
import 'package:dayaa/features/orders/usecases/change_order_compensation.dart';
import 'package:dayaa/features/orders/usecases/confirm_deposit_receipt.dart';
import 'package:dayaa/features/orders/usecases/confirm_ready_message.dart';
import 'package:dayaa/features/orders/usecases/get_order.dart';
import 'package:dayaa/features/orders/usecases/manage_order_designs.dart';
import 'package:dayaa/features/orders/usecases/set_order_design_fee.dart';
import 'package:dayaa/features/orders/usecases/undo_order_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_detail_cubit.freezed.dart';
part 'order_detail_state.dart';

/// One order: what it says, and the artwork conversation on it.
///
/// **It does not move the order.** Changing a status belongs to [OrderStatusCubit], on the
/// screen that asks for whatever the move wants — this one takes the answer back through
/// [replace]. Two Cubits able to write the same status is the arrangement where one of them
/// ends up with an order the other has already changed.
///
/// **The designs it does own**, because they are not a move: versions come and go while the
/// order sits in «قيد التصميم», and approving one is what unlocks printing rather than being a
/// step of its own. Every one of them re-reads the order afterwards — approving a version
/// changes what the order may do next, and that answer is the server's.
///
/// Registered as a factory with the order's id as `param1`, so each screen gets its own — a
/// screen Cubit held as a singleton would close on the first order and leave every one after it
/// emitting into a dead stream.
class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit({
    required int orderId,
    required GetOrder getOrder,
    required AddOrderDesign addDesign,
    required ReviewOrderDesign reviewDesign,
    required PreviewStatusUndo previewStatusUndo,
    required UndoOrderStatus undoOrderStatus,
    required DeleteOrder deleteOrder,
    required RestoreOrder restoreOrder,
    required ConfirmReadyMessage confirmReadyMessage,
    required ConfirmReturnMessage confirmReturnMessage,
    required ConfirmVendorMessage confirmVendorMessage,
    required ConfirmDepositReceipt confirmDepositReceipt,
    ChangeDeliveryPayer? changeDeliveryPayer,
    ChangeOrderCompensation? changeCompensation,
    SetOrderDesignFee? setDesignFee,
    GetOrderBundles? getBundles,
    CreateOrderBundle? createBundle,
    AttachOrdersToBundle? attachToBundle,
    DetachOrderFromBundle? detachFromBundle,
  }) : _orderId = orderId,
       _getOrder = getOrder,
       _addDesign = addDesign,
       _reviewDesign = reviewDesign,
       _previewStatusUndo = previewStatusUndo,
       _undoOrderStatus = undoOrderStatus,
       _deleteOrder = deleteOrder,
       _restoreOrder = restoreOrder,
       _confirmReadyMessage = confirmReadyMessage,
       _confirmReturnMessage = confirmReturnMessage,
       _confirmVendorMessage = confirmVendorMessage,
       _confirmDepositReceipt = confirmDepositReceipt,
       _changeDeliveryPayer = changeDeliveryPayer,
       _changeCompensation = changeCompensation,
       _setDesignFee = setDesignFee,
       _getBundles = getBundles,
       _createBundle = createBundle,
       _attachToBundle = attachToBundle,
       _detachFromBundle = detachFromBundle,
       super(const OrderDetailState.loading());

  final int _orderId;
  final GetOrder _getOrder;
  final AddOrderDesign _addDesign;
  final ReviewOrderDesign _reviewDesign;

  /// **The one status this Cubit does write**, and the exception that proves the rule above it.
  /// Moving an order belongs to [OrderStatusCubit] because a move asks for whatever its
  /// destination wants; «تراجع عن الحالة» offers no choice — the server reads where the order
  /// goes off its own timeline — and what it asks fits in a dialog, so a screen of its own would
  /// be a screen for the sake of symmetry.
  final PreviewStatusUndo _previewStatusUndo;
  final UndoOrderStatus _undoOrderStatus;

  /// **The other two statuses this Cubit writes**, and they are not statuses at all — which is
  /// why they are here beside the undo rather than on the move screen. Neither offers a
  /// destination and neither asks for a field: the whole of each is a confirmation carrying the
  /// server's own preview of what it will do to the warehouse.
  final DeleteOrder _deleteOrder;
  final RestoreOrder _restoreOrder;

  /// **Not a status either, and not even about the bags.** «رسالة الجاهزية» records that an
  /// employee told the customer their order is ready — something that happened on somebody's own
  /// phone, which is why nothing derives it and why it lives here rather than on the move screen.
  final ConfirmReadyMessage _confirmReadyMessage;

  /// The return-side twin: the customer was asked why their order came back.
  final ConfirmReturnMessage _confirmReturnMessage;

  /// The vendor-side twin: the job of an outsourced order was sent to the vendor.
  final ConfirmVendorMessage _confirmVendorMessage;
  final ConfirmDepositReceipt _confirmDepositReceipt;

  /// Optional so the screens and tests that never change who pays need not build one; the
  /// injector always passes it.
  final ChangeDeliveryPayer? _changeDeliveryPayer;

  /// «طلبية تعويض» on or off — optional for the reason [_changeDeliveryPayer] is.
  final ChangeOrderCompensation? _changeCompensation;

  /// «أجرة التصميم» — optional for the reason [_changeDeliveryPayer] is.
  final SetOrderDesignFee? _setDesignFee;

  /// The four bundle calls — optional for the reason [_changeDeliveryPayer] is.
  final GetOrderBundles? _getBundles;
  final CreateOrderBundle? _createBundle;
  final AttachOrdersToBundle? _attachToBundle;
  final DetachOrderFromBundle? _detachFromBundle;

  /// What the last [changeDeliveryPayer] answered beside the order — read once by the screen.
  DeliveryPayerChange? _lastPayerChange;

  Future<void> load() async {
    // Keeps whatever is on screen: this is also the pull-to-refresh handler, and blanking the
    // order to a spinner on every pull makes the gesture feel like leaving the screen.
    if (state.order == null) emit(const OrderDetailState.loading());

    final result = await _getOrder(_orderId);

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => OrderDetailState.failure(failure: failure, order: state.order),
        (order) => OrderDetailState.loaded(order: order),
      ),
    );
  }

  /// Takes the order the move screen came back with.
  ///
  /// The response to a status change *is* the new order — its timeline has grown a row and, more
  /// importantly, its `available_transitions` are now a different set. Keeping what that screen
  /// was handed is one round trip instead of two, and there is no moment in between where this
  /// screen offers a move that has already stopped being legal.
  void replace(Order order) => emit(OrderDetailState.loaded(order: order));

  /// Puts one or more versions of the artwork on the order.
  ///
  /// Sent one at a time on purpose: the server allocates the version number, and «النسخة
  /// الثالثة» has to mean the file the conversation called the third. The first refusal stops
  /// the rest — whatever went before it is already on the order, which the re-read then shows.
  ///
  /// Answers with the failure rather than parking it in the state: there is no row on screen for
  /// it to attach to, and the screen shows a toast and moves on.
  Future<Failure?> addDesigns(List<int> customerDesignIds) async {
    final order = state.order;
    if (order == null || customerDesignIds.isEmpty) return null;

    emit(OrderDetailState.loaded(order: order, isWorking: true));

    for (final designId in customerDesignIds) {
      final result = await _addDesign(_orderId, customerDesignId: designId);
      if (isClosed) return null;

      if (result.isLeft()) {
        await load();

        return result.fold((failure) => failure, (_) => null);
      }
    }

    await load();

    return null;
  }

  /// What «تراجع عن الحالة» would do, read when the button is tapped.
  ///
  /// **Asked every time rather than kept on the order.** The plan needs the carrier and the
  /// shortages, which the order resource may not ask, and it changes with every payment, scrap
  /// and move — a copy from the last show would describe an undo that no longer exists.
  ///
  /// The screen is marked busy while it is asked, so a second tap cannot open a second dialog.
  /// Null when there is no order yet or something else is already running.
  Future<Either<Failure, StatusUndoPlan>?> previewUndo() async {
    final order = state.order;
    if (order == null || state.isWorking) return null;

    emit(OrderDetailState.loaded(order: order, isWorking: true));

    final result = await _previewStatusUndo(_orderId);

    if (isClosed) return null;

    emit(OrderDetailState.loaded(order: state.order ?? order));

    return result;
  }

  /// Takes the order one step back — out of any status, «إلغاء تام» and «تم التسوية» included.
  ///
  /// **Answers with the failure rather than parking it in the state**, like [addDesigns]: the
  /// dialog that asked stays open and shows it, under the very question when the server keyed it
  /// `answers.{key}`.
  ///
  /// The order comes back changed in more than its status — its transitions, its stock and its
  /// money may all differ — so the response replaces what is on screen rather than being
  /// followed by a re-read.
  ///
  /// The server's sentence about it is kept in [lastUndo] for the page's toast: the dialog's
  /// contract is a failure or nothing, and the sentence is neither.
  Future<Failure?> undoStatus({
    required String fromStatus,
    required String reason,
    required Map<String, Object> answers,
  }) {
    _lastUndo = null;

    return _write(() async {
      final result = await _undoOrderStatus(
        _orderId,
        fromStatus: fromStatus,
        reason: reason,
        answers: answers,
      );

      return result.map((done) {
        _lastUndo = done;

        return done.order;
      });
    });
  }

  StatusUndoResult? _lastUndo;

  /// What the last successful [undoStatus] answered; `null` before one, or after a refusal.
  StatusUndoResult? get lastUndo => _lastUndo;

  /// Archives the order, and keeps it on screen.
  ///
  /// **The screen does not close, and that is the point of the response being the order.** What
  /// comes back is the same order, trashed: `deleted_at` stamped, `available_transitions` and
  /// `progress` gone — so «تغيير الحالة» disappears from the dial on its own, «استعادة» takes
  /// the place of «حذف», and somebody who pressed it by mistake can undo it without going and
  /// finding it in الأرشيف first. The list behind is handed the same row and drops it.
  ///
  /// **Answers with the failure rather than parking it in the state**, exactly as [undoStatus]
  /// does — and this one has more to say than most: «عليها مبلغ مدفوع» and «لها طرد مفتوح لدى
  /// نورس» each name the thing to do first, and neither could be written here without this app
  /// holding a copy of a ledger and of a parcel's state at the carrier.
  Future<Failure?> archive() => _write(() => _deleteOrder(_orderId));

  /// Puts the order back in the shop — **with its stock deducted again**.
  ///
  /// The order comes back live, so this screen redraws as an ordinary order: its transitions are
  /// a real list once more and its `stock_effect` flips to the delete's preview. Nothing is
  /// re-read afterwards for the reason [undoStatus] gives — the response *is* the answer, and a
  /// second GET would only be a chance for the two to disagree.
  ///
  /// The refusals worth naming: a shelf that no longer holds enough, and a warehouse retired
  /// since the order left it. Both are the server's own sentences, and the second is the reason
  /// it checks explicitly — an app left to infer it would report «كل المقاسات صفر» about a store
  /// that simply no longer exists.
  Future<Failure?> restore() => _write(() => _restoreOrder(_orderId));

  /// Records that the customer was told the order is ready — or takes that back.
  ///
  /// **The switch follows the server, never the tap.** The order that comes back carries the
  /// stamp and the name behind it, neither of which this app can invent, so the row redraws from
  /// the answer; a refusal leaves the switch exactly where it was, which is [_write]'s whole
  /// shape. Nothing is re-read afterwards, for the reason [undoStatus] gives.
  Future<Failure?> confirmReadyMessage({required bool sent}) =>
      _write(() => _confirmReadyMessage(_orderId, sent: sent));

  /// Records that the customer was contacted about their returned order — or takes that back.
  /// Same shape as [confirmReadyMessage].
  Future<Failure?> confirmReturnMessage({required bool sent}) =>
      _write(() => _confirmReturnMessage(_orderId, sent: sent));

  /// Records that the vendor of an outsourced order was sent the job — or takes that back.
  /// Same shape as [confirmReadyMessage].
  Future<Failure?> confirmVendorMessage({required bool sent}) =>
      _write(() => _confirmVendorMessage(_orderId, sent: sent));

  /// Records that the عربون actually arrived — or takes that back.
  ///
  /// The same shape as [confirmReadyMessage] above, and for the same reasons: the order that
  /// comes back carries the stamp and the name, a refusal leaves the switch where it was, and
  /// nothing is re-read afterwards.
  ///
  /// **Whether it may be called at all is the order's answer, not this cubit's.** The server
  /// folds the grant and the «somebody else must confirm it» rule into `canConfirmDeposit`, so
  /// the screen greys the switch from the order it is already holding.
  Future<Failure?> confirmDepositReceipt({required bool received}) =>
      _write(() => _confirmDepositReceipt(_orderId, received: received));

  /// «التوصيل على: المستلم / علينا» — [paidBy] is `recipient` or `us`.
  ///
  /// The same shape as the writes above: the order redraws from the answer, a refusal leaves it
  /// where it was. What else came back — whether Nawris heard, which orders of a shared parcel
  /// changed too — waits in [takeDeliveryPayerChange] for the screen to say once.
  Future<Failure?> changeDeliveryPayer({required String paidBy}) {
    final change = _changeDeliveryPayer;
    if (change == null) return Future.value();

    return _write(() async {
      final result = await change(_orderId, paidBy: paidBy);

      return result.map((answer) {
        _lastPayerChange = answer;

        return answer.order;
      });
    });
  }

  /// «طلبية تعويض» on or off. The order redraws from the answer — its total 0, or billed
  /// again — and a refusal leaves it where it was, as the writes above do.
  Future<Failure?> changeCompensation({
    required bool isCompensation,
    String? reason,
    String? note,
    int? originalId,
  }) {
    final change = _changeCompensation;
    if (change == null) return Future.value();

    return _write(
      () => change(
        _orderId,
        isCompensation: isCompensation,
        reason: reason,
        note: note,
        originalId: originalId,
      ),
    );
  }

  /// «أجرة التصميم» — [fee] as the amount sheet answered it, null to clear. The order redraws
  /// from the answer, its total with it; a refusal leaves it where it was.
  Future<Failure?> setDesignFee(String? fee) {
    final set = _setDesignFee;
    if (set == null) return Future.value();

    return _write(() => set(_orderId, fee: fee));
  }

  /// The customer's bundles that still have an open order — what «إضافة إلى مجموعة» offers.
  Future<Either<Failure, List<OrderBundle>>> openBundles() async {
    final get = _getBundles;
    final order = state.order;
    if (get == null || order == null) return const Right(<OrderBundle>[]);

    final result = await get(customerId: order.customerId, hasOpenOrders: true);

    return result.map((page) => page.items);
  }

  /// Puts the order into an existing bundle, then re-reads it. The server decides whether it
  /// may join; a refusal leaves the order on screen as it was. A refusal that only asks first —
  /// the order would move to «إعادة إرسال» with the bundle's address, see `bundleResendCodesOf`
  /// — is answered by calling again with [confirmBundleResend].
  Future<Failure?> joinBundle(int bundleId, {bool confirmBundleResend = false}) {
    final attach = _attachToBundle;
    if (attach == null) return Future.value();

    return _write(() async {
      final attached = await attach(bundleId, [_orderId], confirmBundleResend: confirmBundleResend);

      return _thenReload(attached);
    });
  }

  /// Opens an empty bundle for the order's customer and puts the order into it. A failure of
  /// either step stops there and is answered as the failure; if the second fails, the empty
  /// bundle stays and shows in the customer's bundle list.
  Future<Failure?> joinNewBundle() {
    final create = _createBundle;
    final attach = _attachToBundle;
    final customerId = state.order?.customerId;
    if (create == null || attach == null || customerId == null) return Future.value();

    return _write(() async {
      final created = await create(NewOrderBundle(customerId: customerId));

      return created.fold(
        (failure) async => Left(failure),
        (bundle) async => _thenReload(await attach(bundle.id, [_orderId])),
      );
    });
  }

  /// Takes the order out of the bundle it is in, then re-reads it.
  Future<Failure?> leaveBundle() {
    final detach = _detachFromBundle;
    final bundleId = state.order?.bundle?.id;
    if (detach == null || bundleId == null) return Future.value();

    return _write(() async {
      final detached = await detach(bundleId, _orderId);

      return _thenReload(detached);
    });
  }

  /// What every bundle write ends with: the refusal as it came, or the order read again — a
  /// bundle answer says nothing about the order's own chip.
  Future<Either<Failure, Order>> _thenReload(Either<Failure, OrderBundle> written) async {
    return written.fold((failure) async => Left(failure), (_) => _getOrder(_orderId));
  }

  /// The last change's carrier answer and shared-parcel codes, handed over once.
  DeliveryPayerChange? takeDeliveryPayerChange() {
    final change = _lastPayerChange;
    _lastPayerChange = null;

    return change;
  }

  /// Reads the order again for the one thing this app cannot work out for itself: the server's
  /// preview of what «حذف» — or «استعادة» — is about to do.
  ///
  /// **Needed because `stock_effect` does not survive a [replace].** It travels with the show,
  /// the destroy and the restore responses alone; the order a status change answers with has no
  /// preview on it, and this screen keeps that order rather than re-reading. So the block simply
  /// goes missing mid-visit, and the confirmation cannot be drawn without it — §٧ has the whole
  /// argument for why not one word of that dialog may be composed here.
  ///
  /// **A request, and it is the exception the repository rule allows.** «Lists patch, they do
  /// not refresh» permits one when the app genuinely cannot know the answer, and this is that
  /// case: the preview is derived from the movement ledger, line by line, and no arithmetic over
  /// what is on screen reconstructs it. The rejected alternative was keeping the last preview
  /// across a [replace] — cheaper, and wrong: a move into «جاهزة» is exactly what draws the
  /// stock, so the kept copy would promise «لا يتحرّك شيء» about an order that now has three
  /// hundred bags off the shelf, which is the one thing §٧ exists to prevent.
  ///
  /// **Answers with the failure rather than parking it**, like every other write here — and for
  /// a second reason of its own: a failure in the state is toasted by the screen's own listener,
  /// so parking it would tell the reader the same thing twice.
  Future<Failure?> refreshStockEffect() => _write(() => _getOrder(_orderId));

  /// The shape all three of those share: mark the screen busy, send, and either put the order
  /// back exactly as it was or replace it with what the server answered.
  ///
  /// Written once because they differ only in which call they make. A refusal must leave the
  /// screen showing the order it was showing — a screen left spinning over a refusal is how a
  /// tap comes to look like it worked.
  ///
  /// **The call is passed unstarted, and that is the whole of it.** This took the `Future`
  /// itself once, which meant Dart evaluated `_deleteOrder(id)` at the call site: the DELETE was
  /// on the wire before `isWorking` was ever read, so a double tap sent two of them, the second
  /// answer was dropped on the floor and the screen reported success over a request nobody
  /// looked at. A callback makes the guard mean what it says.
  Future<Failure?> _write(Future<Either<Failure, Order>> Function() send) async {
    final order = state.order;
    if (order == null || state.isWorking) return null;

    emit(OrderDetailState.loaded(order: order, isWorking: true));

    final result = await send();

    if (isClosed) return null;

    return result.fold(
      (failure) {
        emit(OrderDetailState.loaded(order: order));

        return failure;
      },
      (updated) {
        emit(OrderDetailState.loaded(order: updated));

        return null;
      },
    );
  }

  /// Approves a version, or turns it down with the sentence why.
  ///
  /// Re-reads afterwards for the reason approving exists at all: an approved version is what
  /// lets the order be printed, so `available_transitions` is a different list one moment later
  /// — and it is the server's to say, not this app's to infer.
  Future<Failure?> reviewDesign(
    int designId, {
    required bool isApproved,
    String? rejectionReason,
  }) async {
    final order = state.order;
    if (order == null) return null;

    emit(OrderDetailState.loaded(order: order, isWorking: true));

    final result = await _reviewDesign(
      _orderId,
      designId,
      isApproved: isApproved,
      rejectionReason: rejectionReason,
    );

    if (isClosed) return null;

    await load();

    return result.fold((failure) => failure, (_) => null);
  }
}
