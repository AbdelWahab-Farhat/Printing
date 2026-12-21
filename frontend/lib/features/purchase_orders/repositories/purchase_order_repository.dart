import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_counts.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart'
    show Currency;
import 'package:dayaa/features/vendors/models/stock_arrival.dart';

/// One line of an order as the server needs it.
///
/// A plain class rather than a Freezed model: it never comes back, is never stored and is never
/// compared. It exists so a call takes one argument per line instead of three parallel lists.
class PurchaseOrderLine {
  const PurchaseOrderLine({
    required this.stockItemId,
    required this.quantity,
    required this.baseTotalCost,
    this.id,
  });

  /// The existing line's id, when one is being corrected.
  ///
  /// **Absent means "new", and a line left out of the list is removed** — the same replace-in-
  /// full contract an order's items follow. A line that lost its id on the way through would be
  /// deleted and recreated, taking its `quantity_received` with it.
  ///
  /// The server also matches on [stockItemId] as the natural key while syncing, so a line whose
  /// id did not survive the round trip is still corrected rather than replaced.
  final int? id;

  /// **Which shelf, not which product's size.** Two products at one size draw on one pile, so an
  /// order carries **one line per stock item** — a unique index on the server refuses a second,
  /// and the form refuses to build one.
  final int stockItemId;

  /// As typed, normalised to ASCII digits. Never parsed here.
  final String quantity;

  /// What the line costs us in total, as typed. **Required by the server on every line**, with
  /// no catalogue to fall back on: a sale is priced from the product's tiers, but what we pay a
  /// vendor is only ever something a person knows.
  ///
  /// **The line's total, not a per-unit price.** The server divides it by [quantity] to get
  /// `base_unit_cost` and never the other way around — sending a unit price here would multiply
  /// the order's cost by its own quantity, silently.
  ///
  /// `'0'` is a legitimate answer — a free replacement — so this is never omitted to mean
  /// «unknown». There is no such thing here.
  final String baseTotalCost;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': ?id,
    'stock_item_id': stockItemId,
    'quantity_ordered': quantity,
    'base_total_cost': baseTotalCost,
  };
}

/// One order-level cost as the server needs it — delivery, unloading, customs.
class PurchaseOrderAdditionalCostLine {
  const PurchaseOrderAdditionalCostLine({
    required this.name,
    required this.amount,
    this.id,
    this.treasuryAccountId,
  });

  /// **Absent means "new", and a cost left out of the list is removed** — the same replace-in-
  /// full contract [PurchaseOrderLine] follows.
  final int? id;

  final String name;

  /// As typed, normalised to ASCII digits.
  final String amount;

  /// Who was paid: null is the vendor's bill; a drawer it was paid from, or a «التزام» it is
  /// owed to. **Sent as null rather than left out**, so moving a cost back onto the vendor's
  /// bill on an edit is said, not assumed.
  final int? treasuryAccountId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': ?id,
    'name': name,
    'amount': amount,
    'treasury_account_id': treasuryAccountId,
  };
}

/// One line of a shipment being booked in.
///
/// Addressed by the shelf and not by the order line's own id — that is what
/// `ReceivePurchaseOrderArrivalRequest` reads, and it is `distinct`, so the same item may appear
/// only once in a shipment.
class ReceivedLine {
  const ReceivedLine({required this.stockItemId, required this.quantity});

  final int stockItemId;
  final String quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'stock_item_id': stockItemId,
    'quantity': quantity,
  };
}

/// One line of goods handed back to the vendor — addressed by the order's own line id.
class ReturnedLine {
  const ReturnedLine({
    required this.purchaseOrderItemId,
    required this.quantity,
  });

  final int purchaseOrderItemId;
  final String quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'purchase_order_item_id': purchaseOrderItemId,
    'quantity': quantity,
  };
}

/// The vendor's cash taken in with a return, into the drawer [accountId]. [method] is a
/// `PaymentMethod` wire value; [amount] is in the order's currency, western digits.
class ReturnCashRefund {
  const ReturnCashRefund({
    required this.method,
    required this.accountId,
    required this.amount,
    this.reference,
  });

  final String method;
  final int accountId;
  final String amount;
  final String? reference;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'method': method,
    'treasury_account_id': accountId,
    'amount': amount,
    'reference': ?reference,
  };
}

/// What the app can ask and tell about the paperwork raised against suppliers.
abstract interface class PurchaseOrderRepository {
  /// One page of the list.
  ///
  /// [statuses] holds wire values and takes a **group** rather than one status, because the
  /// queues a supplier's screen offers are groups: «الجارية» is `new` and `arrived` together.
  /// Empty asks for every state.
  ///
  /// [search] matches the vendor's name, the warehouse's name, or — for a number — the order's
  /// own id. Null asks for all of them; the two narrow together rather than replacing each other.
  Future<Either<Failure, Paginated<PurchaseOrder>>> purchaseOrders({
    int? vendorId,
    int? warehouseId,
    List<String> statuses,
    String? search,
    int page,
    int perPage,
  });

  /// How many orders stand in each status, under the same filters the list takes.
  ///
  /// Deliberately takes the vendor but not the statuses: counts narrowed to the group already
  /// chosen would every one of them equal the list's own length.
  Future<Either<Failure, PurchaseOrderCounts>> statusCounts({
    int? vendorId,
    String? search,
  });

  Future<Either<Failure, PurchaseOrder>> purchaseOrder(int purchaseOrderId);

