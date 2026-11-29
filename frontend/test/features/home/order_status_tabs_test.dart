import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/order_status_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// «حالات الطلبات» on the home screen: «طلبات الحجز» beside «الطلبات الفورية».
///
/// Arrange - Act - Assert throughout.
void main() {
  const normal = [
    OrderStatusCount(status: 'pending', label: 'بانتظار المراجعة', count: 5),
    OrderStatusCount(status: 'rejected', label: 'مرفوض', count: 2),
  ];

  const instant = InstantBoard(
    statuses: [
      OrderStatusCount(status: 'new', label: 'جديدة', count: 3),
      OrderStatusCount(status: 'delivered', label: 'تم الاستلام', count: 1),
      OrderStatusCount(status: 'cancelled', label: 'إلغاء تام', count: 0),
      OrderStatusCount(status: 'settled', label: 'تم التسوية', count: 9),
    ],
  );

  Widget host({
    InstantBoard? board,
    ValueChanged<OrderStatusCount>? onOpenStatus,
    ValueChanged<OrderStatusCount>? onOpenInstantStatus,
  }) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: ListView(
            children: [
              OrderStatusTabs(
                statuses: normal,
                instant: board,
                onOpenStatus: onOpenStatus ?? (_) {},
                onOpenInstantStatus: onOpenInstantStatus ?? (_) {},
                onOpenLate: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('opens on «طلبات الحجز», which opens a normal status', (tester) async {
    // Arrange
    OrderStatusCount? opened;
    await tester.pumpWidget(host(board: instant, onOpenStatus: (s) => opened = s));

    // Act
    await tester.tap(find.text('بانتظار المراجعة'));
    await tester.pump();

    // Assert
    expect(find.text('حالات الطلبات'), findsOneWidget);
    expect(find.text('طلبات الحجز'), findsOneWidget);
    expect(find.text('الطلبات الفورية'), findsOneWidget);
    expect(find.text('مرفوض'), findsOneWidget);
    expect(find.text('جديدة'), findsNothing);
    expect(opened?.status, 'pending');
  });

  testWidgets('«الطلبات الفورية» shows every instant status, and opens them', (tester) async {
    // Arrange
    OrderStatusCount? opened;
    await tester.pumpWidget(host(board: instant, onOpenInstantStatus: (s) => opened = s));

    // Act
    await tester.tap(find.text('الطلبات الفورية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم التسوية'));
    await tester.pump();

    // Assert
    expect(find.text('جديدة'), findsOneWidget);
    expect(find.text('تم الاستلام'), findsOneWidget);
    expect(find.text('إلغاء تام'), findsOneWidget);
    expect(find.text('بانتظار المراجعة'), findsNothing);
    expect(opened?.status, 'settled');
  });

  testWidgets('without the instant board there are no tabs', (tester) async {
    // Arrange
    await tester.pumpWidget(host());

    // Act
    await tester.pump();

    // Assert
    expect(find.text('حالات الطلبات'), findsOneWidget);
    expect(find.text('بانتظار المراجعة'), findsOneWidget);
    expect(find.text('طلبات الحجز'), findsNothing);
    expect(find.byType(TabBar), findsNothing);
  });
}
