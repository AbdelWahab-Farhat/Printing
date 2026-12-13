import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:dayaa/features/orders/models/one_bench.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/usecases/update_order_invoice.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_invoice_cubit.freezed.dart';
part 'order_invoice_state.dart';

/// Editing one order's lines and its discount — including adding a product and removing one,
/// until the press starts. See Docs/orders/ORDER-LINES-ADD-REMOVE.md.
///
/// Seeded from the order the screen already has rather than re-fetching it: the sheet opens on
/// top of a page that just loaded, and a spinner over data the user is looking at is a round
/// trip spent to show them what they can already see.
///
/// **Quantities are held as typed.** Not parsed on every keystroke — a half-typed `3.` is not a
/// number and normalising it mid-edit would fight the person typing. Validity is asked at the
/// end, and the conversion from Arabic-Indic digits happens once, on the way out.
class OrderInvoiceCubit extends Cubit<OrderInvoiceState> {
  OrderInvoiceCubit({required Order order, required UpdateOrderInvoice updateInvoice})
    : _updateInvoice = updateInvoice,
      _openingDiscount = order.discount,
      super(
        OrderInvoiceState(
          orderId: order.id,
          lines: [
            for (final item in order.items ?? const <OrderItem>[])
              InvoiceLine(
                id: item.id,
                productId: item.productId,
                variantId: item.productVariantId,
                productName: item.productName,
                variantLabel: item.variantLabel,
                pricingUnitLabel: item.pricingUnitLabel,
                unitPrice: item.unitPriceOrZero,
                quantity: item.quantity,
                originalQuantity: item.quantity,
                isStockedInAnotherUnit: item.isStockedInAnotherUnit ?? false,
                stockUnitLabel: item.stockUnitLabel,
                // A line does not carry its product's heading; the order's road says it for all
                // of them, since the server keeps an order's lines on one bench.
                isOrderedAlone: order.productionFlow.isOrderedAlone,
                unitCost: item.unitCost ?? '',
                originalUnitCost: item.unitCost,
              ),
          ],
          discount: order.discount,
          // The charged line, so the estimate matches the server for a reader who cannot see it.
          designFee: order.invoiceFee,
          deliveryPrice: order.deliveryPrice,
          cityId: order.cityId,
          cityName: order.cityName,
          regionId: order.regionId,
          regionName: order.regionName,
          recipientPhone: order.recipientPhone,
          isUrgent: order.isUrgent,
          linesAreEditable: order.itemsAreEditable,
          linesMoveStock: order.itemEditsMoveStock,
          paidAmount: order.paidAmount,
          destinationIsEditable: order.destinationIsEditable,
          benchIsFixed: order.benchIsFixed,
          wasOrderedAlone: order.productionFlow.isOrderedAlone,
          vendorId: order.vendorId,
          vendorName: order.vendorName,
          originalVendorId: order.vendorId,
        ),
      );

  final UpdateOrderInvoice _updateInvoice;

  /// The discount the screen opened on, so a save knows whether this edit moved it.
  final String _openingDiscount;

  /// What the last save did to the rest of the order's bundle, for the success toast. Kept here
  /// rather than in the state: it is read once by the listener that announces the save, and a
  /// state field would have to be cleared again on every later emit.
  BundleSync? get bundleSync => _bundleSync;
  BundleSync? _bundleSync;

  /// Whether this edit has changed the discount from the one the screen opened on.
  bool get discountMoved => _ascii(state.discount) != _ascii(_openingDiscount);

  /// Whether the city this edit picked is a delivery city rather than a branch. False until a
  /// city other than the order's own is picked.
  ///
  /// Read by the save: on an order at «استلام مكتب» a delivery city moves it to «إعادة إرسال»
  /// on the server, so the screen asks first. Not in the state, because nothing draws it.
  bool get pickedADeliveryCity => _pickedADeliveryCity;
  bool _pickedADeliveryCity = false;

