import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/treasury/models/vendor_payment.dart';
import 'package:dayaa/features/treasury/presentation/widgets/vendor_account_section.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'treasury_fixtures.dart';

/// Orders on which the vendor still owes a refund, on the vendor's account section.
/// Arrange - Act - Assert.
void main() {
  late MockTreasuryRepository repository;

  setUp(() async {
    await sl.reset();
    repository = MockTreasuryRepository();
    sl
      ..registerLazySingleton<GetVendorAccount>(() => GetVendorAccount(repository))
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'علي',
            phone: '0911234567',
            permissions: ['vendors.payments.view'],
          ),
        ),
      );
  });

  tearDown(() => sl.reset());

  test('refunds_due and usd_refunds_due are parsed, and default to empty', () {
    // Act
    final withDue = VendorAccount.fromJson({
      'summary': <String, dynamic>{},
      'refunds_due': [
        {'purchase_order_id': 7, 'amount': '40.00'},
      ],
      'usd_refunds_due': [
        {'purchase_order_id': 8, 'amount': '5.00'},
      ],
      'payments': <dynamic>[],
    });
    final tolerant = VendorAccount.fromJson({
      'summary': <String, dynamic>{},
      'refunds_due': [
        {'amount': '1.00'},
        {'purchase_order_id': 3, 'amount': '2.00'},
      ],
      'payments': <dynamic>[],
    });
    final without = VendorAccount.fromJson({'summary': <String, dynamic>{}, 'payments': <dynamic>[]});

    // Assert
    expect(withDue.refundsDue.single.purchaseOrderId, 7);
    expect(withDue.refundsDue.single.amount, '40.00');
    expect(withDue.usdRefundsDue.single.purchaseOrderId, 8);
    expect(tolerant.refundsDue.map((r) => r.purchaseOrderId), [3]);
    expect(without.refundsDue, isEmpty);
    expect(without.usdRefundsDue, isEmpty);
  });

  testWidgets('lists each refund due and opens the order on tap', (tester) async {
    // Arrange
    when(() => repository.vendorAccount(4)).thenAnswer(
      (_) async => const Right<Failure, VendorAccount>(
        VendorAccount(
          ordered: '1000.00',
          openingDebt: '0.00',
          paid: '400.00',
          credited: '0.00',
          owed: '600.00',
          payments: [],
          refundsDue: [RefundDue(purchaseOrderId: 7, amount: '40.00')],
          dollarTreasuryAccountId: 3,
          usdRefundsDue: [RefundDue(purchaseOrderId: 8, amount: '5.00')],
        ),
      ),
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: SingleChildScrollView(child: VendorAccountSection(vendorId: 4)),
          ),
        ),
        GoRoute(
          path: '/purchase-orders/:id',
          builder: (_, state) => Scaffold(body: Text('order ${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Assert — both lists are drawn
    expect(find.textContaining('لنا عند المورد'), findsNWidgets(2));
    expect(find.textContaining('40 د.ل على أمر الشراء 7'), findsOneWidget);
    expect(find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'\$5.*على أمر الشراء 8').hasMatch(w.data ?? ''),
      ), findsOneWidget);

    // Act
    await tester.tap(find.textContaining('على أمر الشراء 7'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('order 7'), findsOneWidget);
  });

  group('returned and refunded lines', () {
    Future<void> show(WidgetTester tester, VendorAccount account) async {
      when(() => repository.vendorAccount(4)).thenAnswer(
        (_) async => Right<Failure, VendorAccount>(account),
      );
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(430, 932),
          builder: (context, _) => const MaterialApp(
            locale: Locale('ar'),
            supportedLocales: [Locale('ar')],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: SingleChildScrollView(child: VendorAccountSection(vendorId: 4)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('returned and refunded are parsed on both summaries, and default to zero', () {
      // Act
      final account = VendorAccount.fromJson({
        'summary': {'returned': '200.00', 'refunded': '50.00'},
        'usd_summary': {'returned': '20.00', 'refunded': '5.00'},
        'payments': <dynamic>[],
      });
      final without = VendorAccount.fromJson({'summary': <String, dynamic>{}, 'payments': <dynamic>[]});

      // Assert
      expect(account.returned, '200.00');
      expect(account.refunded, '50.00');
      expect(account.dollars.returned, '20.00');
      expect(account.dollars.refunded, '5.00');
      expect(without.returned, '0.00');
      expect(without.dollars.refunded, '0.00');
    });

    testWidgets('both cards show what was returned and refunded', (tester) async {
      // Arrange / Act
      await show(
        tester,
        const VendorAccount(
          ordered: '1000.00',
          openingDebt: '0.00',
          paid: '400.00',
          credited: '0.00',
          returned: '200.00',
          refunded: '50.00',
          owed: '450.00',
          payments: [],
          dollarTreasuryAccountId: 3,
          dollars: VendorDollarFigures(returned: '20.00', refunded: '5.00', owed: '15.00'),
        ),
      );

      // Assert — once on the dinar card and once on the dollar card
      expect(find.text('مرتجع للمورد'), findsNWidgets(2));
      expect(find.text('استرداد من المورد'), findsNWidgets(2));
    });

    testWidgets('zero values hide both lines', (tester) async {
      // Arrange / Act
      await show(
        tester,
        const VendorAccount(
          ordered: '1000.00',
          openingDebt: '0.00',
          paid: '400.00',
          credited: '0.00',
          owed: '600.00',
          payments: [],
          dollarTreasuryAccountId: 3,
        ),
      );

      // Assert
      expect(find.text('مرتجع للمورد'), findsNothing);
      expect(find.text('استرداد من المورد'), findsNothing);
    });
  });
}
