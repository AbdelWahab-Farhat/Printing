import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/carrier/usecases/release_shipment.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/status_undo_plan.dart';
import 'package:dayaa/features/orders/models/status_undo_result.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_invoice_cubit.dart';
import 'package:dayaa/features/orders/presentation/views/order_detail_page.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/archive_order.dart';
import 'package:dayaa/features/orders/usecases/confirm_deposit_receipt.dart';
import 'package:dayaa/features/orders/usecases/confirm_ready_message.dart';
import 'package:dayaa/features/orders/usecases/get_order.dart';
import 'package:dayaa/features/orders/usecases/manage_order_designs.dart';
import 'package:dayaa/features/orders/usecases/undo_order_status.dart';
import 'package:dayaa/features/orders/usecases/update_order_invoice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «تراجع إلى «X»» — one arm on the dial for every status (decision ١١), replacing «تراجع عن
/// الإلغاء / التسوية / التسليم». The arm is named with its destination; the dialog says what is
/// reversed, asks what must be answered, and sends nothing until it has a reason and every answer.
///
/// Arrange - Act - Assert throughout.
class _MockOrderRepository extends Mock implements OrderRepository {}

class _MockCarrierRepository extends Mock implements CarrierRepository {}

/// The plan for undoing «جاهزة للطباعة» after the press started: one number question.
const _askingPlan = StatusUndoPlan(
  from: 'ready_to_print',
  fromLabel: 'جاهزة للطباعة',
  to: 'preparing',
  toLabel: 'بانتظار التجهيز',
  effects: ['يرجع 300 كيس من «كيس 25×35» إلى «المخزن الرئيسي».'],
  warnings: ['ما طُبع يُسجَّل هالكاً ولا يعود إلى المخزن.'],
  questions: [
    UndoQuestion(
      key: 'printed.14',
      kind: UndoQuestionKind.number,
      label: 'كم طُبع من «كيس 25×35»؟',
      unit: 'كيس',
      max: '300.000',
    ),
  ],
);