  /// Puts a product the picker returned on the order, with no quantity yet.
  ///
  /// **Empty, not a guessed default.** A quantity the clerk did not type is one they did not
  /// agree with the customer; the save stays shut until there is one. The line is keyed by a
  /// negative stand-in id — never a real line's — and sent without one, so the server writes it.
  void add({required Product product, required ProductVariant variant}) {
    final shelf = variant.stockItem;
    final lowest = state.lines.fold<int>(0, (low, line) => line.id < low ? line.id : low);

    emit(
      state.copyWith(
        lines: [
          ...state.lines,
          InvoiceLine(
            id: lowest - 1,
            productId: product.id,
            variantId: variant.id,
            productName: product.name,
            variantLabel: variant.label,
            pricingUnitLabel: product.pricingUnitLabel,
            // Empty for a «حسب الطلب» product rather than `0`: zero is a price somebody could
            // mean, and the save must wait until the clerk has actually named one.
            unitPrice: product.hasListedPrices ? '0' : '',
            quantity: '',
            isNew: true,
            isPricedByHand: !product.hasListedPrices,
            // The same question the server asks of a line — the shelf's unit against the one
            // the customer is charged in — answered from what the catalogue sent.
            isStockedInAnotherUnit: shelf != null && shelf.unit != product.pricingUnit,
            stockUnitLabel: shelf?.unitLabel,
            // Unknown heading shares, the same default the server takes.
            isOrderedAlone: product.productCategory?.productionMode.isOrderedAlone ?? false,
            // The catalogue's figure where there is one — what the server would copy anyway.
            unitCost: variant.costPrice ?? '',
          ),
        ],
        isDirty: true,
        failure: null,
      ),
    );
  }

  /// What one unit of a line costs now.
  ///
  /// From the catalogue's quote while a quantity is typed — shown, never sent — or typed by the
  /// clerk for a product priced «حسب الطلب», which is sent. A quote arriving is not an edit, so
  /// it leaves [OrderInvoiceState.isDirty] alone.
  void setUnitPrice(int lineId, String price, {bool typed = false}) {
    emit(
      state.copyWith(
        lines: [
          for (final line in state.lines)
            if (line.id == lineId) line.copyWith(unitPrice: price) else line,
        ],
        isDirty: typed || state.isDirty,
        failure: typed ? null : state.failure,
      ),
    );
  }

  /// What the vendor charges for one unit of a وسيط line, as typed.
  void setUnitCost(int lineId, String cost) {
    emit(
      state.copyWith(
        lines: [
          for (final line in state.lines)
            if (line.id == lineId) line.copyWith(unitCost: cost) else line,
        ],
        isDirty: true,
        failure: null,
      ),
    );
  }

  /// What should now leave the shelf for a line stocked in another unit than it is sold in.
  void setWeight(int lineId, String weight) {
    emit(
      state.copyWith(
        lines: [
          for (final line in state.lines)
            if (line.id == lineId) line.copyWith(warehouseQuantity: weight) else line,
        ],
        isDirty: true,
        failure: null,
      ),
    );
  }

  void setQuantity(int lineId, String quantity) {
    emit(
      state.copyWith(
        lines: [
          for (final line in state.lines)
            if (line.id == lineId) line.copyWith(quantity: quantity) else line,
        ],
        isDirty: true,
        // Cleared as soon as the user changes something: a refusal from the last attempt sitting
        // over a form they have since edited is stale advice.
        failure: null,
      ),
    );
  }

  /// Takes a line off — one already on the order, or one added here and not yet saved. Nothing
  /// leaves the screen until «حفظ التعديلات», so there is no confirmation to ask for.
  void remove(int lineId) {
    // The last line is never removed — an order with nothing on it is refused by the server, and
    // the button that would do it is hidden. Guarded here too, because a Cubit that only holds
    // when a widget remembers to is not holding.
    if (state.lines.length <= 1) return;

    emit(
      state.copyWith(
        lines: state.lines.where((line) => line.id != lineId).toList(growable: false),
        isDirty: true,
        failure: null,
      ),
    );
  }

  /// Names who is making it — the «المورد» row, drawn once every line is a vendor's work.
  void setVendor({required int id, required String name}) {
    if (id == state.vendorId) return;

    emit(state.copyWith(vendorId: id, vendorName: name, isDirty: true, failure: null));
  }

  void setDiscount(String discount) {
    emit(state.copyWith(discount: discount, isDirty: true, failure: null));
  }

  /// Moves the order to another city.
  ///
  /// **The region is cleared with it, always.** A region belongs to one city, so carrying the
  /// old one across would send the server a neighbourhood from somewhere else — which it
  /// refuses, correctly, with a message about a field the user never touched.
  void setCity({required int id, required String name, required bool isOfficePickup}) {
    if (id == state.cityId) return;

    _pickedADeliveryCity = !isOfficePickup;

    emit(
      state.copyWith(
        cityId: id,
        cityName: name,
        regionId: null,
        regionName: null,
        isDirty: true,
        failure: null,
      ),
    );
  }

