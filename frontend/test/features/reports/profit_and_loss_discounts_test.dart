import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/features/reports/models/profit_and_loss_summary.dart';
import 'package:dayaa/features/reports/presentation/viewmodel/profit_and_loss_cubit.dart';
import 'package:dayaa/features/reports/presentation/views/profit_and_loss_page.dart';
import 'package:dayaa/features/reports/repositories/report_repository.dart';
import 'package:dayaa/features/reports/usecases/get_profit_and_loss.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Gross sales − discounts = net revenue, on «تفاصيل الإيراد».
///
/// **The discount is money that never came in**, so the report takes it off revenue before the
/// profit. The breakdown shows that step: what the orders were priced at, what was taken off,
/// and what is left, which is the «الإيراد» tile above.
///
/// **Nullable against an older server**, which sends neither the additional charge nor the
/// discount: the breakdown then draws the two rows it always drew.
///
/// Arrange - Act - Assert throughout.
class _MockReportRepository extends Mock implements ReportRepository {}

void main() {
  late _MockReportRepository reports;

  const summary = ProfitAndLossSummary(
    period: PnlPeriod(from: '2026-03-01', to: '2026-03-31'),
    revenue: PnlRevenue(
      product: '12450.00',
      service: '300.00',
      additional: '150.00',
      gross: '12900.00',
      discount: '1265.00',
      total: '11635.00',
    ),
    costOfGoodsSold: PnlCostOfGoodsSold(
      material: '4000.00',
      labor: '900.00',
      overhead: '350.00',
      total: '5250.00',
    ),
    grossProfit: '6385.00',
    cashCollected: '9100.00',
    ordersRecognized: 12,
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
      home: ProfitAndLossPage(),
    ),
  );

  Future<void> openTheReport(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(430 * 3, 1400 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
  }

  group('the payload', () {
    test('reads the additional charge, gross sales and the discount', () {
      // Arrange
      const json = {
        'period': {'from': '2026-03-01', 'to': '2026-03-31'},
        'revenue': {
          'product': '12450.00',
          'service': '300.00',
          'additional': '150.00',
          'gross': '12900.00',
          'discount': '1265.00',
          'total': '11635.00',
        },
        'cost_of_goods_sold': {
          'material': '4000.00',
          'labor': '900.00',
          'overhead': '350.00',
          'total': '5250.00',
        },
        'gross_profit': '6385.00',
        'cash_collected': '9100.00',
        'orders_recognized': 12,
      };

      // Act
      final parsed = ProfitAndLossSummary.fromJson(json);

      // Assert
      expect(parsed.revenue.additional, '150.00');
      expect(parsed.revenue.gross, '12900.00');
      expect(parsed.revenue.discount, '1265.00');
      expect(parsed.revenue.total, '11635.00');
    });

    test('a server that predates them still parses', () {
      // Arrange
      const json = {
        'period': {'from': '2026-03-01', 'to': '2026-03-31'},
        'revenue': {'product': '12450.00', 'service': '300.00', 'total': '12750.00'},
        'cost_of_goods_sold': {
          'material': '4000.00',
          'labor': '900.00',
          'overhead': '350.00',
          'total': '5250.00',
        },
        'gross_profit': '7500.00',
        'cash_collected': '9100.00',
        'orders_recognized': 12,
      };

      // Act
      final parsed = ProfitAndLossSummary.fromJson(json);

      // Assert
      expect(parsed.revenue.additional, isNull);
      expect(parsed.revenue.gross, isNull);
      expect(parsed.revenue.discount, isNull);
    });
  });

  group('the revenue breakdown', () {
    testWidgets('walks from gross sales through the discount to net revenue', (tester) async {
      // Arrange
      stub(summary);

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('التكلفة الإضافية'), findsOneWidget);
      expect(find.text('150'), findsOneWidget);
      expect(find.text('إجمالي المبيعات'), findsOneWidget);
      expect(find.text('12,900'), findsOneWidget);
      expect(find.text('الخصومات'), findsOneWidget);
      expect(find.text('-1,265'), findsOneWidget);
      expect(find.text('صافي الإيراد'), findsOneWidget);
      // Once in the «الإيراد» tile and once at the foot of the breakdown.
      expect(find.text('11,635'), findsNWidgets(2));
    });

    testWidgets('a period with no discount still draws the row, at zero', (tester) async {
      // Arrange
      stub(
        summary.copyWith(
          revenue: const PnlRevenue(
            product: '300.00',
            service: '0.00',
            additional: '0.00',
            gross: '300.00',
            discount: '0.00',
            total: '300.00',
          ),
        ),
      );

      // Act
      await openTheReport(tester);

      // Assert — and never as «-0».
      expect(find.text('الخصومات'), findsOneWidget);
      expect(find.text('-0'), findsNothing);
    });

    testWidgets('against an older server, only the two rows it always had', (tester) async {
      // Arrange
      stub(
        summary.copyWith(
          revenue: const PnlRevenue(product: '12450.00', service: '300.00', total: '12750.00'),
        ),
      );

      // Act
      await openTheReport(tester);

      // Assert
      expect(find.text('المنتجات'), findsOneWidget);
      expect(find.text('التصميم'), findsOneWidget);
      expect(find.text('الخصومات'), findsNothing);
      expect(find.text('صافي الإيراد'), findsNothing);
    });
  });
}
