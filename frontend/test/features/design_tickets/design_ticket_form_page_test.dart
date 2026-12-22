import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/access/presentation/viewmodel/users_cubit.dart';
import 'package:dayaa/features/access/usecases/get_users.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/design_tickets/models/design_ticket.dart';
import 'package:dayaa/features/design_tickets/models/design_ticket_for_order.dart';
import 'package:dayaa/features/design_tickets/presentation/views/design_ticket_form_page.dart';
import 'package:dayaa/features/design_tickets/repositories/design_ticket_repository.dart';
import 'package:dayaa/features/design_tickets/usecases/design_ticket_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps the designer the form named, and refuses so the page stays put.
class _RecordingRepository implements DesignTicketRepository {
  bool wasCalled = false;
  int? sentDesignerId;
  List<PickedFile> sentFiles = const [];
  String? sentPay;
  int? sentOrderId;
  List<PrintColor> sentColors = const [];

  @override
  Future<Either<Failure, DesignTicket>> create({
    required int customerId,
    required String title,
    required String description,
    String? instructions,
    int? orderId,
    int? assignedDesignerId,
    List<PickedFile> files = const [],
    List<PrintColor> printColors = const [],
    String? designerPay,
  }) async {
    wasCalled = true;
    sentDesignerId = assignedDesignerId;
    sentFiles = files;
    sentPay = designerPay;
    sentOrderId = orderId;
    sentColors = printColors;

    return const Left(Failure.server(message: 'البيانات غير صحيحة'));
  }

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// One designer, with a suggested price, for the «المصمم» sheet.
class _OneDesigner implements GetUsers {
  @override
  Future<Either<Failure, Paginated<AuthUser>>> call({
    String? search,
    String? permission,
    int page = 1,
    int perPage = 20,
  }) async => const Right(
    Paginated<AuthUser>(
      items: [
        AuthUser(
          id: 7,
          name: 'أحمد المصمم',
          phone: '0911000007',
          services: [
            EmployeeServicePrice(service: 'design', label: 'التصميم', suggestedPrice: '75.00'),
          ],
        ),
      ],
      meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 1),
    ),
  );

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// يسلّم ما يُطلب منه دون منتقي النظام، الذي لا وجود له تحت `flutter_test`.
class _FakePicker implements AttachmentPicker {
  List<PickedFile> answer = const [];

  @override
  Future<List<PickedFile>> pick(
    AttachmentSource source, {
    List<String> extensions = AttachmentPicker.defaultExtensions,
  }) async => answer;
}

/// «طلب تصميم» — and the one question it did not used to ask.
///
/// **The designer is named here or nowhere.** The form refused to carry the field on the
/// argument that routing is a separate grant; the effect was that every ticket went to the pool
/// and somebody had to open it again to hand it to anybody. The endpoint always accepted
/// `assigned_designer_id` on create — only the screen withheld it.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _RecordingRepository repository;
  late _FakePicker picker;
  late Session session;

  void signInWith(List<AppPermission> grants) => session.adopt(
    AuthUser(
      id: 1,
      name: 'عبدالوهاب',
      phone: '0911234567',
      permissions: [for (final grant in grants) grant.wire],
    ),
  );

  setUp(() {
    repository = _RecordingRepository();
    picker = _FakePicker();
    session = Session();
    sl.registerSingleton<Session>(session);
    sl.registerSingleton<AttachmentPicker>(picker);
    sl.registerLazySingleton<CreateDesignTicket>(() => CreateDesignTicket(repository));
    sl.registerFactory<UsersCubit>(() => UsersCubit(getUsers: _OneDesigner()));
  });

  tearDown(() => sl.reset());

  const customer = Customer(
    id: 4,
    code: 'A713',
    name: 'اسامة حماد',
    phone: '0920712003',
    isActive: true,
  );