  Future<Either<Failure, PurchaseOrder>> create({
    required int vendorId,
    required int warehouseId,
    required String orderDate,
    required List<PurchaseOrderLine> items,

    /// Empty rather than null when there are none: the server reads an absent list and an empty
    /// one the same way, and one shape here is one fewer thing for a caller to get wrong.
    List<PurchaseOrderAdditionalCostLine> additionalCosts,
    String? expectedDate,
    String? notes,

    /// Null is dinars, as on the server. Sent on creation alone — an order keeps its currency
    /// (USD-ACCOUNTS.md §٤), so [update] has no such parameter.
    Currency? currency,
  });

  /// Rewrites the document, its lines and its additional costs. Refused by the server unless the
  /// order is «جديد».
  ///
  /// **Both lists replace what is stored.** Whatever is not sent is deleted, so a caller always
  /// sends the full current set — see [PurchaseOrderLine.id].
  ///
  /// Two lines naming one stock item are refused — the server carries a unique index as well as
  /// the `distinct` rule — and the refusal arrives against `items.<n>.stock_item_id`, which the
  /// form surfaces above the list rather than swallowing.
  Future<Either<Failure, PurchaseOrder>> update(
    int purchaseOrderId, {
    required int vendorId,
    required int warehouseId,
    required String orderDate,
    required List<PurchaseOrderLine> items,
    List<PurchaseOrderAdditionalCostLine> additionalCosts,
    String? expectedDate,
    String? notes,
  });

  /// Sends it to the supplier, or writes it off.
  ///
  /// Only those two: «مكتمل» is reached by receiving the last of the goods, and the server
  /// refuses it here.
  Future<Either<Failure, PurchaseOrder>> changeStatus(
    int purchaseOrderId, {
    required PurchaseOrderStatus status,
  });

  /// Books a shipment in against the order, which is what actually moves stock.
  ///
  /// **Answers with the arrival, not with the order** — so a caller that needs the order's new
  /// `quantity_received` and status has to read it again. That is the server's shape, and
  /// pretending otherwise here would mean inventing numbers.
  ///
  /// [additionalCosts] are what was paid on the lorry's arrival — spread by the server over what
  /// this shipment brought, and into the cost its stock enters at.
  Future<Either<Failure, StockArrival>> receiveArrival(
    int purchaseOrderId, {
    required List<ReceivedLine> items,
    List<PurchaseOrderAdditionalCostLine> additionalCosts = const [],
    String? invoiceNumber,
    String? notes,

    /// Dinars per dollar — what a dollar order's stock is priced at (USD-ACCOUNTS.md §٥).
    /// Required there; null on a dinar order, and then not sent.
    String? arrivalRate,
  });

  /// Undoes a receipt posted in error: takes the stock back off the shelf, marks the arrival as
  /// reversed and leaves the order on «قيد الاستلام» to be received again.
  ///
  /// **Answers with the reopened order**, unlike [receiveArrival] — so the detail state is
  /// replaced rather than re-fetched, the same shape [changeStatus] has.
  ///
  /// [reason] is required by the server, 3–500 characters. A correction to the stock ledger
  /// nobody has to account for is what the window and the audit trail exist to prevent.
  ///
  /// **Refused with a 422 and its own Arabic sentence** when the window has closed without the
  /// override, when some of the batch has already been drawn on, when a layer was repriced by
  /// hand, when it was undone already, or when there is no receipt to undo. Each names a
  /// different problem and tells the person what to do instead — usually a stocktake
  /// adjustment — so the message is surfaced as sent and never re-worded here.
  Future<Either<Failure, PurchaseOrder>> reverseReceipt(
    int purchaseOrderId, {
    required String reason,
  });

  /// Brings money back on a cost paid outside the vendor's bill, to the account that paid. The
  /// order's totals, the vendor's debt and the stock's cost do not move.
  ///
  /// **Refused with a 422 and its own Arabic sentence** past what is left of the cost, and on an
  /// order still `new`, where editing the cost is the way.
  Future<Either<Failure, PurchaseOrder>> refundCost(
    int purchaseOrderId,
    int costId, {
    required String amount,
    required String reason,
  });

  /// Takes back a refund recorded in error: the expense stands again for that much.
  Future<Either<Failure, PurchaseOrder>> reverseCostRefund(
    int purchaseOrderId,
    int costId,
    int refundId, {
    required String reason,
  });

  /// What may still go back to the vendor, per warehouse, and the refund cap.
  Future<Either<Failure, PurchaseOrderReturnables>> returnables(
    int purchaseOrderId,
  );

  /// Hands goods back to the vendor. [refundMode] is `item_price`, `with_cost_share` or `custom`;
  /// [amount] is sent for `custom` alone. [clientToken] makes a double tap one record.
  /// [lossBorneBy] is `fund` or `company`, and is left out when none of the fund's goods go back.
  Future<Either<Failure, PurchaseOrder>> createReturn(
    int purchaseOrderId, {
    required int warehouseId,
    required List<ReturnedLine> lines,
    required String refundMode,
    String? amount,
    required String reason,
    required String clientToken,
    ReturnCashRefund? cashRefund,
    String? lossBorneBy,
  });

  /// Takes a return back: the goods return to the shelf and the debt stands again.
  Future<Either<Failure, PurchaseOrder>> reverseReturn(
    int purchaseOrderId,
    int returnId, {
    required String reason,
  });
}
