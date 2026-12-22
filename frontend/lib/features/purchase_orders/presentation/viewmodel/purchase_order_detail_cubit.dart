import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart'
    show ReturnCashRefund;
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order_detail_cubit.freezed.dart';
part 'purchase_order_detail_state.dart';

/// One purchase order, and everything that can be done to it.
///
/// **Every write ends in a re-read, and one of them has no choice.** Booking a shipment in
/// answers with the *arrival*, not with the order — so the new `quantity_received` and the new
/// status exist only on the server until this asks for them again. Doing the same after a status
/// change keeps one rule instead of two, and costs a request on an action nobody repeats.
class PurchaseOrderDetailCubit extends Cubit<PurchaseOrderDetailState> {
  PurchaseOrderDetailCubit({
    required int purchaseOrderId,
    required GetPurchaseOrder getOrder,
    required ChangePurchaseOrderStatus changeStatus,
    required ReceivePurchaseOrderArrival receiveArrival,
    required ReverseReceipt reverseReceiptUseCase,
    required RefundCost refundCostUseCase,
    required ReverseCostRefund reverseCostRefundUseCase,
    required GetReturnables getReturnables,
    required ReturnToVendor returnToVendorUseCase,
    required ReverseReturn reverseReturnUseCase,
  }) : _id = purchaseOrderId,
       _getOrder = getOrder,
       _changeStatus = changeStatus,
       _receiveArrival = receiveArrival,
       _reverseReceipt = reverseReceiptUseCase,
       _refundCost = refundCostUseCase,
       _reverseCostRefund = reverseCostRefundUseCase,
       _getReturnables = getReturnables,
       _returnToVendor = returnToVendorUseCase,
       _reverseReturn = reverseReturnUseCase,
       super(const PurchaseOrderDetailState.loading());

  final int _id;
  final GetPurchaseOrder _getOrder;
  final ChangePurchaseOrderStatus _changeStatus;
  final ReceivePurchaseOrderArrival _receiveArrival;
  final ReverseReceipt _reverseReceipt;
  final RefundCost _refundCost;
  final ReverseCostRefund _reverseCostRefund;
  final GetReturnables _getReturnables;
  final ReturnToVendor _returnToVendor;
  final ReverseReturn _reverseReturn;

  Future<void> load() async {
    // The order it already has is kept while the next read is in flight, so a pull-to-refresh
    // does not blank the screen the user is reading.
    emit(PurchaseOrderDetailState.loading(order: state.order));

    final result = await _getOrder(_id);

    if (isClosed) return;

    emit(
      result.fold(
        (failure) =>
            PurchaseOrderDetailState.failure(failure, order: state.order),
        (order) => PurchaseOrderDetailState.ready(order),
      ),
    );
  }

  /// Sends the order, or writes it off. Answers with the failure, or null on success.
  Future<Failure?> changeStatus(PurchaseOrderStatus status) =>
      _write(() => _changeStatus(_id, status: status));

  /// Books a shipment in. [quantities] is keyed by product variant; empty boxes are dropped by
  /// the use case, so a partial shipment is simply the boxes that were filled.
  ///
  /// [additionalCosts] — what was paid on the lorry's arrival — go with it, and into what the
  /// stock enters at.
  Future<Failure?> receive({
    required Map<int, String> quantities,
    List<DraftAdditionalCost> additionalCosts = const [],
    String? invoiceNumber,
    String? notes,
    String? arrivalRate,
  }) {
    return _write(
      () => _receiveArrival(
        _id,
        quantities: quantities,
        additionalCosts: additionalCosts,
        invoiceNumber: invoiceNumber,
        notes: notes,
        arrivalRate: arrivalRate,
      ),
    );
  }

  /// Undoes a receipt posted in error, taking its stock back off the shelf and leaving the
  /// order on «قيد الاستلام» to be received again.
  ///
  /// **The refusals matter more than the success here**, and each one names a different problem
  /// — the window has closed, the stock has already been drawn on, a layer was repriced by hand
  /// — so the [Failure] is handed back for the sheet to print rather than swallowed into a
  /// generic message.
  Future<Failure?> reverseReceipt({required String reason}) =>
      _write(() => _reverseReceipt(_id, reason: reason));

  /// Brings money back on a cost. The [Failure] goes back to the sheet, which stays open to
  /// print it — the server's sentence says what is left to refund.
  Future<Failure?> refundCost(
    int costId, {
    required String amount,
    required String reason,
  }) => _write(() => _refundCost(_id, costId, amount: amount, reason: reason));

  /// Takes back a refund recorded in error.
  Future<Failure?> reverseCostRefund(
    int costId,
    int refundId, {
    required String reason,
  }) => _write(() => _reverseCostRefund(_id, costId, refundId, reason: reason));

  /// What may still go back to the vendor, per warehouse. A plain read: the state is untouched,
  /// the sheet that asked owns the answer.
  Future<Either<Failure, PurchaseOrderReturnables>> returnables() =>
      _getReturnables(_id);

  /// Hands goods back to the vendor. The [Failure] goes back to the sheet, which stays open to
  /// print it. [clientToken] is made once when the sheet opens, so a double tap is one return.
  Future<Failure?> returnToVendor({
    required int warehouseId,
    required Map<int, String> quantities,
    required String refundMode,
    String? amount,
    required String reason,
    required String clientToken,
    ReturnCashRefund? cashRefund,
    String? lossBorneBy,
  }) {
    return _write(
      () => _returnToVendor(
        _id,
        warehouseId: warehouseId,
        quantities: quantities,
        refundMode: refundMode,
        amount: amount,
        reason: reason,
        clientToken: clientToken,
        cashRefund: cashRefund,
        lossBorneBy: lossBorneBy,
      ),
    );
  }

  /// Takes a return back, putting its units back on the layers they left.
  Future<Failure?> reverseReturn(int returnId, {required String reason}) =>
      _write(() => _reverseReturn(_id, returnId, reason: reason));

  /// Runs a write, then re-reads the order.
  ///
  /// The order on screen is left exactly as it was while the write is in flight — `isWorking`
  /// is what the buttons read — so a refusal returns the user to the screen they were looking
  /// at rather than to a spinner.
  Future<Failure?> _write(
    Future<Either<Failure, Object?>> Function() write,
  ) async {
    final order = state.order;
    if (order == null || state.isWorking) return null;

    emit(PurchaseOrderDetailState.working(order));

    final result = await write();

    if (isClosed) return null;

    final failure = result.fold<Failure?>((f) => f, (_) => null);

    if (failure != null) {
      emit(PurchaseOrderDetailState.ready(order));

      return failure;
    }

    await load();

    return null;
  }
}
