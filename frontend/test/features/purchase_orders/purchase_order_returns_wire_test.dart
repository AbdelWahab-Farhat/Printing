import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository_impl.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:dayaa/features/treasury/models/vendor_payment.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// What goes on the wire for returning goods to a vendor, and what comes back.
///
/// Arrange - Act - Assert throughout.
void main() {
  late Dio dio;
  late PurchaseOrderRepositoryImpl repository;
  late RequestOptions captured;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured = options;
          handler.reject(
            DioException(requestOptions: options, message: 'captured'),
            true,
          );
        },
      ),
    );
    repository = PurchaseOrderRepositoryImpl(dio);
  });

  group('the request', () {
    test(
      'createReturn posts the lines and omits the amount unless typed',
      () async {
        // Act
        await repository.createReturn(
          7,
          warehouseId: 3,
          lines: const [ReturnedLine(purchaseOrderItemId: 41, quantity: '20')],
          refundMode: 'item_price',
          reason: 'لون خطأ',
          clientToken: 'tok-1',
        );

        // Assert
        expect(captured.method, 'POST');
        expect(captured.path, '/purchase-orders/7/returns');
        expect(captured.data, {
          'warehouse_id': 3,
          'lines': [
            {'purchase_order_item_id': 41, 'quantity': '20'},
          ],
          'refund_mode': 'item_price',
          'reason': 'لون خطأ',
          'client_token': 'tok-1',
        });
        expect((captured.data as Map).containsKey('amount'), isFalse);
      },
    );

    test('createReturn sends the amount of a custom refund', () async {
      // Act
      await repository.createReturn(
        7,
        warehouseId: 3,
        lines: const [ReturnedLine(purchaseOrderItemId: 41, quantity: '2.5')],
        refundMode: 'custom',
        amount: '12.50',
        reason: 'تالف',
        clientToken: 'tok-2',
      );

      // Assert
      expect((captured.data as Map)['amount'], '12.50');
    });

    test('createReturn sends loss_borne_by only when set', () async {
      // Act — a return with none of the fund's goods
      await repository.createReturn(
        7,
        warehouseId: 3,
        lines: const [ReturnedLine(purchaseOrderItemId: 41, quantity: '20')],
        refundMode: 'item_price',
        reason: 'لون خطأ',
        clientToken: 'tok-6',
      );
      final without = captured.data as Map;

      // Act — the company takes the loss on the fund's, all the way from the use case
      await ReturnToVendor(repository)(
        7,
        warehouseId: 3,
        quantities: const {41: '20'},
        refundMode: 'item_price',
        reason: 'لون خطأ',
        clientToken: 'tok-7',
        lossBorneBy: 'company',
      );

      // Assert
      expect(without.containsKey('loss_borne_by'), isFalse);
      expect((captured.data as Map)['loss_borne_by'], 'company');
    });

    test('createReturn sends cash_refund only when set', () async {
      // Act — later
      await repository.createReturn(
        7,
        warehouseId: 3,
        lines: const [ReturnedLine(purchaseOrderItemId: 41, quantity: '20')],
        refundMode: 'item_price',
        reason: 'لون خطأ',
        clientToken: 'tok-3',
      );
      final later = captured.data as Map;

      // Act — now
      await repository.createReturn(
        7,
        warehouseId: 3,
        lines: const [ReturnedLine(purchaseOrderItemId: 41, quantity: '20')],
        refundMode: 'item_price',
        reason: 'لون خطأ',
        clientToken: 'tok-4',
        cashRefund: const ReturnCashRefund(
          method: 'cash',
          accountId: 7,
          amount: '200.00',
        ),
      );

      // Assert
      expect(later.containsKey('cash_refund'), isFalse);
      expect((captured.data as Map)['cash_refund'], {
        'method': 'cash',
        'treasury_account_id': 7,
        'amount': '200.00',
      });
    });

    test(
      'ReturnToVendor turns Arabic digits of the cash refund into ASCII',
      () async {
        // Arrange
        final returnToVendor = ReturnToVendor(repository);

        // Act
        await returnToVendor(
          7,
          warehouseId: 3,
          quantities: const {41: '20'},
          refundMode: 'item_price',
          reason: 'لون خطأ',
          clientToken: 'tok-5',
          cashRefund: const ReturnCashRefund(
            method: 'bank_transfer',
            accountId: 2,
            amount: '١٥٠٫٥',
            reference: '  TR-9  ',
          ),
        );

        // Assert
        expect((captured.data as Map)['cash_refund'], {
          'method': 'bank_transfer',
          'treasury_account_id': 2,
          'amount': '150.5',
          'reference': 'TR-9',
        });
      },
    );

    test(
      'ReturnToVendor turns Arabic digits into ASCII and drops a zero line',
      () async {
        // Arrange
        final useCase = ReturnToVendor(repository);

        // Act
        await useCase(
          7,
          warehouseId: 3,
          quantities: const {41: '٢٠', 42: '0', 43: '2,5'},
          refundMode: 'custom',
          amount: '١٢٫٥',
          reason: '  لون خطأ  ',
          clientToken: 'tok-3',
        );

        // Assert
        final body = captured.data as Map;
        expect(body['lines'], [
          {'purchase_order_item_id': 41, 'quantity': '20'},
          {'purchase_order_item_id': 43, 'quantity': '2.5'},
        ]);
        expect(body['reason'], 'لون خطأ');
        expect(body['amount'], '12.5');
      },
    );

    test(
      'reverseReturn posts the reason to the return reversal path',
      () async {
        // Act
        await ReverseReturn(repository)(7, 9, reason: ' خطأ ');

        // Assert
        expect(captured.path, '/purchase-orders/7/returns/9/reversal');
        expect(captured.data, {'reason': 'خطأ'});
      },
    );

    test('returnables is a GET on the order', () async {
      // Act
      await repository.returnables(7);

      // Assert
      expect(captured.method, 'GET');
      expect(captured.path, '/purchase-orders/7/returnables');
    });
  });

  group('the reply', () {
    test(
      'PurchaseOrder reads returns, return_state, can_return and quantity_returned',
      () {
        // Arrange
        final json = _orderJson(
          returnState: 'partial',
          canReturn: true,
          items: [
            {..._itemJson, 'quantity_returned': '20.000'},
          ],
          returns: [
            {
              'id': 9,
              'warehouse': {'id': 3, 'name': 'الرئيسي'},
              'refund_mode': 'item_price',
              'refund_mode_label': 'بسعر الصنف',
              'refund_amount': '40.00',
              'stock_value': '38.00',
              'lost_value': '2.00',
              'fund_lost_value': '1.50',
              'loss_borne_by': 'company',
              'loss_borne_by_label': 'الشركة',
              'rate': null,
              'reason': 'لون خطأ',
              'returned_at': '2026-12-18T10:00:00+02:00',
              'recorded_by_name': 'علي',
              'is_reversed': false,
              'reversal_reason': null,
              'items': [
                {
                  'purchase_order_item_id': 41,
                  'stock_item_id': 5,
                  'stock_item_name': 'كيس',
                  'quantity': '20.000',
                  'refund_amount': '40.00',
                },
              ],
            },
          ],
        );

        // Act
        final order = PurchaseOrder.fromJson(json);

        // Assert
        expect(order.returnState, 'partial');
        expect(order.canReturn, isTrue);
        expect(order.isPartlyReturned, isTrue);
        expect(order.isFullyReturned, isFalse);
        expect(order.items.single.quantityReturned, '20.000');
        expect(order.returns.single.id, 9);
        expect(order.returns.single.refundAmount, '40.00');
        expect(order.returns.single.lostValue, '2.00');
        expect(order.returns.single.fundLostValue, '1.50');
        expect(order.returns.single.lossBorneByLabel, 'الشركة');
        expect(order.returns.single.items.single.quantity, '20.000');
        expect(order.returns.single.warehouse?.name, 'الرئيسي');
      },
    );

    test('an older reply defaults to no returns', () {
      // Act
      final order = PurchaseOrder.fromJson(_orderJson());

      // Assert
      expect(order.returns, isEmpty);
      expect(order.returnState, 'none');
      expect(order.canReturn, isFalse);
      expect(order.items.single.quantityReturned, '0');
    });

    test('PurchaseOrderReturnables reads the warehouses and their lines', () {
      // Act
      final returnables = PurchaseOrderReturnables.fromJson({
        'currency': 'LYD',
        'refund_cap': '100.00',
        'warehouses': [
          {
            'id': 3,
            'name': 'الرئيسي',
            'lines': [
              {
                'purchase_order_item_id': 41,
                'stock_item_id': 5,
                'returnable_quantity': '20.000',
                'unit_price': '2.0000',
                'unit_cost_share': '1.90000000',
                'is_funded': true,
              },
            ],
          },
        ],
      });

      // Assert
      expect(returnables.refundCap, '100.00');
      final line = returnables.warehouses.single.lines.single;
      expect(line.purchaseOrderItemId, 41);
      expect(line.returnableQuantity, '20.000');
      expect(line.unitCostShare, '1.90000000');
      expect(line.isFunded, isTrue);
    });

    test('PurchaseOrderReturnables reads what was never billed, and zero when absent', () {
      // Arrange
      Map<String, dynamic> json(Map<String, dynamic> order, Map<String, dynamic> line) => {
        'refund_cap': '1000.00',
        ...order,
        'warehouses': [
          {
            'id': 3,
            'name': 'الرئيسي',
            'lines': [
              {
                'purchase_order_item_id': 41,
                'stock_item_id': 5,
                'returnable_quantity': '120.000',
                'unit_price': '10.00000000',
                'unit_cost_share': '0.00000000',
                ...line,
              },
            ],
          },
        ],
      };

      // Act
      final surplus = PurchaseOrderReturnables.fromJson(
        json({'unbilled_value': '200.00'}, {'unbilled_quantity': '20.000'}),
      );
      final olderServer = PurchaseOrderReturnables.fromJson(json({}, {}));

      // Assert
      expect(surplus.unbilledValue, '200.00');
      expect(surplus.warehouses.single.lines.single.unbilledQuantity, '20.000');
      expect(olderServer.unbilledValue, '0.00');
      expect(olderServer.warehouses.single.lines.single.unbilledQuantity, '0.000');
    });

    test('ReturnableLine reads is_fund_line, and false when absent', () {
      // Arrange
      const json = <String, dynamic>{
        'purchase_order_item_id': 41,
        'stock_item_id': 5,
        'returnable_quantity': '20.000',
        'unit_price': '2.0000',
        'unit_cost_share': '0.00000000',
      };

      // Act and assert
      expect(
        ReturnableLine.fromJson(const {...json, 'is_fund_line': true}).isFundLine,
        isTrue,
      );
      expect(ReturnableLine.fromJson(json).isFundLine, isFalse);
    });

    test('PurchaseOrderReturnables reads remaining, and null when absent', () {
      // Act
      final owedBack = PurchaseOrderReturnables.fromJson({
        'remaining': '-50.00',
      });
      final older = PurchaseOrderReturnables.fromJson(const {});

      // Assert
      expect(owedBack.remaining, '-50.00');
      expect(older.remaining, isNull);
    });

    test('PurchaseOrderPayments reads returned, refunded and refund_due', () {
      // Act
      final payments = PurchaseOrderPayments.fromJson({
        'summary': {
          'total': '100.00',
          'paid': '100.00',
          'returned': '40.00',
          'refunded': '0.00',
          'refund_due': '40.00',
          'remaining': '-40.00',
          'currency': 'LYD',
        },
        'payments': [
          {'id': 1, 'type': 'return', 'type_label': 'مرتجع', 'amount': '40.00'},
          {
            'id': 2,
            'type': 'refund',
            'type_label': 'استرداد',
            'amount': '10.00',
          },
        ],
      });

      // Assert
      expect(payments.returned, '40.00');
      expect(payments.refunded, '0.00');
      expect(payments.refundDue, '40.00');
      expect(payments.payments[0].isReturn, isTrue);
      expect(payments.payments[1].isRefund, isTrue);
    });

    test('a refund moves the remaining up and the refunded figure', () {
      // Arrange
      final payments = PurchaseOrderPayments.fromJson({
        'summary': {
          'total': '100.00',
          'paid': '100.00',
          'returned': '40.00',
          'remaining': '-40.00',
          'refund_due': '40.00',
          'payable_up_to': '0.00',
        },
        'payments': <Object>[],
      });
      const refund = VendorPayment(
        id: 5,
        type: 'refund',
        typeLabel: 'استرداد',
        amount: '15.00',
        isReversed: false,
        isReversible: true,
      );

      // Act
      final moved = payments.withPayment(refund);

      // Assert
      expect(moved.refunded, '15.00');
      expect(moved.remaining, '-25.00');
      expect(moved.refundDue, '25.00');
      expect(moved.payableUpTo, '0.00');
    });

    test(
      'reversing a payment while a refund is due caps payable at the new remaining',
      () {
        // Arrange — total 100, paid 100, returned 40: remaining -40, payable 0.
        final payments = PurchaseOrderPayments.fromJson({
          'summary': {
            'total': '100.00',
            'paid': '100.00',
            'returned': '40.00',
            'remaining': '-40.00',
            'refund_due': '40.00',
            'payable_up_to': '0.00',
          },
          'payments': <Object>[],
        });
        const original = VendorPayment(
          id: 1,
          type: 'payment',
          typeLabel: 'دفعة',
          amount: '100.00',
          isReversed: false,
          isReversible: true,
        );
        const reversal = VendorPayment(
          id: 2,
          type: 'reversal',
          typeLabel: 'عكس',
          amount: '100.00',
          isReversed: false,
          isReversible: false,
        );

        // Act
        final moved = payments.withReversal(original, reversal);

        // Assert
        expect(moved.remaining, '60.00');
        expect(moved.payableUpTo, '60.00');
        expect(moved.refundDue, '0.00');
      },
    );
  });
}

const _itemJson = <String, dynamic>{
  'id': 41,
  'stock_item_id': 5,
  'quantity_ordered': '100.000',
  'quantity_received': '100.000',
  'quantity_remaining': '0.000',
};

Map<String, dynamic> _orderJson({
  String? returnState,
  bool? canReturn,
  List<Map<String, dynamic>>? items,
  List<Map<String, dynamic>>? returns,
}) => <String, dynamic>{
  'id': 7,
  'vendor_id': 1,
  'status': 'completed',
  'status_label': 'مكتمل',
  'order_date': '2026-12-01',
  'return_state': ?returnState,
  'can_return': ?canReturn,
  'returns': ?returns,
  'items': items ?? [_itemJson],
};
