part of 'return_to_vendor_cubit.dart';

/// Everything the «إرجاع للمورد» page can be.
///
/// Every case after the first read carries [PurchaseOrderReturnables], so the form stays on
/// screen, with what was typed into it, while the return is sent and after a refusal.
@freezed
sealed class ReturnToVendorState with _$ReturnToVendorState {
  const factory ReturnToVendorState.loading() = ReturnToVendorLoading;

  /// The first read failed: there is nothing to fill in, only a way to try again.
  const factory ReturnToVendorState.unavailable(Failure failure) = ReturnToVendorUnavailable;

  /// [refusal] is the server's answer to the last try, printed over the button.
  const factory ReturnToVendorState.ready(
    PurchaseOrderReturnables returnables, {
    Failure? refusal,
  }) = ReturnToVendorReady;

  const factory ReturnToVendorState.sending(PurchaseOrderReturnables returnables) =
      ReturnToVendorSending;

  /// The goods went back, and the page is on its way out.
  const factory ReturnToVendorState.returned(PurchaseOrderReturnables returnables) =
      ReturnToVendorReturned;
}
