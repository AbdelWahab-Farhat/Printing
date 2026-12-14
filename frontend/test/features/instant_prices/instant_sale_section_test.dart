import 'package:bloc_test/bloc_test.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
import 'package:dayaa/features/instant_prices/presentation/widgets/instant_sale_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «البيع الفوري» as the counter employee sees it — reference mockup `1334033e`; spec §4, §5, §7,
/// §8 and tests 01, 02, 07, 13, 15, 16, 25, 26.
///
/// Arrange - Act - Assert throughout.
class _MockCubit extends MockCubit<InstantPricesState> implements InstantPricesCubit {}

void main() {
  late _MockCubit cubit;

  const counters = InstantBoard(
    canCreate: true,
    branches: [BranchRef(id: 1, name: 'مكتب قرجي')],
    statuses: [
      OrderStatusCount(status: 'new', label: 'جديدة', count: 3),
      OrderStatusCount(status: 'delivered', label: 'تم الاستلام', count: 5),
      OrderStatusCount(status: 'cancelled', label: 'إلغاء تام', count: 1),
    ],
  );

  InstantPriceSize size(int id, String label, int w, int h, String price, {String? previous}) =>
      InstantPriceSize(
        id: id,
        label: label,
        widthCm: w,
        heightCm: h,
        price: price,
        previousPrice: previous,
        availableQuantity: '10.000',
        isAvailable: true,
      );

  final uniform = InstantPriceProduct(
    id: 1,
    name: 'أكياس شحن سادة',
    unit: 'kilogram',
    unitLabel: 'سعر الكيلو',
    revisionId: 4,
    price: const PriceRange(min: '36.000', max: '36.000'),
    sizes: [
      size(1, 'صغير', 25, 35, '36.000'),
      size(2, 'متوسط', 35, 40, '36.000'),
      size(3, 'كبير', 45, 50, '36.000'),
      size(4, 'إكسترا', 50, 60, '36.000'),
    ],
  );

  Widget host({InstantBoard board = counters, VoidCallback? onNewOrder}) {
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
          body: SingleChildScrollView(
            child: BlocProvider<InstantPricesCubit>.value(
              value: cubit,
              child: InstantSaleSection(
                board: board,
                onNewOrder: onNewOrder ?? () {},
                onOpenStatus: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  void arrange(InstantPricesState state) => when(() => cubit.state).thenReturn(state);

  setUp(() {
    cubit = _MockCubit();
    when(() => cubit.refresh()).thenAnswer((_) async {});
  });

  testWidgets('one price for every size is said once, with the sizes under it', (tester) async {
    // Arrange — spec test 01.
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform])));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.text('البيع الفوري'), findsOneWidget);
    expect(find.text('36 د.ل'), findsOneWidget);
    expect(find.text('سعر الكيلو'), findsOneWidget);
    expect(find.text('سعر موحد لجميع المقاسات'), findsOneWidget);
    expect(find.text('25 × 35'), findsOneWidget);
    expect(find.text('إكسترا'), findsOneWidget);
    expect(find.text('تم الاطلاع على السعر الجديد'), findsNothing);
  });

  testWidgets('a changed price is struck through, with the alert and the read button', (
    tester,
  ) async {
    // Arrange — spec test 02.
    final changed = uniform.copyWith(
      previous: const PriceRange(min: '32.000', max: '32.000'),
      alert: 'تم تحديث السعر',
      needsAcknowledgement: true,
    );
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [changed])));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.text('تم تحديث السعر'), findsOneWidget);
    final struck = tester.widget<Text>(find.text('32 د.ل'));
    expect(struck.style?.decoration, TextDecoration.lineThrough);
    expect(find.text('36 د.ل'), findsOneWidget);
    expect(find.text('تم الاطلاع على السعر الجديد'), findsOneWidget);
  });

  testWidgets('tapping «تم الاطلاع» asks the cubit for that product', (tester) async {
    // Arrange
    final changed = uniform.copyWith(alert: 'تم تحديث السعر', needsAcknowledgement: true);
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [changed])));
    when(() => cubit.acknowledge(changed)).thenAnswer((_) async => null);
    await tester.pumpWidget(host());

    // Act
    await tester.tap(find.text('تم الاطلاع على السعر الجديد'));
    await tester.pump();

    // Assert
    verify(() => cubit.acknowledge(changed)).called(1);
  });

  testWidgets('prices by size show a range and each size its own price', (tester) async {
    // Arrange — spec §4.3, test 07; and a size with quantity breaks says «يبدأ من».
    final bySize = uniform.copyWith(
      price: const PriceRange(min: '36.000', max: '42.000'),
      sizes: [
        size(1, 'صغير', 25, 35, '36.000'),
        size(2, 'متوسط', 35, 40, '38.000').copyWith(tiered: true),
        size(3, 'كبير', 45, 50, '40.000', previous: '36.000'),
        size(4, 'إكسترا', 50, 60, '42.000'),
      ],
    );
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [bySize])));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.text('36–42 د.ل'), findsOneWidget);
    expect(find.text('السعر حسب المقاس'), findsOneWidget);
    expect(find.text('42 د.ل'), findsOneWidget);
    expect(find.text('يبدأ من 38'), findsOneWidget);
    expect(find.text('40 د.ل'), findsOneWidget);
  });

  testWidgets('new products and sizes are marked, and an empty shelf says so', (tester) async {
    // Arrange — spec tests 13 and 15.
    final product = uniform.copyWith(
      isNew: true,
      sizes: [
        size(1, 'صغير', 25, 35, '36.000').copyWith(isAvailable: false, availableQuantity: '0.000'),
        size(5, 'جامبو', 60, 70, '36.000').copyWith(isNew: true),
      ],
    );
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [product])));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.text('صنف جديد'), findsOneWidget);
    expect(find.text('مقاس جديد'), findsOneWidget);
    expect(find.text('غير متوفر'), findsOneWidget);
    expect(find.text('36 د.ل'), findsOneWidget);
  });

  testWidgets('out-of-date prices warn and stop a new order', (tester) async {
    // Arrange — spec test 16.
    var opened = false;
    arrange(
      InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform]), isStale: true),
    );
    await tester.pumpWidget(host(onNewOrder: () => opened = true));

    // Act
    await tester.tap(find.text('إنشاء طلب فوري'));
    await tester.pump();

    // Assert
    expect(find.text('الأسعار قد لا تكون محدثة'), findsOneWidget);
    expect(find.text('36 د.ل'), findsOneWidget);
    expect(opened, isFalse);
  });

  testWidgets('confirmed prices let the order be created', (tester) async {
    // Arrange
    var opened = false;
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform])));
    await tester.pumpWidget(host(onNewOrder: () => opened = true));

    // Act
    await tester.tap(find.text('إنشاء طلب فوري'));
    await tester.pump();

    // Assert
    expect(opened, isTrue);
  });

  testWidgets('no eligible product says so and stops a new order', (tester) async {
    // Arrange — spec test 26.
    var opened = false;
    arrange(const InstantPricesState.loaded(board: InstantPriceBoard()));
    await tester.pumpWidget(host(onNewOrder: () => opened = true));

    // Act
    await tester.tap(find.text('إنشاء طلب فوري'));
    await tester.pump();

    // Assert
    expect(find.text('لا توجد أصناف متاحة للبيع الفوري حالياً'), findsOneWidget);
    expect(opened, isFalse);
  });

  testWidgets('nothing known and no connection draws no price at all', (tester) async {
    // Arrange
    arrange(const InstantPricesState.failure(Failure.network(message: 'لا اتصال')));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.textContaining('د.ل'), findsNothing);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });

  testWidgets('only «جديدة» and «تم الاستلام» are counted under the button', (tester) async {
    // Arrange — owner's decision 1.
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform])));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.text('جديدة'), findsOneWidget);
    expect(find.text('تم الاستلام'), findsOneWidget);
    expect(find.text('إلغاء تام'), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('for a workshop manager, the prices alone — their own button and tabs stay', (
    tester,
  ) async {
    // Arrange — owner's call, 2026-12-02.
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform])));

    // Act
    await tester.pumpWidget(
      ScreenUtilInit(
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
            body: SingleChildScrollView(
              child: BlocProvider<InstantPricesCubit>.value(
                value: cubit,
                child: InstantSaleSection(
                  board: counters,
                  pricesOnly: true,
                  onNewOrder: () {},
                  onOpenStatus: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Assert
    expect(find.text('36 د.ل'), findsOneWidget);
    expect(find.text('إنشاء طلب فوري'), findsNothing);
    expect(find.text('جديدة'), findsNothing);
  });

  testWidgets(
    'without its counters it keeps the prices and the button, which still waits for confirmed prices',
    (tester) async {
      // Arrange — the redesigned home, where whoever runs the workshop reads the counters in the
      // board's «الطلبات الفورية» tab.
      arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform])));

      // Act
      await tester.pumpWidget(
        ScreenUtilInit(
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
              body: SingleChildScrollView(
                child: BlocProvider<InstantPricesCubit>.value(
                  value: cubit,
                  child: InstantSaleSection(
                    board: counters,
                    showCounters: false,
                    onNewOrder: () {},
                    onOpenStatus: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('36 د.ل'), findsOneWidget);
      expect(find.text('إنشاء طلب فوري'), findsOneWidget);
      expect(find.text('جديدة'), findsNothing);
      expect(find.text('تم الاستلام'), findsNothing);
    },
  );

  testWidgets('several products: the first open, the others folded', (tester) async {
    // Arrange — spec §4.2, test 06.
    final second = uniform.copyWith(id: 2, name: 'أكياس يد داخلية');
    arrange(InstantPricesState.loaded(board: InstantPriceBoard(products: [uniform, second])));

    // Act
    await tester.pumpWidget(host());

    // Assert
    expect(find.text('أكياس يد داخلية'), findsOneWidget);
    expect(find.text('صغير'), findsOneWidget, reason: 'only the first card shows its sizes');
    expect(find.text('إنشاء طلب فوري'), findsOneWidget);
  });
}
