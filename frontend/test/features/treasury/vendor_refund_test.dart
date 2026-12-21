import 'package:dayaa/features/treasury/repositories/treasury_repository_impl.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// The vendor's cash refund on the wire. Arrange - Act - Assert.
void main() {
  late RequestOptions captured;
  late TreasuryRepositoryImpl repository;

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured = options;
          handler.reject(DioException(requestOptions: options, message: 'captured'), true);
        },
      ),
    );
    repository = TreasuryRepositoryImpl(dio);
  });

  test('refundFromVendor posts type refund with the drawer and the order', () async {
    // Act
    await RefundFromVendor(repository)(
      vendorId: 4,
      purchaseOrderId: 7,
      amount: '40.00',
      method: 'cash',
      accountId: 2,
      clientToken: 'tok',
    );

    // Assert
    expect(captured.path, '/vendors/4/payments');
    expect(captured.data, {
      'type': 'refund',
      'amount': '40.00',
      'method': 'cash',
      'purchase_order_id': 7,
      'treasury_account_id': 2,
      'client_token': 'tok',
    });
  });
}
