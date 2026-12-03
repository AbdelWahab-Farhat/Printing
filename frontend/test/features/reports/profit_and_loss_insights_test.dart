import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/features/reports/models/profit_and_loss_summary.dart';
import 'package:dayaa/features/reports/presentation/viewmodel/profit_and_loss_cubit.dart';
import 'package:dayaa/features/reports/presentation/views/profit_and_loss_page.dart';
import 'package:dayaa/features/reports/repositories/report_repository.dart';
import 'package:dayaa/features/reports/usecases/get_profit_and_loss.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

/// What the report says beyond its three totals: how many orders, the margin, how each figure
/// moved since the period before, where the discounts went, and what was left after the
/// running costs.
///
/// Every figure is the server's; the screen only lays them out. Each new block is nullable, so an
/// app talking to an older server still draws the report it always drew.
///
/// Arrange - Act - Assert throughout.
class _MockReportRepository extends Mock implements ReportRepository {}

void main() {
  late _MockReportRepository reports;

  const summary = ProfitAndLossSummary(
    period: PnlPeriod(from: '2026-03-01', to: '2026-03-31'),
    revenue: PnlRevenue(
      product: '12000.00',
      service: '500.00',
      additional: '0.00',
      gross: '12500.00',
      discount: '1500.00',
      total: '11000.00',
    ),
    costOfGoodsSold: PnlCostOfGoodsSold(
      material: '4000.00',
      labor: '0.00',
      overhead: '0.00',
      total: '4000.00',
    ),
    grossProfit: '7000.00',
    operatingExpenses: PnlOperatingExpenses(
      lines: [
        PnlExpenseLine(categoryId: 3, name: 'رواتب', amount: '3000.00'),
        PnlExpenseLine(categoryId: 4, name: 'إيجار', amount: '800.00'),
      ],
      total: '3800.00',
    ),
    netProfit: '3200.00',
    ratios: PnlRatios(grossMargin: '63.6', netMargin: '29.1', discountShare: '12.0'),
    previous: PnlPreviousPeriod(
      period: PnlPeriod(from: '2026-02-01', to: '2026-02-28'),
      revenueTotal: '10000.00',
      costTotal: '4200.00',
      grossProfit: '5800.00',
      operatingExpensesTotal: '3800.00',
      netProfit: '2000.00',
      ordersRecognized: 40,
    ),
    changes: PnlChanges(revenue: '10.0', cost: '-4.8', grossProfit: '20.7', netProfit: '60.0'),
    cashCollected: '9000.00',
    ordersRecognized: 42,
  );

  setUp(() async {
    await Injector.reset();

    reports = _MockReportRepository();

    sl.registerFactory<ProfitAndLossCubit>(
      () => ProfitAndLossCubit(getSummary: GetProfitAndLoss(reports)),
    );
  });

  tearDown(Injector.reset);

  void stub(ProfitAndLossSummary report) {
    when(
      () => reports.profitAndLoss(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => Right(report));
  }

  /// The report under a real router, beside a stand-in for the discounts screen that prints
  /// the period it was opened with.
  Widget host() {
    final router = GoRouter(
      initialLocation: Routes.profitAndLoss,
      routes: [
        GoRoute(path: Routes.profitAndLoss, builder: (_, _) => const ProfitAndLossPage()),
        GoRoute(
          path: Routes.profitAndLossDiscounts,
          builder: (_, state) => Scaffold(
            body: Text(
              'discounts ${state.uri.queryParameters['from']} ${state.uri.queryParameters['to']}',
            ),
          ),
        ),
      ],
    );

    return ScreenUtilInit(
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
    );
  }

  Future<void> openTheReport(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(430 * 3, 2400 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
  }

  group('under the totals', () {
    testWidgets('the order count and the gross margin', (tester) async {
      // Arrange
      stub(summary);

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('42 طلبية · هامش الربح 63.6٪'), findsOneWidget);
    });

    testWidgets('each tile says how far it moved, and against which period', (tester) async {
      // Arrange
      stub(summary);

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('▲ 10.0٪'), findsOneWidget);
      expect(find.text('▼ 4.8٪'), findsOneWidget);
      expect(find.text('▲ 20.7٪'), findsOneWidget);
      expect(find.text('التغيّر مقارنةً بـ من 2026-02-01 إلى 2026-02-28'), findsOneWidget);
    });

    testWidgets('a change from nothing draws no arrow', (tester) async {
      // Arrange
      stub(summary.copyWith(changes: const PnlChanges()));

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.textContaining('▲'), findsNothing);
      expect(find.textContaining('▼'), findsNothing);
    });
  });

  group('the discounts', () {
    testWidgets('carry their share of sales', (tester) async {
      // Arrange
      stub(summary);

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('12.0٪ من المبيعات'), findsOneWidget);
    });

    testWidgets('open the discounted orders of the same period', (tester) async {
      // Arrange
      stub(summary);
      await openTheReport(tester);

      // Act
      await tester.tap(find.text('الخصومات'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('discounts 2026-03-01 2026-03-31'), findsOneWidget);
    });
  });

  group('net profit', () {
    testWidgets('takes each running cost off gross profit, largest first', (tester) async {
      // Arrange
      stub(summary);

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('صافي الربح'), findsNWidgets(2)); // the heading and the result row
      expect(find.text('رواتب'), findsOneWidget);
      expect(find.text('-3,000'), findsOneWidget);
      expect(find.text('إيجار'), findsOneWidget);
      expect(find.text('-800'), findsOneWidget);
      expect(find.text('-3,800'), findsOneWidget);
      expect(find.text('3,200'), findsOneWidget);
      expect(find.text('هامش صافي الربح 29.1٪ · ▲ 60.0٪ عن الفترة السابقة'), findsOneWidget);
    });

    testWidgets('a period with no running costs says so', (tester) async {
      // Arrange
      stub(
        summary.copyWith(
          operatingExpenses: const PnlOperatingExpenses(lines: [], total: '0.00'),
          netProfit: '7000.00',
        ),
      );

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('لا مصاريف تشغيلية مسجّلة في هذه الفترة'), findsOneWidget);
    });

    testWidgets('is absent against a server that predates it', (tester) async {
      // Arrange
      stub(
        summary.copyWith(
          operatingExpenses: null,
          netProfit: null,
          ratios: null,
          previous: null,
          changes: null,
        ),
      );

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('صافي الربح'), findsNothing);
      expect(find.text('42 طلبية'), findsOneWidget);
      expect(find.textContaining('التغيّر مقارنةً'), findsNothing);
    });
  });
}