  Widget host({DesignTicketForOrder? forOrder}) => ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (context, _) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: DesignTicketFormPage(customer: customer, forOrder: forOrder),
      ),
    ),
  );

  group('«تصميم طلبية» — opened from an order (PRINT-COLORS.md §10)', () {
    const forOrder = DesignTicketForOrder(
      customer: customer,
      orderId: 1470,
      orderCode: '1470',
      brief: 'الطلبية 1470:\n• كيس شحن — 25*35 — 300\n\n',
      colorsRequired: true,
    );

    testWidgets('says which order it is for, and starts from what the order is', (tester) async {
      // Arrange
      signInWith([AppPermission.manageDesignTickets]);

      // Act
      await tester.pumpWidget(host(forOrder: forOrder));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('تصميم طلبية #1470'), findsOneWidget);
      expect(find.text('تصميم طلبية 1470'), findsOneWidget);
      expect(find.textContaining('كيس شحن — 25*35'), findsOneWidget);
      expect(find.text('ألوان الطباعة (مطلوبة)'), findsOneWidget);
    });

    testWidgets('is not sent without its colours', (tester) async {
      // Arrange
      signInWith([AppPermission.manageDesignTickets]);
      await tester.pumpWidget(host(forOrder: forOrder));
      await tester.pumpAndSettle();

      // Act — a phone-tall screen, so the button is laid out (see `scrollToSend` below).
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('إرسال الطلب'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إرسال الطلب'));
      await tester.pumpAndSettle();

      // Assert
      expect(repository.wasCalled, isFalse);
      expect(find.textContaining('لا تُرسل تذكرة الطلبية دونها'), findsOneWidget);
    });
  });

  testWidgets('somebody who may route work is asked who should draw it', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets, AppPermission.assignDesignTickets]);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — and it opens on the pool, because «لا أعرف من الفارغ الآن» is the ordinary answer.
    expect(find.text('المصمم'), findsOneWidget);
    expect(find.text('بلا مصمم — تظهر لكل المصممين'), findsOneWidget);
  });

  testWidgets('somebody who may not route work is not shown the field', (tester) async {
    // Arrange — a clerk raises the request; handing it out is somebody else's grant, and a
    // picker they cannot use is a field that teaches them they are not allowed to touch it.
    signInWith([AppPermission.manageDesignTickets]);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('المصمم'), findsNothing);
  });

  /// The form is a lazy list, and «ألوان الطباعة» pushed the button past what it builds — so it
  /// is scrolled to, the way a thumb reaches it, rather than asked for by `ensureVisible`.
  Future<void> scrollToSend(WidgetTester tester) async {
    // A phone-tall screen, so the whole form is laid out and the button is on it — dragging
    // the list lands on the multi-line box, which scrolls itself instead.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
  }

  testWidgets('leaving it on the pool sends no designer at all', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets, AppPermission.assignDesignTickets]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'تصميم شعار');
    await tester.enterText(find.byType(TextFormField).at(1), 'شعار في المنتصف');

    // Act
    await scrollToSend(tester);
    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert — null is the instruction «اعرضها على الجميع», and the server reads it that way.
    expect(repository.wasCalled, isTrue);
    expect(repository.sentDesignerId, isNull);
  });

  Finder payField() => find.widgetWithText(TextFormField, 'أجرة المصمم');

  testWidgets('without the grant the form has no pay field, and sends none', (tester) async {
    // Arrange — picking a designer writes their suggested price into the pay box, so this is
    // the path that would leak a pay if the field were only hidden.
    signInWith([AppPermission.manageDesignTickets, AppPermission.assignDesignTickets]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'تصميم شعار');
    await tester.enterText(find.byType(TextFormField).at(1), 'شعار في المنتصف');
    await tester.tap(find.text('بلا مصمم — تظهر لكل المصممين'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أحمد المصمم'));
    await tester.pumpAndSettle();

    // Act
    await scrollToSend(tester);
    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    expect(payField(), findsNothing);
    expect(repository.wasCalled, isTrue);
    expect(repository.sentDesignerId, 7);
    expect(repository.sentPay, isNull);
  });

  testWidgets('the pay written on the form travels with the request', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets, AppPermission.setDesignTicketPay]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'تصميم شعار');
    await tester.enterText(find.byType(TextFormField).at(1), 'شعار في المنتصف');
    await tester.enterText(payField(), '٥٠');

    // Act
    await scrollToSend(tester);
    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.sentPay, '50');
  });

  testWidgets('an empty pay is no pay at all', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'تصميم شعار');
    await tester.enterText(find.byType(TextFormField).at(1), 'شعار في المنتصف');

    // Act
    await scrollToSend(tester);
    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.wasCalled, isTrue);
    expect(repository.sentPay, isNull);
  });

  testWidgets('the prose about attachments is gone', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets]);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — a grey paragraph explaining the form to the person filling it in. The labels
    // carry the meaning; the server states the rules it enforces.
    expect(
      find.textContaining('المرفقات تُضاف بعد إنشاء التذكرة'),
      findsNothing,
    );
  });

  // A PDF rather than a photo: a picked image is drawn from its path on the device, and there is
  // no such file under `flutter_test`.
  const menu = PickedFile(path: '/tmp/menu.pdf', name: 'menu.pdf', sizeBytes: 2048);

  Future<void> pickMenu(WidgetTester tester) async {
    picker.answer = const [menu];
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(AppIcons.attach));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.attach));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مستندات'));
    await tester.pumpAndSettle();
  }

  testWidgets('a file picked on the form travels with the request', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'تصميم شعار');
    await tester.enterText(find.byType(TextFormField).at(1), 'شعار في المنتصف');
    await pickMenu(tester);

    // Act
    await scrollToSend(tester);
    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('menu.pdf'), findsOneWidget);
    expect(repository.sentFiles.map((file) => file.name), ['menu.pdf']);
  });

  testWidgets('a picked file can be taken off before sending', (tester) async {
    // Arrange
    signInWith([AppPermission.manageDesignTickets]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await pickMenu(tester);

    // Act
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('menu.pdf'), findsNothing);
    expect(find.text('المرفقات (0 من 10)'), findsOneWidget);
  });
}
