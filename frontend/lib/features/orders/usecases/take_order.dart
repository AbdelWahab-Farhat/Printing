import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';

/// Takes an order for a customer already known.
///
/// **Why this is a use case and not a line in the Cubit**, exactly as with `SaveProduct`: every
/// numeric field on this form can arrive in Arabic-Indic digits — `٣٠٠` from a Libyan keyboard
/// — and every numeric rule on the server is ASCII-only. There is a quantity per line plus a
/// design fee and a discount, so converting them at the widgets would be one chance per field
/// to forget. They are converted here, once, in a file a test reaches without a widget tree.
///
/// **And three rules about money that must not live in a widget:**
///
/// * A design fee counts only when we drew the artwork. The field is hidden for the other two
///   sources, but a clerk who typed one and then changed the source would still be sending it.
/// * A discount nobody typed is *absent*, never `'0'`. `orders.discount` is enforced on the
///   value being above zero, so an empty box has to produce no key at all.
/// * And the charge going the other way follows the same rule, for the same reason —
///   `orders.additional_cost` is its own grant, enforced on its own value. **Its category and
///   its note go with the money**: the chips can be tapped before the box is filled, and a
///   reason on its own is a category for money nobody is charging, which the server refuses
///   with a sentence about a field the clerk did fill in.
///
/// **And the same rule again for the files:** artwork picked under «تصميم العميل» and then
/// abandoned by switching to «بدون تصميم» is dropped here rather than sent. The picker is
/// hidden at that point, which is a suggestion; this is the part that decides what is posted.
/// **Except on a print order** ([printsHere]): there «بدون تصميم» is a repeat print, the picker
/// stays open, and the file being reprinted is required (PRINT-COLORS.md §9).
///
/// Nothing here adds anything up. `items_total`, `delivery_price` and `grand_total` are the
/// server's, and the only totals shown before saving say they are estimates.
class TakeOrder {
  const TakeOrder(this._repository);

  final OrderRepository _repository;

  /// [customerId] comes from the screen this form was opened inside, never from a field: an
  /// order does not change hands, and the server ignores the customer on an update. Correcting
  /// the wrong one means cancelling the order and taking it again.
  Future<Either<Failure, Order>> call({
    required int customerId,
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

    /// Colours typed in the form, by library design id. Sent only for designs that are sent.
    Map<int, List<PrintColor>> designColors = const {},

    /// Whether a line goes through our press, which keeps the files under «بدون تصميم».
    bool printsHere = false,

    /// What the customer is charged beyond the products — as typed, Arabic-Indic digits and
    /// all. Blank or zero means no charge, and takes its category and its note with it.
    String? additionalCost,
    AdditionalCostReason? additionalCostReason,
    String? additionalCostNote,

    /// Who will make it — the vendor the picker answered with, or null when the form did not
    /// offer one. Carried, never judged: whether the server *requires* it is a fact about the
    /// lines, mirrored by `vendorRequirementFor` on the form and enforced in the domain.
    int? vendorId,
    /// «مستعجلة», as the clerk ticked it at the counter. Passed straight through: it is one
    /// boolean the server takes at its word, unlike the fee and the discount around it.
    bool? isUrgent,

    /// «التوصيل علينا». False sends nothing, which the server reads as the recipient.
    bool wePayDelivery = false,

    /// «طلبية تعويض». False sends nothing. True sends its reason, its words and the original,
    /// and drops the discount and the additional cost — the server refuses both on an order
    /// that owes nothing.
    bool isCompensation = false,
    String? compensationReason,
    String? compensationNote,
    int? compensatesOrderId,

    /// The bundle this order is taken into. Null — every plain order — sends no key at all.
    int? orderBundleId,
  }) {
    final body = bodyOf(
      lines: lines,
      designSource: designSource,
      designFee: designFee,
      discount: discount,
      notes: notes,
      designIds: designIds,
      designColors: designColors,
      printsHere: printsHere,
      additionalCost: additionalCost,
      additionalCostReason: additionalCostReason,
      additionalCostNote: additionalCostNote,
      vendorId: vendorId,
      isUrgent: isUrgent,
      isCompensation: isCompensation,
    );

    return _repository.create(
      NewOrder(
        customerId: customerId,
        cityId: cityId,
        regionId: regionId,
        customerShopId: customerShopId,
        designSource: body.designSource,
        designFee: body.designFee,
        designIds: body.designIds,
        designColors: body.designColors,
        discount: body.discount,
        additionalCost: body.additionalCost,
        additionalCostReason: body.additionalCostReason,
        additionalCostNote: body.additionalCostNote,
        vendorId: body.vendorId,
        isUrgent: body.isUrgent,
        deliveryPaidBy: wePayDelivery ? 'us' : null,
        isCompensation: isCompensation ? true : null,
        compensationReason: isCompensation ? compensationReason : null,
        compensationNote: isCompensation ? _text(compensationNote) : null,
        compensatesOrderId: isCompensation ? compensatesOrderId : null,
        recipientPhone: _text(recipientPhone),
        notes: body.notes,
        items: body.items,
        orderBundleId: orderBundleId,
      ),
    );
  }