void main() {
  late _MockOrderRepository repository;

  setUpAll(() => registerFallbackValue(<String, Object>{}));

  Order order({
    OrderStatus status = OrderStatus.readyToPrint,
    String statusLabel = 'جاهزة للطباعة',
    OrderStatus? undoTo = OrderStatus.preparing,
    String? undoToLabel = 'بانتظار التجهيز',
    DateTime? deletedAt,
  }) => Order(
    id: 55,
    code: '55',
    status: status,
    statusLabel: statusLabel,
    isFinal: status == OrderStatus.cancelled || status == OrderStatus.settled,
    customerId: 10,
    cityId: 1,
    designSource: 'customer',
    cityName: 'طرابلس',
    fulfilmentTypeLabel: 'استلام مكتب',
    isOfficePickup: true,
    designSourceLabel: 'من الزبون',
    itemsTotal: '60.00',
    designFee: '0.00',
    deliveryPrice: '0.00',
    discount: '0.00',
    grandTotal: '60.00',
    remainingAmount: '30.00',
    paymentStatusLabel: 'مدفوعة جزئياً',
    undoStatusTo: undoTo,
    undoStatusToLabel: undoToLabel,
    deletedAt: deletedAt,
  );

  Future<void> sign(Order answer) async {
    await Injector.reset();

    repository = _MockOrderRepository();
    when(() => repository.order(55)).thenAnswer((_) async => Right(answer));

    sl
      ..registerSingleton<Session>(
        Session()
          ..adopt(
            const AuthUser(
              id: 1,
              name: 'عبدالوهاب',
              phone: '0911234567',
              permissions: ['orders.view', 'orders.payments.view'],
            ),
          ),
      )
      ..registerLazySingleton<UpdateOrderInvoice>(() => UpdateOrderInvoice(repository))
      ..registerLazySingleton<LodgeOrder>(() => LodgeOrder(_MockCarrierRepository()))
      ..registerLazySingleton<ResendCarrierShipment>(
        () => ResendCarrierShipment(_MockCarrierRepository()),
      )
      ..registerLazySingleton<DeleteCarrierShipment>(
        () => DeleteCarrierShipment(_MockCarrierRepository()),
      )
      ..registerLazySingleton<UnlinkCarrierShipment>(
        () => UnlinkCarrierShipment(_MockCarrierRepository()),
      )
      ..registerFactoryParam<OrderInvoiceCubit, Order, void>(
        (order, _) =>
            OrderInvoiceCubit(order: order, updateInvoice: sl<UpdateOrderInvoice>()),
      )
      ..registerFactoryParam<OrderDetailCubit, int, void>(
        (orderId, _) => OrderDetailCubit(
          orderId: orderId,
          getOrder: GetOrder(repository),
          addDesign: AddOrderDesign(repository),
          reviewDesign: ReviewOrderDesign(repository),
          previewStatusUndo: PreviewStatusUndo(repository),
          undoOrderStatus: UndoOrderStatus(repository),
          deleteOrder: DeleteOrder(repository),
          restoreOrder: RestoreOrder(repository),
          confirmReadyMessage: ConfirmReadyMessage(repository),
          confirmReturnMessage: ConfirmReturnMessage(repository),
          confirmVendorMessage: ConfirmVendorMessage(repository),
          confirmDepositReceipt: ConfirmDepositReceipt(repository),
        ),
      );
  }

  /// A phone-sized surface, because some claims here are about what is absent.
  Future<void> open(WidgetTester tester, Order answer) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await sign(answer);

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
          home: OrderDetailPage(orderId: 55),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTheDial(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton).last);
    await tester.pumpAndSettle();
  }

  /// Opens the dial and taps the undo arm, with [plan] as the server's answer.
  Future<void> openTheUndo(WidgetTester tester, StatusUndoPlan plan) async {
    when(() => repository.previewStatusUndo(55)).thenAnswer((_) async => Right(plan));
    await openTheDial(tester);
    await tester.tap(find.text('تراجع إلى «بانتظار التجهيز»'));
    await tester.pumpAndSettle();
  }

  Finder confirmButton() => find.widgetWithText(TextButton, 'تراجع إلى «بانتظار التجهيز»');

  bool isEnabled(WidgetTester tester, Finder button) =>
      tester.widget<TextButton>(button).onPressed != null;

  tearDown(Injector.reset);

  group('the arm', () {
    for (final (status, label) in [
      (OrderStatus.readyToPrint, 'جاهزة للطباعة'),
      (OrderStatus.delivered, 'تم الاستلام'),
      (OrderStatus.settled, 'تم التسوية'),
      (OrderStatus.cancelled, 'إلغاء تام'),
    ]) {
      testWidgets('«$label» offers one undo, named with where it lands', (tester) async {
        // Arrange
        await open(tester, order(status: status, statusLabel: label));

        // Act
        await openTheDial(tester);

        // Assert
        expect(find.text('تراجع إلى «بانتظار التجهيز»'), findsOneWidget);
        expect(find.textContaining('تراجع عن الإلغاء'), findsNothing);
        expect(find.textContaining('تراجع عن التسوية'), findsNothing);
        expect(find.textContaining('تراجع عن التسليم'), findsNothing);
      });
    }

    testWidgets('no destination from the server, no arm', (tester) async {
      // Arrange — this reader lacks `orders.status.undo`
      await open(tester, order(undoTo: null, undoToLabel: null));

      // Act
      await openTheDial(tester);

      // Assert
      expect(find.textContaining('تراجع إلى'), findsNothing);
    });

    testWidgets('an archived order offers no undo, whatever the server named', (tester) async {
      // Arrange — every write on a trashed order is a 404
      await open(
        tester,
        order(status: OrderStatus.cancelled, statusLabel: 'إلغاء تام', deletedAt: DateTime(2026, 9, 10)),
      );

      // Act
      await openTheDial(tester);

      // Assert
      expect(find.textContaining('تراجع إلى'), findsNothing);
    });

    testWidgets('the page itself carries no undo button — only the dial does', (tester) async {
      // Arrange — a cancelled order used to have «تراجع عن الإلغاء» under the customer card

      // Act
      await open(tester, order(status: OrderStatus.cancelled, statusLabel: 'إلغاء تام'));

      // Assert
      expect(find.textContaining('تراجع عن الإلغاء'), findsNothing);
      expect(find.textContaining('تراجع إلى'), findsNothing);
    });
  });

  group('the dialog', () {
    testWidgets('it shows what the server said will be reversed, and sends nothing yet', (
      tester,
    ) async {
      // Arrange
      await open(tester, order());

      // Act
      await openTheUndo(tester, _askingPlan);

      // Assert
      expect(find.textContaining('يرجع 300 كيس'), findsOneWidget);
      expect(find.textContaining('ما طُبع يُسجَّل هالكاً'), findsOneWidget);
      expect(find.text('كم طُبع من «كيس 25×35»؟'), findsOneWidget);
      verify(() => repository.previewStatusUndo(55)).called(1);
      verifyNever(
        () => repository.undoStatus(
          any(),
          fromStatus: any(named: 'fromStatus'),
          reason: any(named: 'reason'),
          answers: any(named: 'answers'),
        ),
      );
    });

    testWidgets('a refused plan says why and offers nothing to confirm', (tester) async {
      // Arrange
      await open(tester, order());

      // Act
      await openTheUndo(
        tester,
        const StatusUndoPlan(
          from: 'ready_to_print',
          fromLabel: 'جاهزة للطباعة',
          refusal: 'حركة قديمة — لا يُعرف ما سحبته',
        ),
      );

      // Assert
      expect(find.text('حركة قديمة — لا يُعرف ما سحبته'), findsOneWidget);
      expect(confirmButton(), findsNothing);
    });

    testWidgets('confirm stays off until the reason and every answer are in', (tester) async {
      // Arrange
      await open(tester, order());
      await openTheUndo(tester, _askingPlan);
      final fields = find.byType(TextField);

      // Act + Assert — nothing typed
      expect(isEnabled(tester, confirmButton()), isFalse);

      // Only the reason
      await tester.enterText(fields.last, 'سُحبت بالخطأ');
      await tester.pump();
      expect(isEnabled(tester, confirmButton()), isFalse);

      // A quantity above what was drawn
      await tester.enterText(fields.first, '301');
      await tester.pump();
      expect(isEnabled(tester, confirmButton()), isFalse);
      expect(find.textContaining('أدخل رقماً من ٠ إلى'), findsOneWidget);

      // A quantity in range
      await tester.enterText(fields.first, '120');
      await tester.pump();
      expect(isEnabled(tester, confirmButton()), isTrue);
    });

    testWidgets('it sends the status it saw, the reason and the answer in western digits', (
      tester,
    ) async {
      // Arrange
      await open(tester, order());
      when(
        () => repository.undoStatus(
          55,
          fromStatus: any(named: 'fromStatus'),
          reason: any(named: 'reason'),
          answers: any(named: 'answers'),
        ),
      ).thenAnswer(
        (_) async => Right(
          StatusUndoResult(
            order: order(status: OrderStatus.preparing, statusLabel: 'بانتظار التجهيز'),
            message: 'تم التراجع عن «جاهزة للطباعة»، وأُعيدت الطلبية إلى «بانتظار التجهيز»',
          ),
        ),
      );
      await openTheUndo(tester, _askingPlan);
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '١٢٠');
      await tester.enterText(fields.last, 'سُحبت بالخطأ');
      await tester.pump();

      // Act
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();

      // Assert
      verify(
        () => repository.undoStatus(
          55,
          fromStatus: 'ready_to_print',
          reason: 'سُحبت بالخطأ',
          answers: const {'printed.14': '120'},
        ),
      ).called(1);
      expect(find.byType(AlertDialog), findsNothing);
      // The server's sentence, not one composed here.
      expect(
        find.text('تم التراجع عن «جاهزة للطباعة»، وأُعيدت الطلبية إلى «بانتظار التجهيز»'),
        findsOneWidget,
      );

      // Let the snackbar's own timer and exit animation finish before the tree is torn down.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('a parcel Nawris would not delete is said as a warning, in its own words', (
      tester,
    ) async {
      // Arrange — the undo went through; the carrier refused its half.
      const sentence = 'تم التراجع، لكن تعذّر حذف شحنة النورس 4988883 — ما زالت لديهم';
      await open(tester, order());
      when(
        () => repository.undoStatus(
          55,
          fromStatus: any(named: 'fromStatus'),
          reason: any(named: 'reason'),
          answers: any(named: 'answers'),
        ),
      ).thenAnswer(
        (_) async => Right(
          StatusUndoResult(
            order: order(status: OrderStatus.ready, statusLabel: 'جاهزة'),
            message: sentence,
            parcelLeftAtCarrier: true,
          ),
        ),
      );
      await openTheUndo(tester, _askingPlan);
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '0');
      await tester.enterText(fields.last, 'خطأ في الإرسال');
      await tester.pump();

      // Act
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text(sentence), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      // Let the snackbar's own timer and exit animation finish before the tree is torn down.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('an answer the server refused is shown under its question, dialog open', (
      tester,
    ) async {
      // Arrange
      await open(tester, order());
      when(
        () => repository.undoStatus(
          55,
          fromStatus: any(named: 'fromStatus'),
          reason: any(named: 'reason'),
          answers: any(named: 'answers'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'أجب عن أسئلة التراجع أولاً',
            statusCode: 422,
            fieldErrors: {
              'answers.printed.14': ['مطلوب: كم طُبع من «كيس 25×35»؟'],
            },
          ),
        ),
      );
      await openTheUndo(tester, _askingPlan);
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '0');
      await tester.enterText(fields.last, 'بالخطأ');
      await tester.pump();

      // Act
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('مطلوب: كم طُبع من «كيس 25×35»؟'), findsOneWidget);
    });

    testWidgets('a refusal with no box closes the dialog and is said on the page', (
      tester,
    ) async {
      // Arrange
      await open(tester, order());
      when(
        () => repository.undoStatus(
          55,
          fromStatus: any(named: 'fromStatus'),
          reason: any(named: 'reason'),
          answers: any(named: 'answers'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'تغيّرت حالة الطلبية إلى «قيد الطباعة» قبل التراجع',
            statusCode: 422,
          ),
        ),
      );
      await openTheUndo(tester, _askingPlan);
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '0');
      await tester.enterText(fields.last, 'بالخطأ');
      await tester.pump();

      // Act
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();

      // Assert — the order on screen is untouched
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('تغيّرت حالة الطلبية'), findsOneWidget);
      expect(find.text('جاهزة للطباعة'), findsWidgets);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('a choice has nothing picked until somebody picks', (tester) async {
      // Arrange — decision ١٩: the money question has no default
      await open(tester, order());
      await openTheUndo(
        tester,
        const StatusUndoPlan(
          from: 'ready_to_print',
          fromLabel: 'جاهزة للطباعة',
          to: 'preparing',
          toLabel: 'بانتظار التجهيز',
          questions: [
            UndoQuestion(
              key: 'payment',
              kind: UndoQuestionKind.choice,
              label: 'المبلغ 50 د.ل سُجّل مع هذه الخطوة',
              options: [
                UndoQuestionOption(value: 'keep', label: 'استُلم لهذه الطلبية — يبقى'),
                UndoQuestionOption(value: 'reverse', label: 'سُجّل خطأً — يُعكس'),
              ],
            ),
          ],
        ),
      );
      await tester.enterText(find.byType(TextField).last, 'بالخطأ');
      await tester.pump();

      // Act + Assert
      expect(isEnabled(tester, confirmButton()), isFalse);

      await tester.tap(find.text('سُجّل خطأً — يُعكس'));
      await tester.pump();

      expect(isEnabled(tester, confirmButton()), isTrue);
    });
  });
}
