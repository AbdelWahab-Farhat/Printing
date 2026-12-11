import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reading `meta.bundle_sync` and the refusal that only asks first (ORDER-BUNDLES-DESIGN.md §11).
void main() {
  test('fromMeta reads the updated and skipped orders', () {
    // Act
    final sync = BundleSync.fromMeta({
      'bundle_sync': {
        'bundle_code': 'G12',
        'updated': ['1043', '1047'],
        'skipped': [
          {'code': '1050', 'reason': 'الطلبية مغلقة'},
        ],
      },
    });

    // Assert
    expect(sync?.bundleCode, 'G12');
    expect(sync?.updated, ['1043', '1047']);
    expect(sync?.skipped.single, (code: '1050', reason: 'الطلبية مغلقة'));
    expect(sync?.summary, 'وتحدّثت معها في المجموعة G12: 1043، 1047');
    expect(sync?.skippedDetails, 'لم تتغيّر 1050: الطلبية مغلقة');
  });

  test('fromMeta is null when the response carries none', () {
    expect(BundleSync.fromMeta(const {}), isNull);
  });

  test('a sync that updated nothing has no summary', () {
    const sync = BundleSync(bundleCode: 'G12');

    expect(sync.summary, isNull);
    expect(sync.skippedDetails, isNull);
  });

  test('bundleResendCodesOf reads the orders of the question', () {
    // Arrange
    const failure = Failure.server(
      message: 'تغيير العنوان سينقل هذه الطلبيات',
      statusCode: 422,
      data: {
        'reason': 'bundle_resend_needs_confirmation',
        'orders': [
          {'id': 1, 'code': '1043'},
          {'id': 2, 'code': '1047'},
        ],
      },
    );

    // Act & Assert
    expect(bundleResendCodesOf(failure), ['1043', '1047']);
  });

  test('bundleResendCodesOf is null for any other failure', () {
    expect(bundleResendCodesOf(const Failure.server(message: 'لا', statusCode: 422)), isNull);
    expect(bundleResendCodesOf(const Failure.network(message: 'لا اتصال')), isNull);
  });
}
