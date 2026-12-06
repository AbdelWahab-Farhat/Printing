import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/status_undo_plan.dart';
import 'package:dayaa/features/orders/models/status_undo_result.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/repositories/order_repository_impl.dart';
import 'package:dayaa/features/orders/usecases/archive_order.dart';
import 'package:dayaa/features/orders/usecases/confirm_deposit_receipt.dart';
import 'package:dayaa/features/orders/usecases/confirm_ready_message.dart';
import 'package:dayaa/features/orders/usecases/get_order.dart';
import 'package:dayaa/features/orders/usecases/manage_order_designs.dart';
import 'package:dayaa/features/orders/usecases/undo_order_status.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «تراجع عن الحالة» from the wire up to the screen's Cubit. ORDER-STATUS-UNDO.md.
///
/// - **The request carries no destination**: the server reads it off the timeline. What it does
///   carry is `from_status`, so an order that moved meanwhile is refused.
/// - **The plan is the server's**: every sentence and question parses as sent.
/// - **The response replaces the order** rather than triggering a re-read.
///
/// Arrange - Act - Assert throughout.
class _MockOrderRepository extends Mock implements OrderRepository {}

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.answer, {this.message = 'تم', this.meta});

  final Map<String, dynamic> answer;
  final String message;
  final Map<String, dynamic>? meta;
  String? path;
  String? method;
  List<int>? body;

  String get text => utf8.decode(body ?? const []);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    path = options.path;
    method = options.method;

    if (requestStream != null) {
      body = (await requestStream.toList()).expand((chunk) => chunk).toList();
    }

    return ResponseBody.fromString(
      jsonEncode({'status': true, 'message': message, 'data': answer, 'meta': ?meta}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// An order standing in «جاهزة للطباعة», one step back from «بانتظار التجهيز».
const _orderJson = <String, dynamic>{
  'id': 9,
  'code': '1225',
  'status': 'ready_to_print',
  'status_label': 'جاهزة للطباعة',
  'is_final': false,
  'is_closed': false,
  'available_transitions': <Object>[],
  'undo_status_to': 'preparing',
  'undo_status_to_label': 'بانتظار التجهيز',
  'customer_id': 1,
  'city_id': 1,
  'design_source': 'none',
  'city_name': 'طرابلس',
  'fulfilment_type_label': 'إستلام مكتب',
  'is_office_pickup': true,
  'design_source_label': 'بدون تصميم',
  'items_total': '650.00',
  'design_fee': '0.00',
  'delivery_price': '0.00',
  'discount': '0.00',
  'grand_total': '650.00',
};

/// The plan exactly as `StatusUndoPlan::toArray()` shapes it.
const _planJson = <String, dynamic>{
  'from': 'ready_to_print',
  'from_label': 'جاهزة للطباعة',
  'to': 'preparing',
  'to_label': 'بانتظار التجهيز',
  'effects': ['يرجع 300 كيس من «كيس 25×35» إلى «المخزن الرئيسي».'],
  'warnings': ['الطلبية دخلت «قيد الطباعة» بعد السحب — ما طُبع يُسجَّل هالكاً ولا يعود إلى المخزن.'],
  'questions': [
    {
      'key': 'printed.14',
      'kind': 'number',
      'label': 'كم طُبع من «كيس 25×35»؟',
      'hint': 'اكتب ٠ إن لم يُطبع شيء.',
      'options': <Object>[],
      'unit': 'كيس',
      'max': '300.000',
    },
    {
      'key': 'scrap.3',
      'kind': 'choice',
      'label': 'هالك «كيس 25×35»: 20 كيس',
      'hint': null,
      'options': [
        {'value': 'keep', 'label': 'يبقى خسارة'},
        {'value': 'reverse', 'label': 'أُدخل خطأً — يُعكس ويرجع إلى المخزن'},
      ],
      'unit': null,
      'max': null,
    },
    {
      'key': 'still_has_printed',
      'kind': 'yes_no',
      'label': 'هل ما زالت عندك الأكياس المطبوعة؟',
      'hint': null,
      'options': <Object>[],
      'unit': null,
      'max': null,
    },
  ],
  'refusal': null,
};

void main() {
  group('the wire', () {
    OrderRepositoryImpl repositoryAnswering(_CapturingAdapter adapter) => OrderRepositoryImpl(
      Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'))..httpClientAdapter = adapter,
    );

    test('the preview is a GET on the order\'s undo-status path', () async {
      // Arrange
      final adapter = _CapturingAdapter(_planJson);

      // Act
      final result = await repositoryAnswering(adapter).previewStatusUndo(9);

      // Assert
      expect(adapter.method, 'GET');
      expect(adapter.path, '/orders/9/undo-status');
      expect(result.isRight(), isTrue);
    });

    test('the undo posts the status it saw, the reason and the answers — and no destination', () async {
      // Arrange
      final adapter = _CapturingAdapter(_orderJson);

      // Act
      await UndoOrderStatus(repositoryAnswering(adapter))(
        9,
        fromStatus: 'ready_to_print',
        reason: '  سُحبت بالخطأ  ',
        answers: const {'printed.14': '120', 'scrap.3': 'keep', 'still_has_printed': true},
      );

      // Assert — trimmed by the use case; a `status` or `to` key here would be the bug.
      expect(adapter.method, 'POST');
      expect(adapter.path, '/orders/9/undo-status');
      expect(jsonDecode(adapter.text), {
        'from_status': 'ready_to_print',
        'reason': 'سُحبت بالخطأ',
        'answers': {'printed.14': '120', 'scrap.3': 'keep', 'still_has_printed': true},
      });
    });

    test('an undo that asked nothing sends no answers key', () async {
      // Arrange — PHP reads `{}` and `[]` alike; leaving it out is the unambiguous empty.
      final adapter = _CapturingAdapter(_orderJson);

      // Act
      await UndoOrderStatus(repositoryAnswering(adapter))(
        9,
        fromStatus: 'office_pickup',
        reason: 'بالخطأ',
      );

      // Assert
      expect(jsonDecode(adapter.text), {'from_status': 'office_pickup', 'reason': 'بالخطأ'});
    });

    test('the order that comes back is the one the screen shows', () async {
      // Arrange
      final adapter = _CapturingAdapter(
        Map<String, dynamic>.from(_orderJson)
          ..['status'] = 'preparing'
          ..['status_label'] = 'بانتظار التجهيز',
      );

      // Act
      final result = await repositoryAnswering(adapter).undoStatus(
        9,
        fromStatus: 'ready_to_print',
        reason: 'بالخطأ',
        answers: const {},
      );

      // Assert
      expect(
        result.getOrElse(() => throw StateError('refused')).order.status,
        OrderStatus.preparing,
      );
    });

    test('the server sentence comes back, and a parcel left at Nawris is flagged', () async {
      // Arrange — the undo went through, the carrier refused its half.
      final adapter = _CapturingAdapter(
        _orderJson,
        message: 'تم التراجع، لكن تعذّر حذف شحنة النورس 4988883',
        meta: const {'parcel_left_at_carrier': true},
      );

      // Act
      final result = await repositoryAnswering(adapter).undoStatus(
        9,
        fromStatus: 'out_for_delivery',
        reason: 'بالخطأ',
        answers: const {},
      );

      // Assert
      final done = result.getOrElse(() => throw StateError('refused'));
      expect(done.message, 'تم التراجع، لكن تعذّر حذف شحنة النورس 4988883');
      expect(done.parcelLeftAtCarrier, isTrue);
    });

    test('an undo with no meta is not a parcel left behind', () async {
      // Arrange — every undo but «جاري التوصيل» sends no meta at all.
      final adapter = _CapturingAdapter(_orderJson);

      // Act
      final result = await repositoryAnswering(adapter).undoStatus(
        9,
        fromStatus: 'ready_to_print',
        reason: 'بالخطأ',
        answers: const {},
      );

      // Assert
      expect(result.getOrElse(() => throw StateError('refused')).parcelLeftAtCarrier, isFalse);
    });
  });

  group('the plan', () {
    test('every sentence and question is read as the server sent it', () {
      // Act
      final plan = StatusUndoPlan.fromJson(_planJson);

      // Assert
      expect(plan.from, 'ready_to_print');
      expect(plan.toLabel, 'بانتظار التجهيز');
      expect(plan.effects, hasLength(1));
      expect(plan.warnings, hasLength(1));
      expect(plan.isRefused, isFalse);
      expect(plan.questions.map((question) => question.kind), [
        UndoQuestionKind.number,
        UndoQuestionKind.choice,
        UndoQuestionKind.yesNo,
      ]);
      expect(plan.questions.first.unit, 'كيس');
      expect(plan.questions.first.max, '300.000');
      expect(plan.questions[1].options.map((option) => option.value), ['keep', 'reverse']);
    });

    test('a refused plan carries the sentence and no destination', () {
      // Act
      final plan = StatusUndoPlan.fromJson({
        'from': 'out_for_delivery',
        'from_label': 'جاري التوصيل',
        'to': null,
        'to_label': null,
        'effects': <Object>[],
        'warnings': <Object>[],
        'questions': <Object>[],
        'refusal': 'للطلبية طرد مفتوح لدى نورس',
      });

      // Assert
      expect(plan.isRefused, isTrue);
      expect(plan.to, isNull);
    });

    test('a question kind this build has never heard of still parses', () {
      // Act
      final question = UndoQuestion.fromJson(const {
        'key': 'future.1',
        'kind': 'slider',
        'label': 'سؤال جديد',
      });

      // Assert — the dialog refuses to send it rather than the payload failing to parse
      expect(question.kind, UndoQuestionKind.unknown);
    });
  });

  group('the model', () {
    test('an order names where one step back would land', () {
      // Act
      final order = Order.fromJson(Map<String, dynamic>.from(_orderJson));

      // Assert
      expect(order.undoStatusTo, OrderStatus.preparing);
      expect(order.undoStatusToLabel, 'بانتظار التجهيز');
      expect(order.canUndoStatus, isTrue);
    });

    test('no destination from the server means no undo on offer', () {
      // Act
      final order = Order.fromJson(
        Map<String, dynamic>.from(_orderJson)
          ..['undo_status_to'] = null
          ..['undo_status_to_label'] = null,
      );

      // Assert
      expect(order.canUndoStatus, isFalse);
    });

    test('an archived order is offered no undo, whatever the server named', () {
      // Act — every write on a trashed order is a 404
      final order = Order.fromJson(
        Map<String, dynamic>.from(_orderJson)..['deleted_at'] = '2026-11-30T10:00:00Z',
      );

      // Assert
      expect(order.canUndoStatus, isFalse);
    });
  });

  group('the cubit', () {
    late _MockOrderRepository repository;
    late OrderDetailCubit cubit;

    setUpAll(() => registerFallbackValue(<String, Object>{}));

    Order standing() => Order.fromJson(Map<String, dynamic>.from(_orderJson));

    Order undone() => Order.fromJson(
      Map<String, dynamic>.from(_orderJson)
        ..['status'] = 'preparing'
        ..['status_label'] = 'بانتظار التجهيز',
    );

    setUp(() {
      repository = _MockOrderRepository();
      cubit = OrderDetailCubit(
        orderId: 9,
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
      );
      when(() => repository.order(9)).thenAnswer((_) async => Right(standing()));
    });

    tearDown(() => cubit.close());

    test('the preview hands the plan back and leaves the order on screen as it was', () async {
      // Arrange
      when(
        () => repository.previewStatusUndo(9),
      ).thenAnswer((_) async => Right(StatusUndoPlan.fromJson(_planJson)));
      await cubit.load();

      // Act
      final result = await cubit.previewUndo();

      // Assert
      expect(result?.isRight(), isTrue);
      expect(cubit.state.order?.status, OrderStatus.readyToPrint);
      expect(cubit.state.isWorking, isFalse);
    });

    test('the answer replaces the order on screen, with no second fetch', () async {
      // Arrange
      when(
        () => repository.undoStatus(
          9,
          fromStatus: 'ready_to_print',
          reason: 'بالخطأ',
          answers: const {'printed.14': '0'},
        ),
      ).thenAnswer((_) async => Right(StatusUndoResult(order: undone(), message: 'تم التراجع')));
      await cubit.load();

      // Act
      final failure = await cubit.undoStatus(
        fromStatus: 'ready_to_print',
        reason: 'بالخطأ',
        answers: const {'printed.14': '0'},
      );

      // Assert
      expect(failure, isNull);
      expect(cubit.lastUndo?.message, 'تم التراجع');
      expect(cubit.state.order?.status, OrderStatus.preparing);
      expect(cubit.state.isWorking, isFalse);
      verify(() => repository.order(9)).called(1);
    });

    test('a refusal is handed back and the order is left exactly as it was', () async {
      // Arrange
      when(
        () => repository.undoStatus(
          9,
          fromStatus: any(named: 'fromStatus'),
          reason: any(named: 'reason'),
          answers: any(named: 'answers'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          Failure.server(message: 'تغيّرت حالة الطلبية إلى «قيد الطباعة» قبل التراجع'),
        ),
      );
      await cubit.load();

      // Act
      final failure = await cubit.undoStatus(
        fromStatus: 'ready_to_print',
        reason: 'بالخطأ',
        answers: const {},
      );

      // Assert
      expect(failure, isNotNull);
      expect(cubit.lastUndo, isNull);
      expect(cubit.state.order?.status, OrderStatus.readyToPrint);
      expect(cubit.state.isWorking, isFalse);
    });
  });
}
