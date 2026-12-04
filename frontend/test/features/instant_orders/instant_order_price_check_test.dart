import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_orders/models/instant_models.dart';
import 'package:dayaa/features/instant_orders/presentation/viewmodel/instant_order_cubit.dart';
import 'package:dayaa/features/instant_orders/repositories/instant_order_repository.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';
import 'package:dayaa/features/instant_prices/usecases/acknowledge_instant_prices.dart';
import 'package:dayaa/features/instant_prices/usecases/get_instant_prices.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrders extends Mock implements InstantOrderRepository {}

class _MockPrices extends Mock implements InstantPriceRepository {}

/// The price an instant order is sent at, and «تغير السعر أثناء إنشاء الطلب» — spec §6, §9;
/// INSTANT-PRICES-HANDOVER.md §5.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockOrders orders;
  late _MockPrices prices;

  const qarji = SellingBranch(id: 7, name: 'مكتب قرجي');

  const bags = InstantProduct(
    id: 1,
    name: 'أكياس شحن سادة',
    unitLabel: 'كجم',
    variants: [
      InstantVariant(
        id: 11,
        label: 'صغير',
        stockItemId: 101,
        available: 50,
        priceTiers: [InstantPriceTier(minQuantity: 1, unitPrice: 32)],
      ),
    ],
  );

  const refusal = Failure.server(
    message: 'تغيّر السعر أثناء إنشاء الطلب',
    statusCode: 409,
    data: {
      'lines': [
        {
          'index': 0,
          'product_id': 1,
          'product_variant_id': 11,
          'product_name': 'أكياس شحن سادة',
          'size_label': 'صغير',
          'quantity': '10.000',
          'expected_unit_price': '32.000',
          'unit_price': '36.000',
          'line_total': '360.00',
          'changed': true,
        },
      ],
      'subtotal': '360.00',
    },
  );

  setUpAll(() => registerFallbackValue(<InstantLine>[]));

  setUp(() {
    orders = _MockOrders();
    prices = _MockPrices();
    when(() => orders.branches()).thenAnswer((_) async => const Right([qarji]));
    when(
      () => orders.products(any()),
    ).thenAnswer((_) async => const Right(InstantCatalogue(products: [bags])));
    when(() => prices.board()).thenAnswer((_) async => const Right(InstantPriceBoard()));
  });

  InstantOrderCubit build() => InstantOrderCubit(
    repository: orders,
    getPrices: GetInstantPrices(prices),
    acknowledgePrices: AcknowledgeInstantPrices(prices),
  );

  void arrangeCreate(List<Either<Failure, InstantOrderResult>> answers) {
    final queue = [...answers];
    when(
      () => orders.create(
        clientToken: any(named: 'clientToken'),
        branchId: any(named: 'branchId'),
        phone: any(named: 'phone'),
        name: any(named: 'name'),
        cityId: any(named: 'cityId'),
        regionId: any(named: 'regionId'),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        notes: any(named: 'notes'),
      ),
    ).thenAnswer((_) async => queue.removeAt(0));
  }

  List<InstantLine> sentLines() =>
      verify(
            () => orders.create(
              clientToken: any(named: 'clientToken'),
              branchId: any(named: 'branchId'),
              phone: any(named: 'phone'),
              name: any(named: 'name'),
              cityId: any(named: 'cityId'),
              regionId: any(named: 'regionId'),
              lines: captureAny(named: 'lines'),
              discount: any(named: 'discount'),
              notes: any(named: 'notes'),
            ),
          ).captured.last
          as List<InstantLine>;

  Future<void> send(InstantOrderCubit cubit) => cubit.submit(
    phone: '0912345678',
    name: 'عميل',
    cityId: null,
    regionId: null,
    discount: 0,
    notes: null,
  );

  test('each line is sent with the price the screen showed', () async {
    // Arrange
    arrangeCreate([const Left(Failure.server(message: 'x', statusCode: 422))]);
    final cubit = build();
    await cubit.load();
    cubit.addLine(bags, bags.variants.single, 10);

    // Act
    await send(cubit);

    // Assert
    final sent = sentLines().single;
    expect(sent.expectedUnitPrice, '32.000');
    expect(sent.toJson()['expected_unit_price'], '32.000');
  });

  test('a changed price is handed to the screen, not shown as an error', () async {
    // Arrange
    arrangeCreate([const Left(refusal)]);
    final cubit = build();
    await cubit.load();
    cubit.addLine(bags, bags.variants.single, 10);

    // Act
    await send(cubit);

    // Assert
    final change = cubit.state.priceChange;
    expect(change, isNotNull);
    expect(change!.subtotal, '360.00');
    expect(change.changed.single.unitPrice, '36.000');
    expect(change.changed.single.expectedUnitPrice, '32.000');
    expect(cubit.state.submitFailure, isNull);
    expect(cubit.state.lines, hasLength(1), reason: 'everything typed is kept');
  });

  test('accepting the new price sends the order again at it', () async {
    // Arrange
    arrangeCreate([const Left(refusal), const Left(Failure.server(message: 'x', statusCode: 422))]);
    final cubit = build();
    await cubit.load();
    cubit.addLine(bags, bags.variants.single, 10);
    await send(cubit);

    // Act
    cubit.acceptNewPrices();
    await send(cubit);

    // Assert
    expect(cubit.state.priceChange, isNull);
    expect(sentLines().single.expectedUnitPrice, '36.000');
  });

  test('going back to the order keeps it as typed', () async {
    // Arrange
    arrangeCreate([const Left(refusal)]);
    final cubit = build();
    await cubit.load();
    cubit.addLine(bags, bags.variants.single, 10);
    await send(cubit);

    // Act
    cubit.dismissPriceChange();

    // Assert
    expect(cubit.state.priceChange, isNull);
    expect(cubit.state.lines.single.quantity, 10);
  });

  test('a product with an unread price change on the order is asked about first', () async {
    // Arrange
    const unread = InstantPriceProduct(
      id: 1,
      name: 'أكياس شحن سادة',
      unit: 'kilogram',
      unitLabel: 'سعر الكيلو',
      revisionId: 9,
      price: PriceRange(min: '36.000', max: '36.000'),
      previous: PriceRange(min: '32.000', max: '32.000'),
      needsAcknowledgement: true,
    );
    when(
      () => prices.board(),
    ).thenAnswer((_) async => const Right(InstantPriceBoard(products: [unread])));
    when(() => prices.acknowledge(productId: 1, revisionId: 9)).thenAnswer(
      (_) async => const Right(InstantPriceAcknowledgement(productId: 1, revisionId: 9)),
    );
    final cubit = build();
    await cubit.load();
    await Future<void>.delayed(Duration.zero);
    cubit.addLine(bags, bags.variants.single, 10);

    // Act
    final asked = cubit.unreadOnOrder;
    cubit.confirmUnread();

    // Assert
    expect(asked.single.id, 1);
    expect(cubit.unreadOnOrder, isEmpty);
    verify(() => prices.acknowledge(productId: 1, revisionId: 9)).called(1);
  });

  test('any other refusal is not mistaken for a price change', () {
    // Act
    final change = InstantPriceChange.from(
      const Failure.server(message: 'الكمية غير متوفرة', statusCode: 422),
    );

    // Assert
    expect(change, isNull);
  });

  test('an edit is sent with the shown prices too', () async {
    // Arrange
    when(
      () => orders.update(
        any(),
        lines: any(named: 'lines'),
        discount: any(named: 'discount'),
        notes: any(named: 'notes'),
      ),
    ).thenAnswer((_) async => const Left(refusal));
    final editing = Order.fromJson(const {
      'id': 5,
      'code': '1005',
      'status': 'new',
      'status_label': 'جديدة',
      'order_type': 'instant',
      'order_type_label': 'فورية',
      'is_late': false,
      'is_final': false,
      'customer_id': 4,
      'city_id': 7,
      'city_name': 'مكتب قرجي',
      'design_source': 'none',
      'fulfilment_type_label': 'استلام مكتب',
      'is_office_pickup': true,
      'design_source_label': 'بدون تصميم',
      'items_total': '320.00',
      'design_fee': '0.00',
      'delivery_price': '0.00',
      'discount': '0.00',
      'grand_total': '320.00',
      'items': [
        {
          'id': 50,
          'product_id': 1,
          'product_variant_id': 11,
          'product_name': 'أكياس شحن سادة',
          'variant_label': 'صغير',
          'pricing_unit_label': 'كجم',
          'quantity': '10.000',
        },
      ],
    });
    final cubit = InstantOrderCubit(repository: orders, editing: editing);
    await cubit.load();
    cubit.setQuantity(0, 12);

    // Act
    await send(cubit);

    // Assert
    final sent =
        verify(
              () => orders.update(
                5,
                lines: captureAny(named: 'lines'),
                discount: any(named: 'discount'),
                notes: any(named: 'notes'),
              ),
            ).captured.single
            as List<InstantLine>;
    expect(sent.single.expectedUnitPrice, '32.000');
    expect(sent.single.lineId, 50);
    expect(cubit.state.priceChange, isNotNull);
  });
}
