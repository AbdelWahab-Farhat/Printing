import 'dart:convert';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/orders/models/line_management.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/manage_order_cubit.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/repositories/order_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// "Manage order lines": the screen remembers what was typed and sends what moved — and nothing
/// else. Every rule it follows is on the fields the server sent, so these tests hand it fields
/// and watch what travels back.
///
/// Arrange - Act - Assert throughout.
class _MockOrderRepository extends Mock implements OrderRepository {}

/// What the server sends as `manage_lines` for three lines, as JSON — so these tests also pin
/// the wire shape the model reads.
///
/// - 11: printed bags sold by the piece and weighed by the kilo, drawn at 50 kg.
/// - 12: plain bags sold and stocked by the kilo; the stock box follows the quantity.
/// - 13: a printed line after the press — its quantity locked, with the reason.
Map<String, dynamic> _manageLines() => {
  'available': true,
  'reason': null,
  'version': 'v1',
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
      'title': 'كيس — 25*35',
      'unit_price': '0.300',
      'line_total': '300.00',
      'fields': [
        {
          'key': 'lines.11.quantity',
          'type': 'number',
          'label': 'الكمية',
          'required': false,
          'min': 1,
          'whole': true,
          'value': '1000',
          'unit': 'قطعة',
          'locked': false,
        },
        {
          'key': 'lines.11.stock_quantity',
          'type': 'number',
          'label': 'الكمية من المخزن (كجم)',
          'required': false,
          'min': 0.001,
          'value': '50',
          'unit': 'كجم',
          'locked': false,
          'required_with': 'lines.11.quantity',
          'reset_with': 'lines.11.quantity',
        },
      ],
    },
    {
      'id': 12,
      'title': 'سادة — كيلو',
      'unit_price': '9.000',
      'line_total': '112.00',
      'fields': [
        {
          'key': 'lines.12.quantity',
          'type': 'number',
          'label': 'الكمية (كجم)',
          'value': '12.5',
          'unit': 'كجم',
          'locked': false,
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
    {
      'id': 13,
      'title': 'مطبوع — 30*40',
      'unit_price': '1.100',
      'line_total': '330.00',
      'fields': [
        {
          'key': 'lines.13.quantity',
          'type': 'number',
          'label': 'الكمية',
          'value': '300',
          'unit': 'قطعة',
          'locked': true,
          'lock_reason': 'بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي',
        },
        {
          'key': 'lines.13.stock_quantity',
          'type': 'number',
          'label': 'الكمية من المخزن (قطعة)',
          'value': '300',
          'unit': 'قطعة',
          'locked': true,
          'follows': 'lines.13.quantity',
        },
      ],
    },
  ],
};

Order _order({Map<String, dynamic>? manageLines}) => Order.fromJson({
  'id': 7,
  'code': '7',
  'status': 'ready_to_print',
  'status_label': 'جاهزة للطباعة',
  'is_final': false,
  'customer_id': 5,
  'city_id': 3,
  'design_source': 'none',
  'city_name': 'طرابلس',
  'fulfilment_type_label': 'توصيل',
  'is_office_pickup': false,
  'design_source_label': 'بدون تصميم',
  'items_total': '742.00',
  'design_fee': '0.00',
  'delivery_price': '0.00',
  'discount': '0.00',
  'grand_total': '742.00',
  'manage_lines': manageLines ?? _manageLines(),
});

void main() {
  late _MockOrderRepository repository;

  setUp(() {
    repository = _MockOrderRepository();
    when(
      () => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version')),
    ).thenAnswer((_) async => Right(_order()));
    // A refusal reads the order again; unless a test says otherwise it has not moved.
    when(() => repository.order(any())).thenAnswer((_) async => Right(_order()));
  });

  ManageOrderCubit cubit() => ManageOrderCubit(order: _order(), repository: repository);

  group('the wire', () {
    test('manage_lines is read into lines, boxes, locks and units', () {
      // Act
      final management = _order().manageLines!;

      // Assert
      expect(management.available, isTrue);
      expect(management.lines.map((line) => line.id), [11, 12, 13]);
      expect(management.notices.single.key, 'notice_price');

      final kilos = management.field('lines.12.quantity')!;
      expect(kilos.label, 'الكمية (كجم)');
      expect(kilos.unit, 'كجم');

      final mirror = management.field('lines.12.stock_quantity')!;
      expect(mirror.locked, isTrue);
      expect(mirror.follows, 'lines.12.quantity');

      final printed = management.field('lines.13.quantity')!;
      expect(printed.locked, isTrue);
      expect(printed.lockReason, 'بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي');
    });

    test('a box is sent under the path its key names', () {
      // Act
      final body = OrderRepositoryImpl.nestedByKey({
        'lines.11.quantity': '900',
        'lines.11.stock_quantity': '45',
        'lines.12.quantity': '10',
      });

      // Assert
      expect(body, {
        'lines': {
          '11': {'quantity': '900', 'stock_quantity': '45'},
          '12': {'quantity': '10'},
        },
      });
    });

    test('an order without the grant carries no manage_lines', () {
      // Act
      final order = Order.fromJson({..._order().toJson(), 'manage_lines': null});

      // Assert
      expect(order.manageLines, isNull);
    });
  });

  group('what travels', () {
    test('nothing moved, nothing to send', () {
      // Arrange
      final subject = cubit();

      // Assert
      expect(subject.changes, isEmpty);
      expect(subject.canSave, isFalse);
    });

    test('only the box that moved is sent, in western digits', () async {
      // Arrange
      final subject = cubit()..set('lines.12.quantity', '١٠٫٥');

      // Act
      await subject.save();

      // Assert — the quantity alone: the box that follows it is never sent.
      final sent =
          verify(
                () => repository.manageLines(7, answers: captureAny(named: 'answers'), version: 'v1'),
              ).captured.single
              as Map<String, String>;
      expect(sent, {'lines.12.quantity': '10.5'});
    });

    test('a box typed back to its old figure sends nothing', () {
      // Arrange
      final subject = cubit()
        ..set('lines.12.quantity', '10')
        ..set('lines.12.quantity', '12.50');

      // Assert
      expect(subject.changes, isEmpty);
    });

    test('a moved quantity empties the weight tied to it, and the save waits for a new one', () {
      // Arrange
      final subject = cubit()..set('lines.11.quantity', '500');

      // Assert — `reset_with` came down on the weight box; the screen applies it. The old 50 kg
      // was for 1,000 bags, so it is not sent back as if it were for 500.
      expect(subject.state.values['lines.11.stock_quantity'], '');
      expect(subject.changes, {'lines.11.quantity': '500'});
      expect(subject.canSave, isFalse);

      // Act
      subject.set('lines.11.stock_quantity', '25');

      // Assert
      expect(subject.changes, {'lines.11.quantity': '500', 'lines.11.stock_quantity': '25'});
      expect(subject.canSave, isTrue);
    });

    test('the quantity put back gives the weight its old figure back', () {
      // Arrange
      final subject = cubit()
        ..set('lines.11.quantity', '500')
        ..set('lines.11.quantity', '1000');

      // Assert
      expect(subject.state.values['lines.11.stock_quantity'], '50');
      expect(subject.changes, isEmpty);
    });

    test('a weight typed after the reset is kept while the quantity moves again', () {
      // Arrange
      final subject = cubit()
        ..set('lines.11.quantity', '500')
        ..set('lines.11.stock_quantity', '25')
        ..set('lines.11.quantity', '600');

      // Assert
      expect(subject.state.values['lines.11.stock_quantity'], '25');
    });

    test('an emptied weight beside a moved quantity holds the save back', () {
      // Arrange
      final subject = cubit()
        ..set('lines.11.quantity', '900')
        ..set('lines.11.stock_quantity', '');

      // Assert
      expect(subject.isComplete, isFalse);
      expect(subject.canSave, isFalse);
    });

    test('the weight alone can be saved', () async {
      // Arrange — the scale was misread; the quantity stays.
      final subject = cubit()..set('lines.11.stock_quantity', '48');

      // Act
      await subject.save();

      // Assert
      final sent =
          verify(
                () => repository.manageLines(7, answers: captureAny(named: 'answers'), version: 'v1'),
              ).captured.single
              as Map<String, String>;
      expect(sent, {'lines.11.stock_quantity': '48'});
      expect(subject.state.saved, isNotNull);
    });

    test('a locked box is never sent, whatever was typed into it', () {
      // Arrange
      final subject = cubit()..set('lines.13.quantity', '250');

      // Assert
      expect(subject.changes, isEmpty);
    });

    test('a box that follows another shows that one as it changes', () {
      // Arrange
      final subject = cubit()..set('lines.12.quantity', '10');
      final mirror = subject.state.management.field('lines.12.stock_quantity')!;

      // Assert
      expect(subject.valueOf(mirror), '10');
    });
  });

  group('what comes back', () {
    test('each refusal lands under the line id the server named', () async {
      // Arrange — three lines; the server refuses the weight of 11 and the quantity of 12.
      when(() => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version'))).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'البيانات المدخلة غير صحيحة',
            statusCode: 422,
            fieldErrors: {
              'lines.11.stock_quantity': ['الكمية من المخزن (كجم) مطلوب مع تغيير الكمية'],
              'lines.12.quantity': ['الكمية (كجم) لا يقل عن 1'],
            },
          ),
        ),
      );
      final subject = cubit()
        ..set('lines.11.quantity', '900')
        ..set('lines.11.stock_quantity', '45')
        ..set('lines.12.quantity', '0.5');

      // Act
      await subject.save();

      // Assert — by key, not by position: nothing under line 13.
      expect(subject.state.errors, {
        'lines.11.stock_quantity': 'الكمية من المخزن (كجم) مطلوب مع تغيير الكمية',
        'lines.12.quantity': 'الكمية (كجم) لا يقل عن 1',
      });
      expect(subject.state.formError, isNull);
      expect(subject.state.saved, isNull);
    });

    test('typing in a refused box clears its refusal only', () async {
      // Arrange
      when(() => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version'))).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'x',
            fieldErrors: {
              'lines.11.stock_quantity': ['a'],
              'lines.12.quantity': ['b'],
            },
          ),
        ),
      );
      final subject = cubit()..set('lines.12.quantity', '0.5');
      await subject.save();

      // Act
      subject.set('lines.12.quantity', '11');

      // Assert
      expect(subject.state.errors, {'lines.11.stock_quantity': 'a'});
    });

    test('a refusal about the whole form is shown once, above the lines', () async {
      // Arrange
      when(() => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version'))).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'x',
            fieldErrors: {
              'lines': ['الطلبية عند شركة الشحن: لا يمكن تغيير الإجمالي'],
            },
          ),
        ),
      );
      final subject = cubit()..set('lines.12.quantity', '10');

      // Act
      await subject.save();

      // Assert
      expect(subject.state.formError, 'الطلبية عند شركة الشحن: لا يمكن تغيير الإجمالي');
      expect(subject.state.errors, isEmpty);
    });

    test('a refusal under a locked box is shown above the lines, and the screen is read again', () async {
      // Arrange — the server refuses under line 13's quantity, which this screen draws locked;
      // reading the order again finds line 12 locked too now, at a new version.
      when(
        () => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version')),
      ).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'x',
            fieldErrors: {
              'lines.13.quantity': ['بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي'],
            },
          ),
        ),
      );
      // A plain JSON copy, as it would arrive, so it can be changed in place.
      final moved = jsonDecode(jsonEncode(_manageLines())) as Map<String, dynamic>;
      moved['version'] = 'v2';
      final plainQuantity =
          ((moved['lines'] as List<dynamic>)[1] as Map<String, dynamic>)['fields'] as List<dynamic>;
      (plainQuantity[0] as Map<String, dynamic>)
        ..['locked'] = true
        ..['lock_reason'] = 'الطلبية مع المندوب: لا يمكن تغيير الإجمالي';
      when(() => repository.order(7)).thenAnswer((_) async => Right(_order(manageLines: moved)));
      final subject = cubit()..set('lines.12.quantity', '10');

      // Act
      await subject.save();

      // Assert — the sentence is visible, nothing hides under a locked box, and the screen now
      // stands on the order as it is: line 12 locked, back to its figure, nothing to send.
      expect(subject.state.formError, 'بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي');
      expect(subject.state.errors, isEmpty);
      expect(subject.state.management.version, 'v2');
      expect(subject.state.values['lines.12.quantity'], '12.5');
      expect(subject.changes, isEmpty);
    });

    test('a save built on a stale screen says so and reads the order again', () async {
      // Arrange
      when(
        () => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version')),
      ).thenAnswer(
        (_) async => const Left(
          Failure.server(
            message: 'x',
            fieldErrors: {
              'version': ['تغيّرت الطلبية منذ فتح الشاشة — راجع البنود ثم احفظ من جديد'],
            },
          ),
        ),
      );
      final fresh = _manageLines()..['version'] = 'v3';
      when(() => repository.order(7)).thenAnswer((_) async => Right(_order(manageLines: fresh)));
      final subject = cubit()..set('lines.12.quantity', '10');

      // Act
      await subject.save();

      // Assert — the typed figure survives on a box still open, against the new version.
      expect(subject.state.formError, 'تغيّرت الطلبية منذ فتح الشاشة — راجع البنود ثم احفظ من جديد');
      expect(subject.state.management.version, 'v3');
      expect(subject.changes, {'lines.12.quantity': '10'});
    });

    test('the preview hands back the server\'s own totals', () async {
      // Arrange
      when(() => repository.previewLines(any(), answers: any(named: 'answers'), version: any(named: 'version'))).thenAnswer(
        (_) async => Right(
          LineEditPreview.fromJson({
            'grand_total_before': '742.00',
            'grand_total_after': '732.00',
            'lines': [
              {
                'id': 12,
                'title': 'سادة — كيلو',
                'quantity_before': '12.500',
                'quantity_after': '11.500',
              },
            ],
          }),
        ),
      );
      final subject = cubit()..set('lines.12.quantity', '11.5');

      // Act
      final preview = await subject.preview();

      // Assert
      expect(preview!.grandTotalAfter, '732.00');
      verify(
        () => repository.previewLines(7, answers: {'lines.12.quantity': '11.5'}, version: 'v1'),
      ).called(1);
      verifyNever(() => repository.manageLines(any(), answers: any(named: 'answers'), version: any(named: 'version')));
    });
  });

  test('a screen the server shut cannot be saved', () {
    // Arrange
    final subject = ManageOrderCubit(
      order: _order(
        manageLines: {
          ..._manageLines(),
          'available': false,
          'reason': 'لا تُدار بنود طلبية «تم الاستلام»',
        },
      ),
      repository: repository,
    )..set('lines.12.quantity', '10');

    // Assert
    expect(subject.canSave, isFalse);
  });

  test('the order is still read as an order', () {
    expect(_order().status, OrderStatus.readyToPrint);
  });
}
