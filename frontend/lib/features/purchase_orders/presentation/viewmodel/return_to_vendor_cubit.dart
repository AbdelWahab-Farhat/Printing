import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/models/return_draft.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'return_to_vendor_cubit.freezed.dart';
part 'return_to_vendor_state.dart';

/// Hands one order's goods back to the vendor: reads what may still go back, then sends.
class ReturnToVendorCubit extends Cubit<ReturnToVendorState> {
  ReturnToVendorCubit({
    required int purchaseOrderId,
    required GetReturnables getReturnables,
    required ReturnToVendor returnToVendor,
  }) : _id = purchaseOrderId,
       _getReturnables = getReturnables,
       _returnToVendor = returnToVendor,
       super(const ReturnToVendorState.loading());

  final int _id;
  final GetReturnables _getReturnables;
  final ReturnToVendor _returnToVendor;

  Future<void> load() async {
    emit(const ReturnToVendorState.loading());

    final result = await _getReturnables(_id);

    if (isClosed) return;

    emit(result.fold(ReturnToVendorState.unavailable, ReturnToVendorState.ready));
  }

  /// Sends [draft]. Only a page that is ready sends, so a second press while the first is on its
  /// way does nothing.
  Future<void> submit(ReturnDraft draft) async {
    final current = state;
    if (current is! ReturnToVendorReady) return;

    final returnables = current.returnables;
    emit(ReturnToVendorState.sending(returnables));

    final result = await _returnToVendor(
      _id,
      warehouseId: draft.warehouseId,
      quantities: draft.quantities,
      refundMode: draft.refundMode,
      amount: draft.amount,
      reason: draft.reason,
      clientToken: draft.clientToken,
      cashRefund: draft.cashRefund,
      lossBorneBy: draft.lossBorneBy,
    );

    if (isClosed) return;

    emit(
      result.fold(
        (refusal) => ReturnToVendorState.ready(returnables, refusal: refusal),
        (_) => ReturnToVendorState.returned(returnables),
      ),
    );
  }
}