  void setRegion({required int id, required String name}) {
    emit(
      state.copyWith(regionId: id, regionName: name, isDirty: true, failure: null),
    );
  }

  /// Corrects the number the courier rings.
  ///
  /// Emptied to nothing rather than to `''`: «there is no second number» is what the server
  /// stores as null, and an empty string would be a phone number of no digits.
  void setRecipientPhone(String phone) {
    final trimmed = phone.trim();

    emit(
      state.copyWith(
        recipientPhone: trimmed.isEmpty ? null : trimmed,
        isDirty: true,
        failure: null,
      ),
    );
  }

  /// Marks the order as one the customer is waiting on, or takes the mark off.
  ///
  /// **Held until «حفظ التعديلات» like every other field on this form.** Writing on the tap
  /// would make the switch disagree with the save button beside it — one thing on the screen
  /// already saved, the rest not — which is the confusion `isDirty` exists to prevent.
  void setUrgent(bool value) {
    if (value == state.isUrgent) return;

    emit(state.copyWith(isUrgent: value, isDirty: true, failure: null));
  }

  /// Sends the edit.
  ///
  /// **Answers the orders the server wants a yes for**, when the address would move other orders
  /// of the bundle from «استلام مكتب» to «إعادة إرسال» (ORDER-BUNDLES-DESIGN.md §11). Nothing was
  /// written then, the form stays as it is with no failure shown, and the screen asks and calls
  /// again with [confirmBundleResend]. Null otherwise.
  Future<List<String>?> save({bool confirmBundleResend = false}) async {
    if (!state.isValid || state.isSaving) return null;

    emit(state.copyWith(isSaving: true, failure: null));

    final result = await _updateInvoice(
      state.orderId,
      // Omitted entirely when the lines are shut: `items` absent means "leave them alone",
      // which is the only way to save an address change on an order past «جاهزة».
      lines: state.linesAreEditable
          ? [
              for (final line in state.lines)
                InvoiceLineUpdate(
                  // A line already on the order keeps its row — price, shortage and stock draw
                  // with it. A line added here goes without, and the server writes it.
                  id: line.isNew ? null : line.id,
                  productId: line.productId,
                  variantId: line.variantId,
                  quantity: _ascii(line.quantity),
                  // Only the clerk's own number, on a line priced «حسب الطلب» they added here.
                  // An existing one keeps the price it was given; every other line is the
                  // catalogue's on the server.
                  unitPrice: line.isPricedByHand && line.isNew ? _ascii(line.unitPrice) : null,
                  // Only a figure somebody changed. Nobody without `products.view_cost` is ever
                  // shown the box, so their lines never carry one — the server would refuse it.
                  unitCost: line.costChanged ? _ascii(line.unitCost) : null,
                  warehouseQuantity: line.needsWeight(movesStock: state.linesMoveStock)
                      ? _ascii(line.warehouseQuantity)
                      : null,
                ),
            ]
          : null,
      // **Also when the lines are shut, if this edit moved it** — the discount stays open long
      // after the lines close, to «تم التسوية». Left out otherwise, so the order's own figure
      // goes back as it stands now rather than as it stood when the screen opened.
      discount: state.linesAreEditable || discountMoved ? _ascii(state.discount) : null,
      cityId: state.cityId,
      regionId: state.regionId,
      // Sent only when it may be changed. On an order out for delivery the server refuses a
      // *different* number, and this screen has no business offering one it would refuse.
      recipientPhone: state.destinationIsEditable ? (number: state.recipientPhone) : null,
      isUrgent: state.isUrgent,
      // Only when this edit changed it — picked on the «المورد» row, or let go with the last
      // وسيط line. Otherwise absent, and the order's own vendor goes back untouched.
      vendor: state.vendorToSend == state.originalVendorId ? null : (id: state.vendorToSend),
      confirmBundleResend: confirmBundleResend,
    );

    if (isClosed) return null;

    final question = result.fold(bundleResendCodesOf, (_) => null);
    if (question != null) {
      emit(state.copyWith(isSaving: false));

      return question;
    }

    _bundleSync = result.fold((_) => null, (edited) => edited.bundleSync);

    emit(
      result.fold(
        // The form stays exactly as it was: a 422 naming a quantity is advice about the thing
        // still on screen, and rebuilding the sheet would throw away what it is advising on.
        (failure) => state.copyWith(isSaving: false, failure: failure),
        (_) => state.copyWith(isSaving: false, isSaved: true),
      ),
    );

    return null;
  }
}
