import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/features/orders/models/line_management.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/manage_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/views/order_manage_page.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// "Manage order lines" drawn from what the server described: its words, its units, its locks.
/// Nothing on this screen is decided in Dart, so these tests hand it a description and read the
/// screen back.
///
/// Arrange - Act - Assert throughout.
class _MockOrderRepository extends Mock implements OrderRepository {}

Order _order({bool available = true}) => Order.fromJson({
  'id': 7,
  'code': '7',
  'status': 'printing',
  'status_label': 'قيد الطباعة',
  'is_final': false,
  'customer_id': 5,
  'city_id': 3,
  'design_source': 'none',
  'city_name': 'طرابلس',
  'fulfilment_type_label': 'توصيل',
  'is_office_pickup': false,
  'design_source_label': 'بدون تصميم',
  'items_total': '442.50',
  'design_fee': '0.00',
  'delivery_price': '0.00',
  'discount': '0.00',
  'grand_total': '442.50',
  'manage_lines': {
    'available': available,
    'reason': available ? null : 'لا تُدار بنود طلبية «تم الاستلام»',
    'notices': [
      {
        'key': 'notice_price',
        'type': 'notice',
        'label': 'السعر',
        'hint': 'يتغيّر سعر الوحدة تلقائياً حسب الكمية، ويُعاد حساب الإجمالي',
      },
    ],
    'lines': [
      {
        'id': 11,
        'title': 'مطبوع — 25*35',
        'unit_price': '1.100',
        'line_total': '330.00',
        'fields': [
          {
            'key': 'lines.11.quantity',
            'type': 'number',
            'label': 'الكمية',
            'value': '300',
            'unit': 'قطعة',
            'locked': true,
            'lock_reason': 'بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي',
          },
          {
            'key': 'lines.11.stock_quantity',
            'type': 'number',
            'label': 'الكمية من المخزن (كجم)',
            'value': '15',
            'unit': 'كجم',
            'locked': !available,
            'hint': 'تصحيح ما خرج من المخزن فقط — الكمية لا تتغيّر',
          },
        ],
      },
      {
        'id': 12,
        'title': 'سادة — كيلو',
        'unit_price': '9.000',
        'line_total': '112.50',
        'fields': [
          {
            'key': 'lines.12.quantity',
            'type': 'number',
            'label': 'الكمية (كجم)',
            'value': '12.5',
            'unit': 'كجم',
            'locked': !available,
          },
          {
            'key': 'lines.12.stock_quantity',
            'type': 'number',
            'label': 'الكمية من المخزن (كجم)',
            'value': '12.5',
            'unit': 'كجم',
            'locked': true,
            'follows': 'lines.12.quantity',
            'hint': 'تتبع الكمية',
          },
        ],
      },
    ],
  },
});

void main() {
  late _MockOrderRepository repository;

  setUp(() async {
    await sl.reset();
    repository = _MockOrderRepository();
  });

  Future<void> pump(WidgetTester tester, Order order) async {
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
            body: BlocProvider(
              create: (_) => ManageOrderCubit(order: order, repository: repository),
              child: OrderManageForm(order: order),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('every box is drawn with the words and units the server sent', (tester) async {
    // Arrange & Act
    await pump(tester, _order());

    // Assert — "Quantity (kg)" for a line sold by weight, "Quantity" for one sold by the piece,
    // and the stock box in the shelf's unit on both.
    expect(find.text('الكمية (كجم)'), findsOneWidget);
    expect(find.text('الكمية'), findsOneWidget);
    expect(find.text('الكمية من المخزن (كجم)'), findsNWidgets(2));
    expect(find.text('مطبوع — 25*35'), findsOneWidget);
    expect(find.text('يتغيّر سعر الوحدة تلقائياً حسب الكمية، ويُعاد حساب الإجمالي'), findsOneWidget);
  });

  testWidgets('a locked box shows its figure and the reason it is locked', (tester) async {
    // Arrange & Act
    await pump(tester, _order());

    // Assert — read-only, holding its value, with the server's sentence under it.
    expect(find.text('بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي'), findsOneWidget);
    final locked = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('lines.11.quantity')),
        matching: find.byType(EditableText),
      ),
    );
    expect(locked.readOnly, isTrue);
    expect(locked.controller.text, '300');
  });

  testWidgets('a box that follows the quantity changes as the quantity is typed', (tester) async {
    // Arrange
    await pump(tester, _order());

    // Act
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('lines.12.quantity')),
        matching: find.byType(EditableText),
      ),
      '10',
    );
    await tester.pump();

    // Assert
    final mirror = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('lines.12.stock_quantity')),
        matching: find.byType(EditableText),
      ),
    );
    expect(mirror.controller.text, '10');
  });

  testWidgets('saving shows the server\'s old and new total before anything is written', (
    tester,
  ) async {
    // Arrange
    when(() => repository.previewLines(any(), answers: any(named: 'answers'))).thenAnswer(
      (_) async => Right(
        LineEditPreview.fromJson({
          'grand_total_before': '442.50',
          'grand_total_after': '420.00',
          'lines': [
            {
              'id': 12,
              'title': 'سادة — كيلو',
              'unit': 'كجم',
              'quantity_before': '12.500',
              'quantity_after': '10.000',
            },
          ],
        }),
      ),
    );
    await pump(tester, _order());
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('lines.12.quantity')),
        matching: find.byType(EditableText),
      ),
      '10',
    );
    await tester.pump();

    // Act
    await tester.tap(find.byKey(OrderManageForm.saveKey));
    await tester.pumpAndSettle();

    // Assert — the confirmation is open, and nothing has been saved yet.
    expect(find.textContaining('الإجمالي: من 442.5 إلى 420'), findsOneWidget);
    verifyNever(() => repository.manageLines(any(), answers: any(named: 'answers')));
  });

  testWidgets('a shut screen says why and offers no save', (tester) async {
    // Arrange & Act
    await pump(tester, _order(available: false));

    // Assert
    expect(find.text('لا تُدار بنود طلبية «تم الاستلام»'), findsOneWidget);
    expect(find.byKey(OrderManageForm.saveKey), findsNothing);
  });
}
