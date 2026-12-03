import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/reports/models/discounted_order.dart';
import 'package:dayaa/features/reports/presentation/views/discounted_orders_page.dart';
import 'package:dayaa/features/reports/repositories/report_repository.dart';
import 'package:dayaa/features/reports/usecases/get_discounted_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «الطلبيات المخصومة» — where the discounts on the profit report went, largest first.
///
/// Arrange - Act - Assert throughout.
class _MockReportRepository extends Mock implements ReportRepository {}

void main() {
  late _MockReportRepository reports;

  const large = DiscountedOrder(
    id: 1582,
    customerName: 'مخبز النور',
    recognizedOn: '2026-03-20',
    gross: '500.00',
    discount: '265.00',
    grandTotal: '235.00',
    discountShare: '53.0',
  );

  setUp(() async {
    await Injector.reset();

    reports = _MockReportRepository();
    sl.registerLazySingleton<GetDiscountedOrders>(() => GetDiscountedOrders(reports));
  });

  tearDown(Injector.reset);

  void stub(List<DiscountedOrder> orders) {
    when(
      () => reports.discountedOrders(
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Right(
        Paginated(
          items: orders,
          meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: orders.length),
        ),
      ),
    );
  }

  Widget host() => ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (context, _) => const MaterialApp(
      locale: Locale('ar'),
      supportedLocales: [Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: DiscountedOrdersPage(from: '2026-03-01', to: '2026-03-31'),
    ),
  );

  testWidgets('asks for the report period and lists each order with its discount', (tester) async {
    // Arrange
    stub([large]);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    verify(() => reports.discountedOrders(from: '2026-03-01', to: '2026-03-31', page: 1)).called(1);
    expect(find.text('طلبية #1582'), findsOneWidget);
    expect(find.text('مخبز النور · 2026-03-20'), findsOneWidget);
    expect(find.text('قبل الخصم 500 · بعده 235'), findsOneWidget);
    expect(find.text('-265'), findsOneWidget);
    expect(find.text('53.0٪ من الطلبية'), findsOneWidget);
  });

  testWidgets('a period with no discounts says so', (tester) async {
    // Arrange
    stub([]);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('لا خصومات في هذه الفترة'), findsOneWidget);
  });
}