  /// One order's own fields, by the rules above — what [call] sends for a plain order and what
  /// [TakeOrderBundle] sends for each order of a bundle, so the rules live once.
  ///
  /// [isCompensation] only ever comes from [call]: a bundle takes no compensation.
  static BundledOrder bodyOf({
    required List<DraftOrderLine> lines,
    String designSource = 'none',
    String? designFee,
    String? discount,
    String? notes,
    List<int> designIds = const [],
    Map<int, List<PrintColor>> designColors = const {},
    bool printsHere = false,
    String? additionalCost,
    AdditionalCostReason? additionalCostReason,
    String? additionalCostNote,
    int? vendorId,
    bool? isUrgent,
    bool isCompensation = false,
  }) {
    final fee = _number(designFee);
    final artwork = designSource == noDesign && !printsHere ? const <int>[] : designIds;
    final typedColors = [
      for (final id in artwork)
        if (designColors[id] case final colors? when colors.isNotEmpty)
          <String, dynamic>{'design_id': id, 'print_colors': PrintColor.listToJson(colors)},
    ];

    // **Absent rather than `'0'`, and the three move together.** A new order that is not
    // charging says nothing about the charge at all — unlike an edit, where a cleared box means
    // «ألغِ التكلفة» and has to be spelled out. See [UpdateOrderInvoice] for that half.
    final charge = _number(additionalCost);
    final isCharging = !isCompensation && (double.tryParse(charge ?? '') ?? 0) > 0;

    return BundledOrder(
      designSource: designSource,
      // Only our own work may be charged for — the same rule the server applies, applied here
      // so the request states what the clerk meant rather than relying on it being ignored.
      designFee: designSource == inHouseDesign ? fee : null,
      // Absent rather than empty: «بدون تصميم» has nothing to say about files, and an empty
      // list would be the app claiming it does.
      designIds: artwork.isEmpty ? null : artwork,
      designColors: typedColors.isEmpty ? null : typedColors,
      discount: isCompensation ? null : _number(discount),
      additionalCost: isCharging ? charge : null,
      additionalCostReason: isCharging ? additionalCostReason : null,
      additionalCostNote: isCharging ? _text(additionalCostNote) : null,
      vendorId: vendorId,
      isUrgent: isUrgent,
      notes: _text(notes),
      items: [
        for (final (index, line) in lines.indexed)
          NewOrderItem(
            productId: line.productId,
            productVariantId: line.productVariantId,
            quantity: _number(line.quantity) ?? '',
            unitPrice: _number(line.unitPrice),
            unitCost: _number(line.unitCost),
            notes: _text(line.notes),
            // The position on the form, so the invoice reads the way it was written.
            sortOrder: index,
          ),
      ],
    );
  }

  /// The `design_source` that may carry a fee. The other two are `none` and `customer`.
  static const String inHouseDesign = 'in_house';

  /// The `design_source` that carries no files — a repeat print of something already agreed,
  /// or plain bags with nothing on them.
  static const String noDesign = 'none';

  /// Arabic-Indic digits to ASCII, and a comma to a decimal point — and a blank box to nothing.
  ///
  /// `''` rather than `'0'` for an empty field is the point of the null: a zero discount and no
  /// discount are different requests.
  static String? _number(String? input) {
    final trimmed = input?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    return Validators.toWesternDigits(trimmed).replaceAll(',', '.');
  }

