import 'dart:math';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/usecases/take_order.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'take_order_cubit.freezed.dart';
part 'take_order_state.dart';

/// The ViewModel behind «طلبية جديدة».
///
/// It talks to a use case, never to a repository or to Dio, and it holds no `BuildContext`.
///
/// **It holds no draft either**, the same as `SaveProductCubit`: the form owns its controllers,
/// because those are widget-lifecycle resources that must be disposed and a Cubit is not a
/// disposal mechanism. What this does hold is the one fact the form must not be able to change
/// — [customerId], taken from the screen the form was opened inside.
class TakeOrderCubit extends Cubit<TakeOrderState> {
  TakeOrderCubit({
    required TakeOrder takeOrder,
    required this.customerId,
    TakeOrderBundle? takeOrderBundle,
    GetOrderBundles? getBundles,
    GetOrderBundle? getBundle,
  }) : _takeOrder = takeOrder,
       _takeOrderBundle = takeOrderBundle,
       _getBundles = getBundles,
       _getBundle = getBundle,
       super(const TakeOrderState.initial());

  final TakeOrder _takeOrder;

  /// Several orders at once, as a bundle. Optional so a screen that only ever takes one order
  /// is built without the bundle's use cases; the app always passes them.
  final TakeOrderBundle? _takeOrderBundle;
  final GetOrderBundles? _getBundles;
  final GetOrderBundle? _getBundle;

  /// The token a new bundle is created under, so a resent create answers with the first bundle
  /// instead of a second set of orders — the guard a single order does not have (see [submit]).
  ///
  /// **One per screen, kept across every retry until a save succeeds**, because a retry after a
  /// dropped connection is exactly the request that may have already landed.
  String? _clientToken;

  /// Whose order this is. Constructor-injected rather than passed to [submit], because an order
  /// never changes hands: the server reads `customer_id` on create and ignores it afterwards,
  /// so the only correction for the wrong one is to cancel the order and take it again. A form
  /// that cannot name a customer cannot name the wrong one.
  final int customerId;

  /// Sends the form.
  ///
  /// **A [Failure.network] here must not be retried blindly.** An order has no natural key, so
  /// a request that reached the server before the connection dropped leaves an order behind
  /// and a second POST is a second order with a second number — one that then has to be
  /// cancelled by hand, after somebody notices. The screen says so rather than offering a
  /// «أعد المحاولة» that can quietly duplicate a job of work.
  Future<void> submit({
    required int cityId,
    required List<DraftOrderLine> lines,
    int? regionId,
    int? customerShopId,
    String designSource = 'none',
    String? designFee,
    String? discount,
    String? recipientPhone,
    String? notes,
    List<int> designIds = const [],
    Map<int, List<PrintColor>> designColors = const {},
    bool printsHere = false,
    String? additionalCost,
    AdditionalCostReason? additionalCostReason,
    String? additionalCostNote,
    int? vendorId,
    bool? isUrgent,
    bool wePayDelivery = false,
    bool isCompensation = false,
    String? compensationReason,
    String? compensationNote,
    int? compensatesOrderId,
    int? orderBundleId,
  }) async {
    // Ignored rather than queued, for the reason above: a second tap while the first is in
    // flight is a second order.
    if (state.isSubmitting) return;

    // The server refuses this too — `OrderNeedsAtLeastOneItem` — but a request whose only
    // possible answer is a refusal is one nobody should have to wait for. The button is
    // disabled without a line; this is the half that is a rule rather than a suggestion.
    if (lines.isEmpty) return;

    emit(const TakeOrderState.submitting());

    final result = await _takeOrder(
      customerId: customerId,
      cityId: cityId,
      lines: lines,
      regionId: regionId,
      customerShopId: customerShopId,
      designSource: designSource,
      designFee: designFee,
      discount: discount,
      recipientPhone: recipientPhone,
      notes: notes,
      designIds: designIds,
      designColors: designColors,
      printsHere: printsHere,
      additionalCost: additionalCost,
      additionalCostReason: additionalCostReason,
      additionalCostNote: additionalCostNote,
      vendorId: vendorId,
      isUrgent: isUrgent,
      wePayDelivery: wePayDelivery,
      isCompensation: isCompensation,
      compensationReason: compensationReason,
      compensationNote: compensationNote,
      compensatesOrderId: compensatesOrderId,
      orderBundleId: orderBundleId,
    );

    // The screen may have been popped while the request was in flight, and emitting into a
    // closed Cubit throws.
    if (isClosed) return;

    emit(result.fold((f) => TakeOrderState.failure(f), (o) => TakeOrderState.success(o)));
  }

  /// Sends several orders as one bundle: a new one when [bundleId] is null, else new orders
  /// inside that bundle.
  ///
  /// **All or nothing on the server**, so a refusal of one order leaves none behind, and the
  /// complaints come back keyed by the order's index in [cards] (`orders.1.vendor_id`).
  Future<void> submitBundle({
    required DraftOrderHeader header,
    required List<DraftOrderCard> cards,
    int? bundleId,
  }) async {
    final take = _takeOrderBundle;

    // Ignored rather than queued, for the reason [submit] gives.
    if (take == null || state.isSubmitting || cards.isEmpty) return;

    emit(const TakeOrderState.submitting());

    final result = await take(
      customerId: customerId,
      bundleId: bundleId,
      header: header,
      cards: cards,
      // Only for a new bundle: the token belongs to creating one.
      clientToken: bundleId == null ? _clientToken ??= _newToken() : null,
    );

    if (isClosed) return;

    // Kept on any failure — the next attempt may be the resend of a request that landed.
    if (result.isRight()) _clientToken = null;

    emit(result.fold((f) => TakeOrderState.failure(f), (b) => TakeOrderState.bundleSuccess(b)));
  }

  /// This customer's bundles that still have an open order — what the group field offers.
  Future<Either<Failure, List<OrderBundle>>> openBundles() async {
    final get = _getBundles;
    if (get == null) return const Right(<OrderBundle>[]);

    final result = await get(customerId: customerId, hasOpenOrders: true);

    return result.map((page) => page.items);
  }

  /// The bundle the screen was opened for, so its group field can name it.
  Future<Either<Failure, OrderBundle>?> bundle(int id) async {
    final get = _getBundle;
    if (get == null) return null;

    return get(id);
  }

  /// Clears a previous refusal so an error under a field disappears as the user corrects it,
  /// rather than lingering until the next submit.
  void clearFailure() {
    if (state is TakeOrderFailure) emit(const TakeOrderState.initial());
  }
}

/// 32 hex characters from a secure source — 128 bits, so no two screens ever share one.
String _newToken() {
  final random = Random.secure();

  return [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')]
      .join();
}
