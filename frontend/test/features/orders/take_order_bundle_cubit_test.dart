import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/take_order_cubit.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/take_order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Taking several orders at once from the new-order screen, and the guarantee that a plain
/// order still sends exactly the body it always did.
///
/// Arrange - Act - Assert throughout.
class _MockOrderRepository extends Mock implements OrderRepository {}

class _FakeNewOrder extends Fake implements NewOrder {}

class _MockOrderBundleRepository extends Mock implements OrderBundleRepository {}

class _FakeNewOrderBundle extends Fake implements NewOrderBundle {}

const _stored = Order(
  id: 52,
  code: '52',
  status: OrderStatus.taken,
  statusLabel: 'جديدة',
  isFinal: false,
  customerId: 3,
  cityId: 1,
  designSource: 'none',
  designSourceLabel: 'بدون تصميم',
  cityName: 'طرابلس',
  fulfilmentTypeLabel: 'توصيل',
  isOfficePickup: false,
  itemsTotal: '330.00',
  designFee: '0.00',
  deliveryPrice: '20.00',
  discount: '0.00',
  grandTotal: '350.00',
);

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeNewOrder());
    registerFallbackValue(_FakeNewOrderBundle());
  });

  // Pinned before the per-order mapping was pulled out of `TakeOrder.call`: a single order with
  // no group must keep sending this body, key for key.
  group('a plain single order', () {
    late _MockOrderRepository orders;

    setUp(() {
      orders = _MockOrderRepository();
      when(() => orders.create(any())).thenAnswer((_) async => const Right(_stored));
    });

    Future<Map<String, dynamic>> bodyOf(Future<void> Function(TakeOrder take) send) async {
      await send(TakeOrder(orders));

      return (verify(() => orders.create(captureAny())).captured.single as NewOrder).toJson();
    }

    test('sends today’s body, every field filled', () async {
      // Act
      final body = await bodyOf(
        (take) => take(
          customerId: 3,
          cityId: 1,
          regionId: 11,
          customerShopId: 4,
          designSource: 'in_house',
          designFee: '٢٠',
          discount: '5',
          recipientPhone: ' 0913334444 ',
          notes: ' عاجل ',
          designIds: const [9, 8],
          designColors: const {
            9: [PrintColor(name: 'أحمر', hex: '#E4002B')],
          },
          printsHere: true,
          additionalCost: '٢٥',
          additionalCostReason: AdditionalCostReason.transport,
          additionalCostNote: ' سيارة ',
          vendorId: 6,
          isUrgent: true,
          wePayDelivery: true,
          lines: const [
            DraftOrderLine(productId: 7, productVariantId: 12, quantity: '٣٠٠'),
            DraftOrderLine(
              productId: 8,
              productVariantId: 13,
              quantity: '1,5',
              unitPrice: '2',
              unitCost: '1',
              notes: ' ',
            ),
          ],
        ),
      );

      // Assert
      expect(body, {
        'customer_id': 3,
        'city_id': 1,
        'design_source': 'in_house',
        'items': [
          {'product_id': 7, 'product_variant_id': 12, 'quantity': '300', 'sort_order': 0},
          {
            'product_id': 8,
            'product_variant_id': 13,
            'quantity': '1.5',
            'unit_price': '2',
            'unit_cost': '1',
            'sort_order': 1,
          },
        ],
        'customer_shop_id': 4,
        'region_id': 11,
        'design_fee': '20',
        'design_ids': [9, 8],
        'design_colors': [
          {
            'design_id': 9,
            'print_colors': PrintColor.listToJson(const [PrintColor(name: 'أحمر', hex: '#E4002B')]),
          },
        ],
        'discount': '5',
        'additional_cost': '25',
        'additional_cost_reason': 'transport',
        'additional_cost_note': 'سيارة',
        'vendor_id': 6,
        'delivery_paid_by': 'us',
        'recipient_phone': '0913334444',
        'notes': 'عاجل',
        'is_urgent': true,
      });
    });

    test('sends today’s body for the barest order', () async {
      // Act
      final body = await bodyOf(
        (take) => take(
          customerId: 3,
          cityId: 1,
          lines: const [DraftOrderLine(productId: 7, productVariantId: 12, quantity: '300')],
        ),
      );

      // Assert
      expect(body, {
        'customer_id': 3,
        'city_id': 1,
        'design_source': 'none',
        'items': [
          {'product_id': 7, 'product_variant_id': 12, 'quantity': '300', 'sort_order': 0},
        ],
      });
    });

    test('sends today’s body for a compensation', () async {
      // Act
      final body = await bodyOf(
        (take) => take(
          customerId: 3,
          cityId: 1,
          discount: '5',
          additionalCost: '25',
          additionalCostReason: AdditionalCostReason.transport,
          isCompensation: true,
          compensationReason: 'other',
          compensationNote: ' تالف ',
          compensatesOrderId: 40,
          lines: const [DraftOrderLine(productId: 7, productVariantId: 12, quantity: '300')],
        ),
      );

      // Assert — no discount and no charge on an order that owes nothing.
      expect(body, {
        'customer_id': 3,
        'city_id': 1,
        'design_source': 'none',
        'items': [
          {'product_id': 7, 'product_variant_id': 12, 'quantity': '300', 'sort_order': 0},
        ],
        'is_compensation': true,
        'compensation_reason': 'other',
        'compensation_note': 'تالف',
        'compensates_order_id': 40,
      });
    });
  });

  group('several orders at once', () {
    late _MockOrderRepository orders;
    late _MockOrderBundleRepository bundles;
    late TakeOrderCubit cubit;

    const bundle = OrderBundle(
      id: 12,
      code: 'G12',
      customerId: 3,
      ordersCount: 2,
      totals: OrderBundleTotals(grandTotal: '0.00', paidAmount: '0.00', remainingAmount: '0.00'),
    );

    const header = DraftOrderHeader(
      cityId: 1,
      regionId: 11,
      customerShopId: 4,
      recipientPhone: ' 0913334444 ',
      wePayDelivery: true,
    );

    const ours = DraftOrderCard(
      designSource: 'customer',
      designFee: '20',
      discount: '٥',
      notes: ' ',
      lines: [DraftOrderLine(productId: 7, productVariantId: 12, quantity: '٣٠٠')],
    );

    const outside = DraftOrderCard(
      vendorId: 6,
      isUrgent: true,
      lines: [DraftOrderLine(productId: 8, productVariantId: 21, quantity: '100')],
    );

    setUp(() {
      orders = _MockOrderRepository();
      bundles = _MockOrderBundleRepository();
      cubit = TakeOrderCubit(
        takeOrder: TakeOrder(orders),
        customerId: 3,
        takeOrderBundle: TakeOrderBundle(
          createBundle: CreateOrderBundle(bundles),
          addOrders: AddOrdersToBundle(bundles),
        ),
      );
    });

    tearDown(() => cubit.close());

    Future<void> submitNew(TakeOrderCubit cubit) =>
        cubit.submitBundle(header: header, cards: const [ours, outside]);

    blocTest<TakeOrderCubit, TakeOrderState>(
      'goes submitting then bundleSuccess, carrying the bundle the server stored',
      setUp: () {
        // Arrange
        when(() => bundles.create(any())).thenAnswer((_) async => const Right(bundle));
      },
      build: () => cubit,
      // Act
      act: submitNew,
      // Assert
      expect: () => const [TakeOrderState.submitting(), TakeOrderState.bundleSuccess(bundle)],
    );

    test(
      'a new bundle carries the shared fields once and each order by the single-order rules',
      () async {
        // Arrange
        when(() => bundles.create(any())).thenAnswer((_) async => const Right(bundle));

        // Act
        await submitNew(cubit);

        // Assert
        final sent = verify(() => bundles.create(captureAny())).captured.single as NewOrderBundle;
        final body = sent.toJson();
        final token = body.remove('client_token');
        expect(token, matches(RegExp(r'^[0-9a-f]{32}$')));
        expect(body, {
          'customer_id': 3,
          'city_id': 1,
          'region_id': 11,
          'customer_shop_id': 4,
          'recipient_phone': '0913334444',
          'delivery_paid_by': 'us',
          'orders': [
            {
              // The fee is dropped — it was not our work — and the discount is in ASCII.
              'design_source': 'customer',
              'items': [
                {'product_id': 7, 'product_variant_id': 12, 'quantity': '300', 'sort_order': 0},
              ],
              'discount': '5',
            },
            {
              'design_source': 'none',
              'items': [
                {'product_id': 8, 'product_variant_id': 21, 'quantity': '100', 'sort_order': 0},
              ],
              'vendor_id': 6,
              'is_urgent': true,
            },
          ],
        });
        verifyNever(() => orders.create(any()));
      },
    );

    test('a refusal of the second order is read on the second card only', () async {
      // Arrange
      when(() => bundles.create(any())).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'الطلبية الوسيطة تحتاج مورداً',
            statusCode: 422,
            fieldErrors: {
              'orders.1.vendor_id': ['الطلبية الوسيطة تحتاج مورداً'],
            },
          ),
        ),
      );

      // Act
      await submitNew(cubit);

      // Assert
      expect(cubit.state.vendorError(card: 1), 'الطلبية الوسيطة تحتاج مورداً');
      expect(cubit.state.vendorError(card: 0), isNull);
      expect(cubit.state.vendorError(), isNull);
      expect(cubit.state.cardHasErrors(1), isTrue);
      expect(cubit.state.cardHasErrors(0), isFalse);
      // Painted on the card, so not said again in a snackbar.
      expect(cubit.state.hasUnrenderedErrors, isFalse);
    });

    test('a refusal of one order as a whole is read off its card', () async {
      // Arrange
      when(() => bundles.create(any())).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'لا يمكن',
            statusCode: 422,
            fieldErrors: {
              'orders.0': ['لا يمكن'],
            },
          ),
        ),
      );

      // Act
      await submitNew(cubit);

      // Assert
      expect(cubit.state.cardError(0), 'لا يمكن');
      expect(cubit.state.cardError(1), isNull);
      expect(cubit.state.hasUnrenderedErrors, isFalse);
    });

    test('a retry after a dropped connection sends the same token', () async {
      // Arrange — the first request may have reached the server; the token is what lets it
      // answer the second with the first bundle instead of a second set of orders.
      var calls = 0;
      when(() => bundles.create(any())).thenAnswer(
        (_) async => calls++ == 0
            ? const Left(Failure.network(message: 'تعذّر الاتصال'))
            : const Right(bundle),
      );

      // Act
      await submitNew(cubit);
      await submitNew(cubit);

      // Assert
      final sent = verify(() => bundles.create(captureAny())).captured.cast<NewOrderBundle>();
      expect(sent, hasLength(2));
      expect(sent.first.clientToken, isNotNull);
      expect(sent.last.clientToken, sent.first.clientToken);
      expect(cubit.state, const TakeOrderState.bundleSuccess(bundle));
    });

    test('adding to an existing bundle sends no token and no customer', () async {
      // Arrange
      when(() => bundles.addOrders(any(), any())).thenAnswer((_) async => const Right(bundle));

      // Act
      await cubit.submitBundle(bundleId: 12, header: header, cards: const [ours, outside]);

      // Assert
      final sent =
          verify(() => bundles.addOrders(12, captureAny())).captured.single as NewOrderBundle;
      final body = sent.toJson();
      expect(body.containsKey('client_token'), isFalse);
      expect(body.containsKey('customer_id'), isFalse);
      expect(body['city_id'], 1);
      expect(body['orders'], hasLength(2));
      verifyNever(() => bundles.create(any()));
    });

    test('one order into an existing bundle goes to POST /orders with the bundle named', () async {
      // Arrange
      when(() => orders.create(any())).thenAnswer((_) async => const Right(_stored));

      // Act
      await cubit.submit(
        cityId: 1,
        orderBundleId: 12,
        lines: const [DraftOrderLine(productId: 7, productVariantId: 12, quantity: '300')],
      );

      // Assert
      final sent = verify(() => orders.create(captureAny())).captured.single as NewOrder;
      expect(sent.toJson()['order_bundle_id'], 12);
      verifyNever(() => bundles.create(any()));
    });
  });

  group('what a bundle refusal paints', () {
    TakeOrderState refused(Map<String, List<String>> errors) => TakeOrderState.failure(
      Failure.server(message: 'مرفوض', statusCode: 422, fieldErrors: errors),
    );

    test('a shared field refused on one order is read under the shared field', () {
      // Arrange — `RegionRequiredForCity` from inside the first order's `CreateOrder`.
      final state = refused({
        'orders.0.region_id': ['اختر المنطقة'],
      });

      // Assert
      expect(state.regionError, 'اختر المنطقة');
      expect(state.cityError, isNull);
      expect(state.hasUnrenderedErrors, isFalse);
    });

    test('the bare key still wins', () {
      // Arrange
      final state = refused({
        'recipient_phone': ['الرقم غير صحيح'],
        'orders.1.recipient_phone': ['رقم آخر'],
      });

      // Assert
      expect(state.recipientPhoneError, 'الرقم غير صحيح');
    });

    test('a field the screen has no place for goes to the snackbar', () {
      // Assert — a shop, and a design fee this screen has no box for.
      expect(
        refused({
          'orders.1.customer_shop_id': ['المحل لا يخص الزبون'],
        }).hasUnrenderedErrors,
        isTrue,
      );
      expect(
        refused({
          'orders.0.design_fee': ['لا يمكن'],
        }).hasUnrenderedErrors,
        isTrue,
      );
    });

    test('an order refused as a whole is painted on its card', () {
      // Assert
      expect(
        refused({
          'orders.0': ['لا يمكن'],
        }).hasUnrenderedErrors,
        isFalse,
      );
    });
  });
}