  static String? _text(String? input) {
    final trimmed = input?.trim();

    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

/// One line as the form holds it: the ids of what was picked, and the numbers still as text
/// because that is what was typed.
///
/// A plain class rather than a Freezed model — it never crosses the wire and is never stored.
/// It exists so [TakeOrder] takes one argument per line instead of five parallel lists.
class DraftOrderLine {
  const DraftOrderLine({
    required this.productId,
    required this.productVariantId,
    required this.quantity,
    this.unitPrice,
    this.unitCost,
    this.notes,
  });

  final int productId;
  final int productVariantId;

  /// As typed — `'٣٠٠'`, `'1,5'`. Normalised on the way out, never at the widget.
  final String quantity;

  /// Filled in only for a product the catalogue prices «حسب الطلب». Empty for every other line,
  /// where naming a price would be an attempt to undercut the catalogue and the server ignores
  /// it anyway.
  final String? unitPrice;

  /// What the vendor charges for one unit, on a وسيط line and from a holder of
  /// `products.view_cost` only. Blank means «the catalogue's, or ask at «جاهزة»».
  final String? unitCost;

  final String? notes;
}

/// What the new-order screen says once for all its orders: where they go and who answers for
/// them. A plain class, for the reason [DraftOrderLine] is one.
class DraftOrderHeader {
  const DraftOrderHeader({
    required this.cityId,
    this.regionId,
    this.customerShopId,
    this.recipientPhone,
    this.wePayDelivery = false,
  });

  final int cityId;
  final int? regionId;
  final int? customerShopId;

  /// As typed. Trimmed on the way out, and absent when blank.
  final String? recipientPhone;

  /// «التوصيل علينا». False sends nothing, which the server reads as the recipient.
  final bool wePayDelivery;
}

/// One order card as the form holds it — the per-order arguments of [TakeOrder.bodyOf], as
/// typed. A plain class, for the reason [DraftOrderLine] is one.
class DraftOrderCard {
  const DraftOrderCard({
    required this.lines,
    this.designSource = 'none',
    this.designFee,
    this.discount,
    this.notes,
    this.designIds = const [],
    this.designColors = const {},
    this.printsHere = false,
    this.additionalCost,
    this.additionalCostReason,
    this.additionalCostNote,
    this.vendorId,
    this.isUrgent,
  });

  final List<DraftOrderLine> lines;
  final String designSource;
  final String? designFee;
  final String? discount;
  final String? notes;
  final List<int> designIds;
  final Map<int, List<PrintColor>> designColors;
  final bool printsHere;
  final String? additionalCost;
  final AdditionalCostReason? additionalCostReason;
  final String? additionalCostNote;
  final int? vendorId;
  final bool? isUrgent;
}

/// Takes several orders for one customer at once, as a bundle — a new one, or one that exists.
///
/// **Each order follows exactly the rules of a single one**, through [TakeOrder.bodyOf]; what
/// differs is only that the destination, the recipient and the delivery payer are said once.
class TakeOrderBundle {
  const TakeOrderBundle({
    required CreateOrderBundle createBundle,
    required AddOrdersToBundle addOrders,
  }) : _createBundle = createBundle,
       _addOrders = addOrders;

  final CreateOrderBundle _createBundle;
  final AddOrdersToBundle _addOrders;

  /// A new bundle when [bundleId] is null — with [customerId] and [clientToken], which belong
  /// to creating one — else new orders inside bundle [bundleId], with neither.
  Future<Either<Failure, OrderBundle>> call({
    required int customerId,
    required DraftOrderHeader header,
    required List<DraftOrderCard> cards,
    int? bundleId,
    String? clientToken,
  }) {
    final orders = [
      for (final card in cards)
        TakeOrder.bodyOf(
          lines: card.lines,
          designSource: card.designSource,
          designFee: card.designFee,
          discount: card.discount,
          notes: card.notes,
          designIds: card.designIds,
          designColors: card.designColors,
          printsHere: card.printsHere,
          additionalCost: card.additionalCost,
          additionalCostReason: card.additionalCostReason,
          additionalCostNote: card.additionalCostNote,
          vendorId: card.vendorId,
          isUrgent: card.isUrgent,
        ),
    ];

    final shared = NewOrderBundle(
      cityId: header.cityId,
      regionId: header.regionId,
      customerShopId: header.customerShopId,
      recipientPhone: TakeOrder._text(header.recipientPhone),
      deliveryPaidBy: header.wePayDelivery ? 'us' : null,
      orders: orders,
    );

    if (bundleId != null) return _addOrders(bundleId, shared);

    return _createBundle(shared.copyWith(customerId: customerId, clientToken: clientToken));
  }
}
