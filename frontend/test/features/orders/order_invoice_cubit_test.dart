import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:dayaa/features/orders/models/edited_order.dart';
import 'package:dayaa/features/orders/models/one_bench.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_flow.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_invoice_cubit.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/update_order_invoice.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/models/product_category.dart';
import 'package:dayaa/features/products/models/production_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrderRepository extends Mock implements OrderRepository {}

class _FakeLine extends Fake implements InvoiceLineUpdate {}

/// Editing an invoice: what the sheet sends, what it refuses to send, and what it keeps on
/// screen when the server says no.
void main() {
  late _MockOrderRepository repository;

  OrderItem itemWith({
    int id = 1,
    String quantity = '300',
    String price = '1.100',
    String? warehouseQuantity,
  }) {
    return OrderItem(
      id: id,
      productId: 10,
      productVariantId: 20,
      productName: 'كيس شحن',
      variantLabel: '25*35',
      pricingUnitLabel: 'قطعة',
      quantity: quantity,
      unitPrice: price,
      lineTotal: '330.00',
      warehouseQuantity: warehouseQuantity,
    );
  }

  Order orderWith({
    List<OrderItem>? items,
    String discount = '0.00',
    bool isUrgent = false,
  }) {
    return Order(
      id: 7,
      code: '7',
      status: OrderStatus.taken,
      statusLabel: 'جديدة',
      isFinal: false,
      customerId: 5,
      cityId: 3,
      designSource: 'none',
      cityName: 'طرابلس',
      fulfilmentTypeLabel: 'توصيل',
      isOfficePickup: false,
      designSourceLabel: 'بدون تصميم',
      itemsTotal: '330.00',
      designFee: '0.00',
      deliveryPrice: '20.00',
      discount: discount,
      grandTotal: '350.00',
      isUrgent: isUrgent,
      // «جديدة»: the lines are open, which is what these tests are about. The screen only
      // sends quantities when they are, so a fixture that left this false would make every
      // assertion below vacuous.
      itemsAreEditable: true,
      destinationIsEditable: true,
      items: items ?? [itemWith()],
    );
  }

  OrderInvoiceCubit cubitFor(Order order) => OrderInvoiceCubit(
    order: order,
    updateInvoice: UpdateOrderInvoice(repository),
  );

  void stubSave({Failure? failure}) {
    when(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
        vendor: any(named: 'vendor'),
      ),
    ).thenAnswer(
      (_) async => failure != null ? Left(failure) : Right(EditedOrder(order: orderWith())),
    );
  }

  setUpAll(() => registerFallbackValue(<InvoiceLineUpdate>[_FakeLine()]));

  setUp(() => repository = _MockOrderRepository());

  // ───────────────────────────── seeding ─────────────────────────────

  test('it opens on the order the screen already has, with no round trip', () {
    // Act
    final cubit = cubitFor(orderWith());

    // Assert — a spinner over data the user is looking at is a request spent to show them what
    // they can already see.
    expect(cubit.state.lines.single.quantity, '300');
    expect(cubit.state.isDirty, isFalse);
    verifyZeroInteractions(repository);
  });

  // ───────────────────────────── editing ─────────────────────────────

  test('changing a quantity marks the form dirty', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act
    cubit.setQuantity(1, '500');

    // Assert
    expect(cubit.state.lines.single.quantity, '500');
    expect(cubit.state.isDirty, isTrue);
  });

  test('the last line cannot be removed', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act
    cubit.remove(1);

    // Assert — the server refuses an order with nothing on it, and a Cubit that only holds
    // when a widget remembers to is not holding.
    expect(cubit.state.lines, hasLength(1));
  });

  test('a line is dropped when others remain', () {
    // Arrange
    final cubit = cubitFor(orderWith(items: [itemWith(id: 1), itemWith(id: 2)]));

    // Act
    cubit.remove(1);

    // Assert
    expect(cubit.state.lines.map((l) => l.id), [2]);
  });

  test('a quantity of zero is not valid', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act
    cubit.setQuantity(1, '0');

    // Assert
    expect(cubit.state.isValid, isFalse);
  });

  test('a trailing decimal point does not fight the person typing', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act — what the field holds mid-keystroke, on the way to «3.5».
    cubit.setQuantity(1, '3.');

    // Assert — read as 3 rather than refused. Blocking a half-typed number would put an error
    // under the field on the way to a value that is about to be fine, and PHP's `numeric`
    // accepts the same string on the other end.
    expect(cubit.state.isValid, isTrue);
  });

  test('an empty quantity is not valid', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act — the field cleared before retyping.
    cubit.setQuantity(1, '');

    // Assert
    expect(cubit.state.isValid, isFalse);
  });

  test('Arabic-Indic digits are a number', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act — what a Libyan keyboard produces.
    cubit.setQuantity(1, '٥٠٠');

    // Assert — reading these as invalid would tell somebody the number they typed correctly is
    // wrong, with no way to tell why.
    expect(cubit.state.isValid, isTrue);
  });

  test('the running estimate follows what is typed', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act
    cubit.setQuantity(1, '100');

    // Assert — 100 × 1.100, and the destination's 20.00 is in none of it: the server stopped
    // adding the fee, so a guess that added it would jump on save.
    expect(cubit.state.estimatedTotal, '110.00');
  });

  group('the estimate follows the server in whole dinars', () {
    InvoiceLine line(String quantity, String unitPrice) => InvoiceLine(
      id: 1,
      productId: 1,
      variantId: 1,
      productName: 'كيس',
      variantLabel: '25*35',
      pricingUnitLabel: 'قطعة',
      quantity: quantity,
      unitPrice: unitPrice,
    );

    test('the fraction is dropped from the line', () {
      expect(line('301', '1.100').estimate, 331);
    });

    test('a double landing just under a whole number is not floored to the one below', () {
      // 100 × 1.15 is 114.99999999999999 in a double, and the server says 115.
      expect(line('100', '1.15').estimate, 115);
    });

    test('a line under a dinar bills one, and an empty line bills nothing', () {
      expect(line('1', '0.800').estimate, 1);
      expect(line('0', '0.800').estimate, 0);
    });
  });

  // ───────────────────────────── saving ─────────────────────────────

  /// **An edit never mentions the shelf quantity, and no longer has to.**
  ///
  /// It used to have to: `PUT /orders/{id}` replaces the whole item set, so a key left out was
  /// erased rather than unchanged, and losing it meant the order deducted `quantity` at «جاهزة»
  /// instead of the weight somebody measured. The endpoint has since stopped accepting the key
  /// altogether — the figure is asked for on the way into «جاهزة», where the lines are already
  /// frozen — so there is nothing here for an edit to preserve or to lose.
  test('an edit says nothing about what comes off the shelf', () async {
    // Arrange — a line that already carries a measured weight: 300 bags, 12.5 kg.
    final cubit = cubitFor(orderWith(items: [itemWith(warehouseQuantity: '12.500')]));
    stubSave();
    cubit.setQuantity(1, '400');

    // Act
    await cubit.save();

    // Assert
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: captureAny(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last as List<InvoiceLineUpdate>;

    expect(sent.single.toJson().containsKey('warehouse_quantity'), isFalse);
    expect(sent.single.toJson()['quantity'], '400');
  });

  test('a line that never had one sends no such key either', () async {
    // Arrange — nine lines in ten, and the same answer as the line above: the key belongs to a
    // different endpoint now.
    final cubit = cubitFor(orderWith(items: [itemWith()]));
    stubSave();
    cubit.setQuantity(1, '400');

    // Act
    await cubit.save();

    // Assert
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: captureAny(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last as List<InvoiceLineUpdate>;

    expect(sent.single.toJson().containsKey('warehouse_quantity'), isFalse);
  });

  test('no price is ever sent — the catalogue prices the line', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave();
    cubit.setQuantity(1, '500');

    // Act
    await cubit.save();

    // Assert — a rate in the payload would be a way to undercut an agreed price.
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: captureAny(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last as List<InvoiceLineUpdate>;

    expect(sent.single.toJson().containsKey('unit_price'), isFalse);
    expect(sent.single.toJson()['quantity'], '500');
  });

  test('Arabic-Indic digits are converted on the way out', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave();
    cubit.setQuantity(1, '٤٠٠');

    // Act
    await cubit.save();

    // Assert — the server parses ASCII; the conversion happens once, here.
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: captureAny(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last as List<InvoiceLineUpdate>;

    expect(sent.single.toJson()['quantity'], '400');
  });

  test('an invalid form does not reach the server', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave();
    cubit.setQuantity(1, '');

    // Act
    await cubit.save();

    // Assert
    verifyNever(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    );
  });

  test('a refusal keeps the form exactly as it was', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave(failure: const Failure.server(message: 'الكمية أقل من الحد الأدنى'));
    cubit.setQuantity(1, '5');

    // Act
    await cubit.save();

    // Assert — a 422 naming a quantity is advice about the thing still on screen.
    expect(cubit.state.lines.single.quantity, '5');
    expect(cubit.state.failure?.message, 'الكمية أقل من الحد الأدنى');
    expect(cubit.state.isSaved, isFalse);
  });

  test('editing after a refusal clears the stale message', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave(failure: const Failure.server(message: 'الكمية أقل من الحد الأدنى'));
    cubit.setQuantity(1, '5');
    await cubit.save();

    // Act
    cubit.setQuantity(1, '500');

    // Assert — advice about a form the user has since changed is stale advice.
    expect(cubit.state.failure, isNull);
  });

  test('a saved edit says so once', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave();
    cubit.setQuantity(1, '500');

    // Act
    await cubit.save();

    // Assert
    expect(cubit.state.isSaved, isTrue);
    expect(cubit.state.isSaving, isFalse);
  });

  // ────────────────────── the number the courier rings ───────────────────────

  test('it opens with the number already on the order', () {
    // Arrange
    // Act
    final cubit = cubitFor(orderWith().copyWith(recipientPhone: '0913334444'));

    // Assert
    expect(cubit.state.recipientPhone, '0913334444');
  });

  test('correcting the number marks the form dirty and sends it', () async {
    // Arrange
    stubSave();
    final cubit = cubitFor(orderWith().copyWith(recipientPhone: '0913334444'));

    // Act
    cubit.setRecipientPhone('0925556666');
    await cubit.save();

    // Assert
    expect(cubit.state.isDirty, isTrue);
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: captureAny(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last as ({String? number})?;

    expect(sent?.number, '0925556666');
  });

  test('emptying the box clears the number rather than storing a blank', () async {
    // Arrange — «there is no second number» is a real edit, and the server stores it as null.
    stubSave();
    final cubit = cubitFor(orderWith().copyWith(recipientPhone: '0913334444'));

    // Act
    cubit.setRecipientPhone('   ');
    await cubit.save();

    // Assert — the record is *present* carrying null: absent would mean "leave it alone".
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: captureAny(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last as ({String? number})?;

    expect(sent, isNotNull);
    expect(sent?.number, isNull);
  });

  test('an order on the road says nothing about the phone at all', () async {
    // Arrange — «جاري التوصيل»: the courier has both the address and the number, and the
    // server refuses a change to either. Saying nothing is how an edit avoids asking.
    stubSave();
    final cubit = cubitFor(
      orderWith().copyWith(destinationIsEditable: false, recipientPhone: '0913334444'),
    );

    // Act
    cubit.setQuantity(1, '500');
    await cubit.save();

    // Assert
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: captureAny(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured.last;

    expect(sent, isNull);
  });

  test('the server’s refusal lands under the phone box, not in a snackbar', () async {
    // Arrange
    const refusal = Failure.server(
      message: 'لا يمكن تغيير هاتف الاستلام وحالة الطلبية «جاري التوصيل»',
      statusCode: 422,
      fieldErrors: {
        'recipient_phone': ['لا يمكن تغيير هاتف الاستلام وحالة الطلبية «جاري التوصيل»'],
      },
    );
    stubSave(failure: refusal);
    final cubit = cubitFor(orderWith());

    // Act
    cubit.setRecipientPhone('0925556666');
    await cubit.save();

    // Assert
    expect(cubit.state.recipientPhoneError, refusal.message);
  });

  // ─────────────────────── moving where the order goes ───────────────────────

  test('a delivered order sends a discount this edit moved, without its lines', () async {
    // Arrange — the lines are shut, the discount is not (owner's decision, 2026-11-11).
    stubSave();
    final cubit = cubitFor(
      orderWith().copyWith(
        status: OrderStatus.delivered,
        itemsAreEditable: false,
        destinationIsEditable: false,
        discountIsEditable: true,
        isClosed: true,
      ),
    );

    // Act
    cubit.setDiscount('٣٠');
    await cubit.save();

    // Assert
    final captured = verify(
      () => repository.updateInvoice(
        any(),
        lines: captureAny(named: 'lines'),
        discount: captureAny(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured;

    expect(captured[0], isNull);
    expect(captured[1], '30');
    expect(cubit.discountMoved, isTrue);
  });

  test('a discount nobody touched stays off the wire while the lines are shut', () async {
    // Arrange — absent means the order's own figure goes back as it stands now.
    stubSave();
    final cubit = cubitFor(
      orderWith(discount: '20.00').copyWith(itemsAreEditable: false, destinationIsEditable: true),
    );

    // Act
    cubit.setCity(id: 9, name: 'الزاوية', isOfficePickup: false);
    await cubit.save();

    // Assert
    final captured = verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: captureAny(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured;

    expect(captured.single, isNull);
    expect(cubit.discountMoved, isFalse);
  });

  test('an order past «جاهزة» saves its address without touching its lines', () async {
    // Arrange — the lines are shut and the address is not, which is the whole case this
    // screen was reopened for.
    stubSave();
    final cubit = cubitFor(
      orderWith().copyWith(itemsAreEditable: false, destinationIsEditable: true),
    );

    // Act
    cubit.setCity(id: 9, name: 'الزاوية', isOfficePickup: false);
    await cubit.save();

    // Assert — `lines` absent means "leave them alone"; sending them would be refused, and
    // rightly, as an edit to an invoice that is already agreed.
    final captured = verify(
      () => repository.updateInvoice(
        any(),
        lines: captureAny(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: captureAny(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    ).captured;

    expect(captured[0], isNull);
    expect(captured[1], 9);
  });

  test('moving to another city drops the region that belonged to the old one', () async {
    // Arrange
    stubSave();
    final cubit = cubitFor(
      orderWith().copyWith(regionId: 4, regionName: 'سوق الجمعة'),
    );

    // Act
    cubit.setCity(id: 9, name: 'الزاوية', isOfficePickup: false);

    // Assert — a region belongs to one city, and carrying it across would have the server
    // refuse a field the user never touched.
    expect(cubit.state.regionId, isNull);
    expect(cubit.state.regionName, isNull);
    expect(cubit.state.destination, 'الزاوية');
  });

  test('picking the city it is already in changes nothing', () async {
    // Arrange
    stubSave();
    final cubit = cubitFor(orderWith().copyWith(regionId: 4, regionName: 'سوق الجمعة'));

    // Act — a picker that answers with the current city is a dismissal by another name.
    cubit.setCity(id: 3, name: 'طرابلس', isOfficePickup: false);

    // Assert — the region survives, and nothing is marked dirty.
    expect(cubit.state.regionId, 4);
    expect(cubit.state.isDirty, isFalse);
  });

  test('a delivery city is remembered, so the save can ask before «إعادة إرسال»', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act
    cubit.setCity(id: 9, name: 'الزاوية', isOfficePickup: false);

    // Assert
    expect(cubit.pickedADeliveryCity, isTrue);
  });

  test('a branch is not a delivery city, and picking one after a delivery city clears it', () {
    // Arrange
    final cubit = cubitFor(orderWith());
    cubit.setCity(id: 9, name: 'الزاوية', isOfficePickup: false);

    // Act — the clerk changed their mind and picked a branch.
    cubit.setCity(id: 12, name: 'فرع قرجي', isOfficePickup: true);

    // Assert
    expect(cubit.pickedADeliveryCity, isFalse);
  });

  test('no city picked means no delivery city', () {
    // Arrange - Act
    final cubit = cubitFor(orderWith());

    // Assert
    expect(cubit.pickedADeliveryCity, isFalse);
  });

  test('the switch starts where the order stands', () {
    // Arrange - Act
    final cubit = cubitFor(orderWith(isUrgent: true));

    // Assert — seeded from the order, never guessed at from its age: an order's age measures
    // our delay and this records the customer's demand.
    expect(cubit.state.isUrgent, isTrue);
    expect(cubit.state.isDirty, isFalse);
  });

  test('marking it urgent dirties the form and travels with the save', () async {
    // Arrange — held until «حفظ التعديلات», unlike the additional cost beside it: a switch that
    // wrote on the tap would leave one thing on the screen saved and the rest not.
    stubSave();
    final cubit = cubitFor(orderWith());

    // Act
    cubit.setUrgent(true);

    // Assert — nothing has been sent yet.
    expect(cubit.state.isDirty, isTrue);
    verifyNever(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    );

    // Act
    await cubit.save();

    // Assert
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: captureAny(named: 'isUrgent'),
      ),
    ).captured.last;

    expect(sent, isTrue);
  });

  test('taking the mark off is a change like any other', () async {
    // Arrange
    stubSave();
    final cubit = cubitFor(orderWith(isUrgent: true));

    // Act
    cubit.setUrgent(false);
    await cubit.save();

    // Assert — `false`, not an absent key: the customer stopped being in a hurry, and the
    // server has to be told rather than left to keep the flag.
    final sent = verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: captureAny(named: 'isUrgent'),
      ),
    ).captured.last;

    expect(sent, isFalse);
  });

  test('setting it to what it already is changes nothing', () {
    // Arrange — a form marked dirty by a switch nobody moved would offer a save that writes
    // exactly what is already stored.
    final cubit = cubitFor(orderWith(isUrgent: true));

    // Act
    cubit.setUrgent(true);

    // Assert
    expect(cubit.state.isDirty, isFalse);
  });

  // ─────────────────── adding and removing products (ORDER-LINES-ADD-REMOVE) ───────────────────

  Product productWith({bool listed = true, String unit = 'piece', ProductionMode? mode}) =>
      Product(
        id: 30,
        code: 'P30',
        slug: 'box',
        name: 'علبة',
        pricingUnit: unit,
        pricingUnitLabel: unit == 'piece' ? 'قطعة' : 'كيلوغرام',
        pricingMode: listed ? 'tiered' : 'quote_on_request',
        pricingModeLabel: listed ? 'حسب الكمية' : 'حسب الطلب',
        hasListedPrices: listed,
        minOrderQuantity: '1.000',
        productCategory: mode == null
            ? null
            : ProductCategory(id: 60, name: 'تصنيف', productionMode: mode),
      );

  ProductVariant sizeWith({String? shelfUnit}) => ProductVariant(
    id: 40,
    label: '30*40',
    stockItemId: shelfUnit == null ? null : 50,
    stockItem: shelfUnit == null
        ? null
        : VariantStockItem(
            id: 50,
            code: 'S50',
            name: 'كيس',
            displayName: 'كيس 30*40',
            unit: shelfUnit,
            unitLabel: shelfUnit == 'kilogram' ? 'كيلوغرام' : 'قطعة',
          ),
  );

  List<InvoiceLineUpdate> sentLines() => verify(
    () => repository.updateInvoice(
      any(),
      lines: captureAny(named: 'lines'),
      discount: any(named: 'discount'),
      cityId: any(named: 'cityId'),
      regionId: any(named: 'regionId'),
      recipientPhone: any(named: 'recipientPhone'),
      isUrgent: any(named: 'isUrgent'),
    ),
  ).captured.last as List<InvoiceLineUpdate>;

  test('an untouched line goes back with its id, so the server keeps the row', () async {
    // Arrange — the normal save: nothing about the lines changed.
    final cubit = cubitFor(orderWith());
    stubSave();
    cubit.setUrgent(true);

    // Act
    await cubit.save();

    // Assert
    expect(sentLines().single.toJson(), {
      'id': 1,
      'product_id': 10,
      'product_variant_id': 20,
      'quantity': '300',
    });
  });

  test('an added product waits for its quantity, then goes without an id', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave();

    // Act
    cubit.add(product: productWith(), variant: sizeWith());

    // Assert — not saveable until somebody says how many.
    expect(cubit.state.lines, hasLength(2));
    expect(cubit.state.isValid, isFalse);

    // Act
    cubit.setQuantity(cubit.state.lines.last.id, '200');
    await cubit.save();

    // Assert
    final added = sentLines().last.toJson();
    expect(added.containsKey('id'), isFalse);
    expect(added['product_variant_id'], 40);
    expect(added['quantity'], '200');
    expect(added.containsKey('unit_price'), isFalse);
  });

  test('a removed line is simply not sent', () async {
    // Arrange
    final cubit = cubitFor(orderWith(items: [itemWith(), itemWith(id: 2)]));
    stubSave();

    // Act
    cubit.remove(2);
    await cubit.save();

    // Assert
    expect(sentLines().map((line) => line.id), [1]);
  });

  test('a «حسب الطلب» product added here needs, and sends, its price', () async {
    // Arrange
    final cubit = cubitFor(orderWith());
    stubSave();
    cubit.add(product: productWith(listed: false), variant: sizeWith());
    final added = cubit.state.lines.last.id;
    cubit.setQuantity(added, '50');

    // Assert — no price, no save.
    expect(cubit.state.isValid, isFalse);

    // Act
    // Arabic-Indic digits and a comma — what the price box lets through.
    cubit.setUnitPrice(added, '٤,٥', typed: true);
    await cubit.save();

    // Assert
    expect(sentLines().last.toJson()['unit_price'], '4.5');
  });

  test('a quoted price moves the estimate without marking the form dirty', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act — the catalogue answering is not an edit.
    cubit.setUnitPrice(1, '2.000');

    // Assert
    expect(cubit.state.isDirty, isFalse);
    expect(cubit.state.estimatedTotal, '600.00');
  });

  test('after the draw, a kilo-shelf product added here must say what leaves the shelf', () async {
    // Arrange — the order is past «جاهزة للطباعة».
    final cubit = cubitFor(orderWith().copyWith(itemEditsMoveStock: true));
    stubSave();
    cubit.add(product: productWith(), variant: sizeWith(shelfUnit: 'kilogram'));
    final added = cubit.state.lines.last.id;
    cubit.setQuantity(added, '1000');

    // Assert
    expect(cubit.state.isValid, isFalse);

    // Act
    cubit.setWeight(added, '22.5');
    await cubit.save();

    // Assert
    expect(sentLines().last.toJson()['warehouse_quantity'], '22.5');
  });

  test('before the draw, no weight is asked even for a kilo-shelf product', () {
    // Arrange
    final cubit = cubitFor(orderWith());

    // Act
    cubit.add(product: productWith(), variant: sizeWith(shelfUnit: 'kilogram'));
    cubit.setQuantity(cubit.state.lines.last.id, '1000');

    // Assert
    expect(cubit.state.isValid, isTrue);
  });

  test('a total under what was paid is flagged before the save', () {
    // Arrange — 330 paid, and the line halved.
    final cubit = cubitFor(orderWith().copyWith(paidAmount: '330.00'));

    // Act
    cubit.setQuantity(1, '150');

    // Assert
    expect(cubit.state.dropsBelowPaid, isTrue);
  });

  // ─────────────────────────── one order, one bench ───────────────────────────

  test('a وسيط product added to an order of ours shuts the save and says why', () async {
    // Arrange — a printed order, on the standard road.
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.standard));
    stubSave();

    // Act
    cubit.add(product: productWith(mode: ProductionMode.outsourced), variant: sizeWith());
    cubit.setQuantity(cubit.state.lines.last.id, '100');
    await cubit.save();

    // Assert — the server's own sentence, before the server is asked.
    expect(cubit.state.mixesBenches, isTrue);
    expect(cubit.state.isValid, isFalse);
    expect(cubit.state.itemsError, mixedBenchesMessage);
    verifyNever(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
      ),
    );
  });

  test('a وسيط product added to a plain order is refused the same way', () {
    // Arrange — «سادة» skips the press but is still ours.
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.noProduction));

    // Act
    cubit.add(product: productWith(mode: ProductionMode.outsourced), variant: sizeWith());

    // Assert
    expect(cubit.state.mixesBenches, isTrue);
  });

  test('a product of ours added to a وسيط order is refused too', () {
    // Arrange
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.outsourced));

    // Act
    cubit.add(product: productWith(mode: ProductionMode.inHouse), variant: sizeWith());

    // Assert
    expect(cubit.state.mixesBenches, isTrue);
    expect(cubit.state.itemsError, mixedBenchesMessage);
  });

  test('swapping a وسيط order onto one of our products passes through the mix', () {
    // Arrange — the reason this is checked on the form and not in the picker: the last line
    // can never be removed, so the new product has to be added before the old one goes.
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.outsourced));
    cubit.add(product: productWith(mode: ProductionMode.inHouse), variant: sizeWith());
    cubit.setQuantity(cubit.state.lines.last.id, '100');

    // Act
    cubit.remove(1);

    // Assert
    expect(cubit.state.mixesBenches, isFalse);
    expect(cubit.state.itemsError, isNull);
    expect(cubit.state.isValid, isTrue);
  });

  test('a plain product beside a printed one is not a mix', () {
    // Arrange
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.standard));

    // Act
    cubit.add(product: productWith(mode: ProductionMode.none), variant: sizeWith());
    cubit.setQuantity(cubit.state.lines.last.id, '100');

    // Assert
    expect(cubit.state.mixesBenches, isFalse);
    expect(cubit.state.isValid, isTrue);
  });

  test('a product whose heading did not come with it shares, as the server assumes', () {
    // Arrange
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.standard));

    // Act
    cubit.add(product: productWith(), variant: sizeWith());

    // Assert
    expect(cubit.state.mixesBenches, isFalse);
  });

  test('the road is read off the wire, and an unheard-of one does not break the order', () {
    // Arrange
    Map<String, dynamic> json(String flow) => {
      'id': 52,
      'code': '52',
      'customer_id': 3,
      'status': 'new',
      'status_label': 'جديدة',
      'is_final': false,
      'design_source': 'none',
      'design_source_label': 'بدون تصميم',
      'city_id': 1,
      'city_name': 'طرابلس',
      'fulfilment_type_label': 'توصيل',
      'is_office_pickup': false,
      'items_total': '330.00',
      'design_fee': '0.00',
      'delivery_price': '20.00',
      'discount': '0.00',
      'grand_total': '350.00',
      'production_flow': flow,
    };

    // Act
    final outsourced = Order.fromJson(json('outsourced'));
    final future = Order.fromJson(json('some_new_road'));

    // Assert
    expect(outsourced.productionFlow, OrderFlow.outsourced);
    expect(future.productionFlow, OrderFlow.unknown);
    expect(future.productionFlow.isOrderedAlone, isFalse);
    expect(outsourced.benchIsFixed, isFalse);
    expect(Order.fromJson({...json('standard'), 'bench_is_fixed': true}).benchIsFixed, isTrue);
  });

  // ──────────────────────── the bench, once work has started ────────────────────────

  test('once work has started, the picker is held to the order’s own bench', () {
    // Arrange - Act
    final ours = cubitFor(
      orderWith().copyWith(productionFlow: OrderFlow.standard, benchIsFixed: true),
    );
    final vendors = cubitFor(
      orderWith().copyWith(productionFlow: OrderFlow.outsourced, benchIsFixed: true),
    );
    final fresh = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.standard));

    // Assert — «جديدة» holds it to nothing: the swap across is still a legitimate edit.
    expect(ours.state.pickerBench, isFalse);
    expect(vendors.state.pickerBench, isTrue);
    expect(fresh.state.pickerBench, isNull);
  });

  // ─────────────────────────── who is making it ───────────────────────────

  ({int? id})? sentVendor() => verify(
    () => repository.updateInvoice(
      any(),
      lines: any(named: 'lines'),
      discount: any(named: 'discount'),
      cityId: any(named: 'cityId'),
      regionId: any(named: 'regionId'),
      recipientPhone: any(named: 'recipientPhone'),
      isUrgent: any(named: 'isUrgent'),
      vendor: captureAny(named: 'vendor'),
    ),
  ).captured.last as ({int? id})?;

  test('an order left with only its وسيط product asks who is making it', () async {
    // Arrange — «جديدة», ours, no vendor: the clerk adds a وسيط product and removes their own.
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.standard));
    stubSave();
    cubit.add(product: productWith(mode: ProductionMode.outsourced), variant: sizeWith());
    cubit.setQuantity(cubit.state.lines.last.id, '100');

    // Act
    cubit.remove(1);

    // Assert — the row is drawn and the save waits for it.
    expect(cubit.state.vendorIsRequired, isTrue);
    expect(cubit.state.isValid, isFalse);

    // Act
    cubit.setVendor(id: 4, name: 'مطبعة الأمل');
    await cubit.save();

    // Assert
    expect(cubit.state.vendorName, 'مطبعة الأمل');
    expect(sentVendor(), (id: 4));
  });

  test('an order of ours asks for no vendor', () {
    // Arrange - Act
    final cubit = cubitFor(orderWith().copyWith(productionFlow: OrderFlow.standard));

    // Assert
    expect(cubit.state.vendorIsRequired, isFalse);
    expect(cubit.state.isValid, isTrue);
  });

  test('a وسيط order swapped back onto ours lets its vendor go', () async {
    // Arrange
    final cubit = cubitFor(
      orderWith().copyWith(productionFlow: OrderFlow.outsourced, vendorId: 4, vendorName: 'م'),
    );
    stubSave();
    cubit.add(product: productWith(mode: ProductionMode.inHouse), variant: sizeWith());
    cubit.setQuantity(cubit.state.lines.last.id, '300');
    cubit.remove(1);

    // Act
    await cubit.save();

    // Assert — present and empty: absent would echo the vendor back.
    expect(sentVendor(), (id: null));
  });

  test('an edit that leaves the vendor alone says nothing about it', () async {
    // Arrange — a وسيط order whose quantity changes, nothing more.
    final cubit = cubitFor(
      orderWith().copyWith(productionFlow: OrderFlow.outsourced, vendorId: 4, vendorName: 'م'),
    );
    stubSave();
    cubit.setQuantity(1, '500');

    // Act
    await cubit.save();

    // Assert — the vendor already named is on the order and needs no repeating.
    expect(cubit.state.vendorIsRequired, isTrue);
    expect(sentVendor(), isNull);
  });

  test('the server’s refusal of the vendor lands under its row', () async {
    // Arrange
    const refusal = Failure.server(
      message: 'الطلبية الوسيطة تحتاج مورداً — اختر المورد الذي سينفّذها',
      statusCode: 422,
      fieldErrors: {
        'vendor_id': ['الطلبية الوسيطة تحتاج مورداً — اختر المورد الذي سينفّذها'],
      },
    );
    stubSave(failure: refusal);
    final cubit = cubitFor(orderWith());
    cubit.setQuantity(1, '500');

    // Act
    await cubit.save();

    // Assert
    expect(cubit.state.vendorError, refusal.message);
  });

  // ───────────────────────────── bundles ─────────────────────────────

  test('a save the server refused only to ask answers the orders and shows no failure', () async {
    // Arrange — the address would move another order of the bundle to «إعادة إرسال».
    stubSave(
      failure: const Failure.server(
        message: 'تغيير العنوان سينقل هذه الطلبيات من «استلام مكتب» إلى «إعادة إرسال»: 1043',
        statusCode: 422,
        data: {
          'reason': 'bundle_resend_needs_confirmation',
          'orders': [
            {'id': 1043, 'code': '1043'},
          ],
        },
      ),
    );
    final cubit = cubitFor(orderWith());
    cubit.setQuantity(1, '500');

    // Act
    final question = await cubit.save();

    // Assert — asked, not refused: the form is left as it was, ready to send again.
    expect(question, ['1043']);
    expect(cubit.state.failure, isNull);
    expect(cubit.state.isSaved, isFalse);
    expect(cubit.state.isSaving, isFalse);
  });

  test('the yes is sent with the second save, and the bundle sync is kept for the toast', () async {
    // Arrange
    const sync = BundleSync(bundleCode: 'G12', updated: ['1043']);
    when(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
        vendor: any(named: 'vendor'),
        confirmBundleResend: any(named: 'confirmBundleResend'),
      ),
    ).thenAnswer((_) async => Right(EditedOrder(order: orderWith(), bundleSync: sync)));
    final cubit = cubitFor(orderWith());
    cubit.setQuantity(1, '500');

    // Act
    final question = await cubit.save(confirmBundleResend: true);

    // Assert
    expect(question, isNull);
    expect(cubit.state.isSaved, isTrue);
    expect(cubit.bundleSync, same(sync));
    verify(
      () => repository.updateInvoice(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        recipientPhone: any(named: 'recipientPhone'),
        isUrgent: any(named: 'isUrgent'),
        vendor: any(named: 'vendor'),
        confirmBundleResend: true,
      ),
    ).called(1);
  });
}
