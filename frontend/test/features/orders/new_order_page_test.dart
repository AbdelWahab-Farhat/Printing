import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/cities/models/city.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/customers/models/customer_design.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_designs_cubit.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_detail_cubit.dart';
import 'package:dayaa/features/customers/repositories/customer_design_repository.dart';
import 'package:dayaa/features/customers/repositories/customer_repository.dart';
import 'package:dayaa/features/customers/usecases/delete_customer_design.dart';
import 'package:dayaa/features/customers/usecases/get_customer.dart';
import 'package:dayaa/features/customers/usecases/get_customer_designs.dart';
import 'package:dayaa/features/customers/usecases/rename_customer_design.dart';
import 'package:dayaa/features/customers/usecases/set_customer_activation.dart';
import 'package:dayaa/features/customers/usecases/set_customer_design_colors.dart';
import 'package:dayaa/features/customers/usecases/upload_customer_design.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:dayaa/features/orders/models/one_bench.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/line_quote_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/take_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/views/new_order_page.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_line_row.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/take_order.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/models/product_category.dart';
import 'package:dayaa/features/products/models/production_mode.dart';
import 'package:dayaa/features/products/repositories/product_repository.dart';
import 'package:dayaa/features/products/usecases/get_price_quote.dart';
import 'package:dayaa/features/products/usecases/get_products.dart';
import 'package:dayaa/features/vendors/models/vendor.dart';
import 'package:dayaa/features/vendors/presentation/viewmodel/vendors_cubit.dart';
import 'package:dayaa/features/vendors/repositories/vendor_repository.dart';
import 'package:dayaa/features/vendors/usecases/get_vendors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

/// طلبية جديدة, as it is seen.
///
/// Real Cubits, real use cases, fake repositories — so the permission gates and the rule that
/// the customer is read rather than chosen are exercised rather than described.
///
/// Arrange - Act - Assert throughout.
class _MockCustomerRepository extends Mock implements CustomerRepository {}

class _MockOrderRepository extends Mock implements OrderRepository {}

class _MockProductRepository extends Mock implements ProductRepository {}

class _FakeNewOrder extends Fake implements NewOrder {}

class _MockDesignRepository extends Mock implements CustomerDesignRepository {}

class _MockOrderBundleRepository extends Mock implements OrderBundleRepository {}

class _FakeNewOrderBundle extends Fake implements NewOrderBundle {}

class _MockVendorRepository extends Mock implements VendorRepository {}

void main() {
  late _MockCustomerRepository customers;
  late _MockOrderRepository orders;
  late _MockProductRepository products;
  late Session session;

  const customer = Customer(
    id: 7,
    code: 'C7',
    name: 'مطبعة النور',
    phone: '0913334444',
    isActive: true,
    shops: [CustomerShop(id: 3, name: 'فرع سوق الجمعة')],
  );

  setUpAll(() {
    registerFallbackValue(_FakeNewOrder());
    registerFallbackValue(_FakeNewOrderBundle());
  });

  AuthUser userWith(List<String> permissions) =>
      AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions);

  setUp(() async {
    await Injector.reset();

    customers = _MockCustomerRepository();
    orders = _MockOrderRepository();
    products = _MockProductRepository();
    session = Session();

    when(() => customers.customer(7)).thenAnswer((_) async => const Right(customer));

    sl
      ..registerSingleton<Session>(session)
      ..registerFactoryParam<CustomerDetailCubit, int, void>(
        (customerId, _) => CustomerDetailCubit(
          customerId: customerId,
          getCustomer: GetCustomer(customers),
          setActivation: SetCustomerActivation(customers),
        ),
      )
      ..registerFactoryParam<TakeOrderCubit, int, void>(
        (customerId, _) =>
            TakeOrderCubit(takeOrder: TakeOrder(orders), customerId: customerId),
      )
      ..registerFactory<LineQuoteCubit>(
        () => LineQuoteCubit(getPriceQuote: GetPriceQuote(products)),
      );
  });

  tearDown(Injector.reset);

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
      home: NewOrderPage(customerId: 7),
    ),
  );

  testWidgets('the customer is stated, and there is no way to change them', (tester) async {
    // Arrange — the whole reason this form lives inside a customer: `customer_id` is read on
    // create and ignored afterwards, so a box that could name the wrong one would be a mistake
    // only a cancellation can undo.
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('مطبعة النور'), findsOneWidget);
    expect(find.text('C7'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'العميل'), findsNothing);
  });

  testWidgets('the discount box is only there for somebody who may discount', (tester) async {
    // Arrange
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — a courtesy; `orders.discount` is enforced inside the domain either way.
    expect(find.text('قيمة الخصم'), findsNothing);
  });

  testWidgets('and it is there for somebody who may', (tester) async {
    // Arrange
    session.adopt(userWith(['orders.manage', 'orders.discount']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    // Below the fold on a phone, and a `ListView` does not build what is off screen.
    await tester.dragUntilVisible(
      find.text('قيمة الخصم'),
      find.byType(ListView),
      const Offset(0, -200),
    );

    // Assert
    expect(find.text('قيمة الخصم'), findsOneWidget);
  });

  group('the charge agreed at the counter', () {
    /// Scrolls the section into the tree. A `ListView` does not build what is off screen, and
    /// this one sits under the discount on a phone.
    Future<void> reveal(WidgetTester tester, Finder target) => tester.dragUntilVisible(
      target,
      find.byType(ListView),
      const Offset(0, -200),
    );

    /// The amount box **inside the sheet**. The form behind it has text fields of its own and
    /// they come first in the tree, so an unscoped finder types into the phone number.
    final amountBox = find
        .descendant(of: find.byType(BottomSheet), matching: find.byType(TextFormField))
        .first;

    testWidgets('is not offered to somebody without the grant', (tester) async {
      // Arrange — `orders.additional_cost` is its own grant, not the discount's: the two are
      // money moving in opposite directions.
      session.adopt(userWith(['orders.manage', 'orders.discount']));

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert — a courtesy; `CreateOrder` refuses the charge either way.
      expect(find.text('التكلفة الإضافية'), findsNothing);
    });

    testWidgets('is offered to somebody who holds it, before the order exists', (tester) async {
      // Arrange — it used to be reachable only from «تعديل الطلبية», so a charge agreed while
      // the order was being written had to be added by editing the order straight afterwards.
      session.adopt(userWith(['orders.manage', 'orders.additional_cost']));

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await reveal(tester, find.text('إضافة تكلفة إضافية'));

      // Assert
      expect(find.text('التكلفة الإضافية'), findsOneWidget);
      expect(find.text('إضافة تكلفة إضافية'), findsOneWidget);
    });

    testWidgets('what the sheet answered is shown on the form, not sent', (tester) async {
      // Arrange — the same sheet «تعديل الطلبية» opens, so the five categories and the two
      // rules are one vocabulary rather than two. What differs is the sending: there is no
      // order yet, so the charge waits for «إنشاء الطلبية» like every other field here.
      session.adopt(userWith(['orders.manage', 'orders.additional_cost']));
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await reveal(tester, find.text('إضافة تكلفة إضافية'));

      // Act
      await tester.tap(find.text('إضافة تكلفة إضافية'));
      await tester.pumpAndSettle();
      await tester.enterText(amountBox, '٢٥');
      await tester.tap(find.text('نقل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      // Assert — the charge is on the form, named the way the invoice will name it, and the
      // button now argues with one instead of adding one.
      await reveal(tester, find.text('تعديل التكلفة الإضافية'));
      expect(find.text('نقل'), findsOneWidget);
      expect(find.text('+ 25'), findsOneWidget);
      expect(find.text('إضافة تكلفة إضافية'), findsNothing);
      // Nothing was posted: the order does not exist yet.
      verifyNever(() => orders.create(any()));
    });

    testWidgets('a charge cleared in the sheet leaves the form', (tester) async {
      // Arrange — «أفرغ الحقل لإلغائها», before the order was ever taken.
      session.adopt(userWith(['orders.manage', 'orders.additional_cost']));
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await reveal(tester, find.text('إضافة تكلفة إضافية'));
      await tester.tap(find.text('إضافة تكلفة إضافية'));
      await tester.pumpAndSettle();
      await tester.enterText(amountBox, '25');
      await tester.tap(find.text('نقل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      // Act
      await reveal(tester, find.text('تعديل التكلفة الإضافية'));
      await tester.tap(find.text('تعديل التكلفة الإضافية'));
      await tester.pumpAndSettle();
      await tester.enterText(amountBox, '');
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      // Assert
      await reveal(tester, find.text('إضافة تكلفة إضافية'));
      expect(find.text('إضافة تكلفة إضافية'), findsOneWidget);
      expect(find.text('+ 25'), findsNothing);
    });
  });

  testWidgets('the design fee is never typed when an order is taken', (tester) async {
    // Arrange — employees never see it; whoever holds `orders.design_fee` sets it from the
    // order (ORDER-DESIGN-FEE.md).
    session.adopt(userWith(['orders.manage', 'orders.design_fee']));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act — even on our own work, where it is charged.
    await tester.tap(find.text('من عندنا'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('أجرة التصميم'), findsNothing);
  });

  testWidgets('artwork is chosen while the order is being taken', (tester) async {
    // Arrange — this is the reversal of NEW-ORDER-DESIGN.md §٧ س٣. The customer very often walks
    // in with the finished file; recording it used to mean creating the order, opening it, and
    // walking it through «قيد التصميم» for work nobody was doing.
    session.adopt(userWith(['orders.manage']));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('تصميم العميل'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('اختيار التصميم'), findsOneWidget);
  });

  testWidgets('our own work is offered the picker too', (tester) async {
    // Arrange — `design_source` answers whose work the artwork was, which is the question that
    // moves money. Whether a file exists yet is a different one, and our designer often
    // finishes before the order is taken.
    session.adopt(userWith(['orders.manage']));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('من عندنا'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('اختيار التصميم'), findsOneWidget);
  });

  testWidgets('«بدون تصميم» is not offered a file to pick', (tester) async {
    // Arrange — that source means a repeat print of something already agreed, or plain bags.
    // There is no file, and the use case drops any that were picked before the switch.
    session.adopt(userWith(['orders.manage']));

    // Act — the default, untouched.
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — and nothing is said about it either: the segment is the whole answer.
    expect(find.text('اختيار التصميم'), findsNothing);
    expect(find.textContaining('طلبية بلا تصميم'), findsNothing);
  });

  testWidgets('an order with no line cannot be sent', (tester) async {
    // Arrange
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — disabled rather than refused on tap: nothing has been typed to be wrong yet.
    final button = tester.widget<InkWell>(
      find.ancestor(of: find.text('إنشاء الطلبية'), matching: find.byType(InkWell)).first,
    );
    expect(button.onTap, isNull);
    verifyNever(() => orders.create(any()));
  });

  bool chipIsOn(WidgetTester tester, String label) =>
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

  void answerWith(Customer answer) =>
      when(() => customers.customer(7)).thenAnswer((_) async => Right(answer));

  const tripoli = City(id: 1, name: 'طرابلس', isRegionRequired: false);
  const soukAlJumaa = Region(id: 11, cityId: 1, name: 'سوق الجمعة');
  const misrata = City(id: 2, name: 'مصراتة', isRegionRequired: false);

  group('where the order starts', () {
    testWidgets('a customer with one shop and no address starts on that shop', (tester) async {
      // Arrange — the only place the record names.
      session.adopt(userWith(['orders.manage']));

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert
      expect(chipIsOn(tester, 'فرع سوق الجمعة'), isTrue);
      expect(chipIsOn(tester, 'بدون تحديد'), isFalse);
    });

    testWidgets('a customer with several shops and no address is not guessed for', (
      tester,
    ) async {
      // Arrange
      answerWith(
        customer.copyWith(
          shops: const [
            CustomerShop(id: 3, name: 'فرع سوق الجمعة'),
            CustomerShop(id: 4, name: 'فرع مصراتة'),
          ],
        ),
      );
      session.adopt(userWith(['orders.manage']));

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert — «بدون تحديد» is a real answer rather than an unfilled box.
      expect(chipIsOn(tester, 'بدون تحديد'), isTrue);
      expect(find.text('مطلوبة'), findsOneWidget);
    });

    testWidgets('the customer’s own address fills the place, with no shop chosen', (
      tester,
    ) async {
      // Arrange — staff stop picking the same city by hand on every order.
      answerWith(
        customer.copyWith(cityId: 1, city: tripoli, regionId: 11, region: soukAlJumaa),
      );
      session.adopt(userWith(['orders.manage']));

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert
      expect(chipIsOn(tester, 'بدون تحديد'), isTrue);
      expect(find.text('طرابلس'), findsOneWidget);
      expect(find.text('سوق الجمعة'), findsOneWidget);
      expect(find.text('مطلوبة'), findsNothing);
    });

    testWidgets('choosing a shop moves the place there, and «بدون تحديد» brings it back', (
      tester,
    ) async {
      // Arrange
      answerWith(
        customer.copyWith(
          cityId: 1,
          city: tripoli,
          shops: const [CustomerShop(id: 4, name: 'فرع مصراتة', cityId: 2, city: misrata)],
        ),
      );
      session.adopt(userWith(['orders.manage']));
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.widgetWithText(ChoiceChip, 'فرع مصراتة'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('مصراتة'), findsOneWidget);
      expect(find.text('طرابلس'), findsNothing);

      // Act — back to no shop.
      await tester.tap(find.widgetWithText(ChoiceChip, 'بدون تحديد'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('طرابلس'), findsOneWidget);
      expect(find.text('مصراتة'), findsNothing);
    });
  });

  testWidgets('a customer with no shops is not asked which shop', (tester) async {
    // Arrange
    when(() => customers.customer(7)).thenAnswer(
      (_) async => const Right(Customer(
        id: 7,
        code: 'C7',
        name: 'مطبعة النور',
        phone: '0913334444',
        isActive: true,
        shops: [],
      )),
    );
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — a section with one meaningless answer in it is furniture.
    expect(find.text('المحل'), findsNothing);
  });

  testWidgets('the phone box opens filled with the customer’s own number', (tester) async {
    // Arrange — everything else under «الاستلام» is already on the order through the customer
    // and their shop; the number is the one thing that is sometimes somebody else's.
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.widgetWithText(TextField, '0913334444'), findsOneWidget);
    // And the two the customer's record already answers are not asked again.
    expect(find.text('اسم المستلِم'), findsNothing);
    expect(find.text('تفاصيل العنوان'), findsNothing);
  });

  testWidgets('a number typed over the prefill is not overwritten', (tester) async {
    // Arrange — the screen rebuilds on every keystroke elsewhere on the form, and a prefill
    // that ran on each rebuild would fight whoever is typing.
    session.adopt(userWith(['orders.manage']));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.enterText(find.widgetWithText(TextField, '0913334444'), '0925556666');
    await tester.tap(find.text('من عندنا'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.widgetWithText(TextField, '0925556666'), findsOneWidget);
  });

  testWidgets('the delivery price is never added up here, and never explained', (
    tester,
  ) async {
    // Arrange
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — no sentence about the delivery price under the place: when a city is chosen
    // its price sits inside the city's own tile (see `PlacePickerTile.trailing`), and before
    // one is chosen there is nothing to say. The estimate covers the lines only, and says so.
    expect(find.textContaining('سعر التوصيل'), findsNothing);

    await tester.dragUntilVisible(
      find.text('إجمالي البنود (تقديري)'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    expect(find.text('إجمالي البنود (تقديري)'), findsOneWidget);
  });

  testWidgets('the phone sits with the place, under one «الاستلام» heading', (tester) async {
    // Arrange — where it goes and who answers for it are two halves of one question; the
    // number used to sit three sections lower under a heading of its own.
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('الاستلام'), findsOneWidget);
    expect(find.text('مكان الاستلام'), findsNothing);
    final place = tester.getTopLeft(find.text('المدينة')).dy;
    final phone = tester.getTopLeft(find.widgetWithText(TextField, '0913334444')).dy;
    final lines = tester.getTopLeft(find.text('البنود')).dy;
    expect(phone, greaterThan(place));
    expect(phone, lessThan(lines));
  });

  testWidgets('adding a product is a small action on the «البنود» heading', (tester) async {
    // Arrange — not a full-width button under the list, which cost the form a row and read
    // louder than «إنشاء الطلبية» itself.
    session.adopt(userWith(['orders.manage']));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — on the same line as the heading.
    final action = find.widgetWithText(TextButton, 'إضافة منتج');
    expect(action, findsOneWidget);
    final heading = tester.getCenter(find.text('البنود')).dy;
    expect(tester.getCenter(action).dy, moreOrLessEquals(heading, epsilon: 12));
  });

  // «ألوان الطباعة» تحت التصميم المختار: تُحفظ على التصميم نفسه، والطلبية تنسخها عند إنشائها.
  group('print colours on a chosen design', () {
    late _MockDesignRepository designs;

    const flyer = CustomerDesign(
      id: 2,
      customerId: 7,
      label: 'المنشور النهائي',
      kind: DesignKind.pdf,
      kindLabel: 'PDF',
    );
    const red = PrintColor(name: 'أحمر الشعار', code: 'PANTONE 186 C');
    // ما تُدخله الورقة اليوم: الاسم وكود اللون — لا خانة لرمز المطبعة.
    const typed = PrintColor(name: 'أحمر الشعار', hex: '#E4002B');

    setUp(() {
      designs = _MockDesignRepository();

      sl
        ..registerFactoryParam<CustomerDesignsCubit, int, void>(
          (customerId, _) => CustomerDesignsCubit(
            customerId: customerId,
            getDesigns: GetCustomerDesigns(designs),
            uploadDesign: UploadCustomerDesign(designs),
            renameDesign: RenameCustomerDesign(designs),
            setDesignColors: SetCustomerDesignColors(designs),
            deleteDesign: DeleteCustomerDesign(designs),
          ),
        )
        ..registerLazySingleton<SetCustomerDesignColors>(() => SetCustomerDesignColors(designs));
    });

    /// يفتح «تصميم العميل» ويختار [label] من مكتبة العميل.
    Future<void> choose(WidgetTester tester, String label) async {
      await tester.tap(find.text('تصميم العميل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اختيار التصميم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تم (1)'));
      await tester.pumpAndSettle();
    }

    testWidgets('colours added under the design are held for the order, not written to the library', (
      tester,
    ) async {
      // Arrange — the server decides, with the order, whether they fill the library
      // (PRINT-COLORS.md §9); an abandoned form must leave the library as it was.
      session.adopt(userWith(['orders.manage', 'customers.view', 'customers.manage']));
      when(() => designs.designs(7)).thenAnswer((_) async => const Right([flyer]));
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await choose(tester, 'المنشور النهائي');

      // Act — below the fold on the test screen.
      await tester.ensureVisible(find.text('إضافة ألوان الطباعة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة ألوان الطباعة'));
      await tester.pumpAndSettle();
      // الورقة تُفتح على خانةٍ فارغة واحدة لتصميمٍ بلا ألوان.
      await tester.enterText(find.widgetWithText(TextField, 'اسم اللون (اختياري)'), 'أحمر الشعار');
      await tester.enterText(find.widgetWithText(TextField, 'كود اللون'), '#E4002B');
      await tester.pump();
      await tester.tap(find.text('اعتماد الألوان'));
      await tester.pumpAndSettle();

      // Assert
      verifyNever(() => designs.setPrintColors(any(), any(), any()));
      expect(find.text(typed.name), findsOneWidget);
      expect(find.text('تعديل الألوان'), findsOneWidget);
    });

    testWidgets('anybody taking the order may set the colours, not only a customer editor', (
      tester,
    ) async {
      // Arrange — colours are mandatory on a print order, so a clerk who could not set them
      // could not take one.
      session.adopt(userWith(['orders.manage', 'customers.view']));
      when(
        () => designs.designs(7),
      ).thenAnswer((_) async => Right([flyer.copyWith(printColors: [red])]));
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Act
      await choose(tester, 'المنشور النهائي');

      // Assert
      expect(find.text('أحمر الشعار'), findsOneWidget);
      expect(find.text('PANTONE 186 C'), findsOneWidget);
      expect(find.text('تعديل الألوان'), findsOneWidget);
    });
  });

  // Where the form goes once the order is saved. Inside a real router, because the bug this
  // guards was the router's: a route left by `pushReplacement` never answers its opener, so
  // «طلبية جديدة» on a follow-up task never heard back and the call was never recorded.
  group('once the order is saved', () {
    late _SavedOrderCubit cubit;

    const saved = Order(
      id: 41,
      code: '1337',
      status: OrderStatus.taken,
      statusLabel: 'جديدة',
      isFinal: false,
      customerId: 7,
      cityId: 1,
      designSource: 'none',
      cityName: 'طرابلس',
      fulfilmentTypeLabel: 'استلام مكتب',
      isOfficePickup: true,
      designSourceLabel: 'بدون تصميم',
      itemsTotal: '32.00',
      designFee: '0.00',
      deliveryPrice: '0.00',
      discount: '0.00',
      grandTotal: '32.00',
      paidAmount: '0.00',
      remainingAmount: '32.00',
    );

    setUp(() async {
      cubit = _SavedOrderCubit(orders);
      await sl.unregister<TakeOrderCubit>();
      sl.registerFactoryParam<TakeOrderCubit, int, void>((_, _) => cubit);
      session.adopt(userWith(['orders.manage']));
    });

    Widget routed(void Function(BuildContext context) open) => ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp.router(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: TextButton(onPressed: () => open(context), child: const Text('افتح')),
              ),
            ),
            GoRoute(path: '/new', builder: (_, _) => const NewOrderPage(customerId: 7)),
            GoRoute(
              path: '/orders/:id',
              builder: (_, state) => Scaffold(body: Text('الطلبية ${state.pathParameters['id']}')),
            ),
          ],
        ),
      ),
    );

    testWidgets('an opener waiting on the order gets it, and the form closes', (tester) async {
      // Arrange
      Order? handed;
      var answered = false;
      await tester.pumpWidget(
        routed((context) async {
          handed = await context.pushForResult<Order>('/new');
          answered = true;
        }),
      );
      await tester.tap(find.text('افتح'));
      await tester.pumpAndSettle();

      // Act
      cubit.saved(saved);
      await tester.pumpAndSettle();

      // Assert — back on the opener, which goes to the order itself.
      expect(answered, isTrue);
      expect(handed?.id, 41);
      expect(find.text('افتح'), findsOneWidget);
      expect(find.text('الطلبية 41'), findsNothing);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('any other opener lands on the order, with the form gone', (tester) async {
      // Arrange
      await tester.pumpWidget(routed((context) => unawaited(context.push<void>('/new'))));
      await tester.tap(find.text('افتح'));
      await tester.pumpAndSettle();

      // Act
      cubit.saved(saved);
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('الطلبية 41'), findsOneWidget);
      expect(find.byType(NewOrderPage), findsNothing);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  // Several orders on one screen (ORDER-BUNDLES-DESIGN.md §7). The anti-goal first: a plain
  // single order looks and sends exactly what it always did.
  group('order cards', () {
    late _MockOrderBundleRepository bundles;

    Product product(int id, String name, ProductionMode mode) => Product(
      productCategory: ProductCategory(id: 60 + id, name: 'تصنيف', productionMode: mode),
      id: id,
      code: 'P$id',
      slug: 'p-$id',
      name: name,
      pricingUnit: 'piece',
      pricingUnitLabel: 'قطعة',
      pricingMode: 'listed',
      pricingModeLabel: 'حسب القائمة',
      hasListedPrices: true,
      minOrderQuantity: '1.000',
      variants: [ProductVariant(id: id * 10 + 1, label: 'مقاس $id')],
    );

    final printed = product(1, 'أكياس مطبوعة', ProductionMode.inHouse);
    final boxes = product(2, 'علب سادة', ProductionMode.none);
    final mugs = product(3, 'أكواب', ProductionMode.outsourced);
    final plainBags = product(4, 'أكياس سادة', ProductionMode.none);

    const bundle = OrderBundle(
      id: 12,
      code: 'G12',
      customerId: 7,
      ordersCount: 2,
      totals: OrderBundleTotals(grandTotal: '0.00', paidAmount: '0.00', remainingAmount: '0.00'),
    );

    setUp(() async {
      bundles = _MockOrderBundleRepository();
      answerWith(customer.copyWith(cityId: 1, city: tripoli));
      when(
        () => products.products(
          search: any(named: 'search'),
          pricingUnit: any(named: 'pricingUnit'),
          isActive: any(named: 'isActive'),
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
        ),
      ).thenAnswer(
        (_) async => Right(
          Paginated<Product>(
            items: [printed, boxes, mugs, plainBags],
            meta: const PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 4),
          ),
        ),
      );
      when(
        () => products.quote(
          productId: any(named: 'productId'),
          variantId: any(named: 'variantId'),
          quantity: any(named: 'quantity'),
        ),
      ).thenAnswer((_) async => const Left(Failure.server(message: 'لا سعر', statusCode: 422)));
      // Left hanging: what the form sends is under test, not where it goes afterwards.
      when(() => orders.create(any()))
          .thenAnswer((_) => Completer<Either<Failure, Order>>().future);
      when(() => bundles.create(any()))
          .thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);
      when(() => bundles.addOrders(any(), any()))
          .thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);
      when(() => bundles.getBundle(12)).thenAnswer((_) async => const Right(bundle));
      when(
        () => bundles.getBundles(
          search: any(named: 'search'),
          customerId: any(named: 'customerId'),
          hasOpenOrders: any(named: 'hasOpenOrders'),
          state: any(named: 'state'),
          page: any(named: 'page'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          Paginated<OrderBundle>(
            items: [],
            meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 0),
          ),
        ),
      );
      final vendors = _MockVendorRepository();
      when(
        () => vendors.vendors(
          search: any(named: 'search'),
          isActive: any(named: 'isActive'),
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          Paginated<Vendor>(
            items: [Vendor(id: 6, name: 'مصنع الفجر', phone: '0911111111', isActive: true)],
            meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 1),
          ),
        ),
      );
      sl.registerFactory<VendorsCubit>(
        () => VendorsCubit(getVendors: GetVendors(vendors), onlyActive: true),
        instanceName: Injector.activeVendorsCubit,
      );

      await sl.unregister<TakeOrderCubit>();
      sl
        ..registerSingleton<GetProducts>(GetProducts(products))
        ..registerFactoryParam<TakeOrderCubit, int, void>(
          (customerId, _) => TakeOrderCubit(
            takeOrder: TakeOrder(orders),
            customerId: customerId,
            takeOrderBundle: TakeOrderBundle(
              createBundle: CreateOrderBundle(bundles),
              addOrders: AddOrdersToBundle(bundles),
            ),
            getBundles: GetOrderBundles(bundles),
            getBundle: GetOrderBundle(bundles),
          ),
        );
      session.adopt(userWith(['orders.manage']));
    });

    // The design size is the view's own, so nothing is scaled: every card fits on screen.
    Widget page({int? bundleId}) => ScreenUtilInit(
      designSize: const Size(800, 4000),
      builder: (context, _) => MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: NewOrderPage(customerId: 7, bundleId: bundleId),
      ),
    );

    /// Opens the screen in a view tall enough to hold several cards: a lazy list does not build
    /// what is off screen, and a card that was never built cannot be counted.
    Future<void> open(WidgetTester tester, {int? bundleId}) async {
      tester.view
        ..physicalSize = const Size(800, 4000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(page(bundleId: bundleId));
      await tester.pumpAndSettle();
    }

    Future<void> tapOn(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    /// Taps the save button. Pumped once rather than settled: the request is left hanging, so
    /// the button's spinner never stops.
    Future<void> save(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump();
    }

    /// «إضافة منتج» on card [card], then [name] from the catalogue.
    /// Opens the tab of order [number] — only the open order's fields are drawn.
    Future<void> openTab(WidgetTester tester, int number) =>
        tapOn(tester, find.text('الطلبية $number'));

    /// Opens tab after tab until [target] is on screen, for a field of an order that is not open.
    Future<void> reveal(WidgetTester tester, Finder target) async {
      for (
        var n = 1;
        target.evaluate().isEmpty && find.text('الطلبية $n').evaluate().isNotEmpty;
        n++
      ) {
        await openTab(tester, n);
      }
    }

    /// Taps "add product" on the open order, or on order [card] + 1 after opening its tab.
    Future<void> add(WidgetTester tester, String name, {int? card}) async {
      if (card != null) await openTab(tester, card + 1);
      await tapOn(tester, find.widgetWithText(TextButton, 'إضافة منتج'));
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(name)));
      await tester.pumpAndSettle();
    }

    Finder rowOf(String name) =>
        find.ancestor(of: find.text(name), matching: find.byType(OrderLineRow));

    Future<void> type(WidgetTester tester, String name, String quantity) async {
      await reveal(tester, rowOf(name));
      final box = find.descendant(of: rowOf(name), matching: find.byType(TextField)).first;
      await tester.ensureVisible(box);
      await tester.enterText(box, quantity);
      // Past the quote's debounce, so no timer outlives the test.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }

    /// [target] inside order [number], which must be the open one: its heading, then its fields.
    Finder inCard(int number, Finder target) => find.descendant(
      of: find
          .ancestor(of: find.textContaining('الطلبية $number ·'), matching: find.byType(Column))
          .first,
      matching: target,
    );

    /// Taps "add order": a text button under one order, the "+" at the end of the tabs after that.
    Future<void> addOrder(WidgetTester tester) => tapOn(
      tester,
      find.text('إضافة طلبية').evaluate().isNotEmpty
          ? find.text('إضافة طلبية')
          : find.byTooltip('إضافة طلبية'),
    );

    /// Picks «مصنع الفجر» on the one card that asks for a vendor.
    Future<void> pickVendor(WidgetTester tester) async {
      await reveal(tester, find.text('مطلوب'));
      await tapOn(tester, find.text('مطلوب'));
      await tester.tap(find.text('مصنع الفجر'));
      await tester.pumpAndSettle();
    }

    /// Answers the next bundle save with [errors].
    void refuseBundle(Map<String, List<String>> errors) => when(() => bundles.create(any()))
        .thenAnswer(
          (_) async =>
              Left(Failure.server(message: 'مرفوض', statusCode: 422, fieldErrors: errors)),
        );

    /// One plain line, and «مجموعة جديدة» chosen in the group field.
    Future<void> oneCardInANewGroup(WidgetTester tester) async {
      await add(tester, 'علب سادة');
      await type(tester, 'علب سادة', '300');
      await tapOn(tester, find.text('بدون مجموعة'));
      await tester.tap(find.text('مجموعة جديدة'));
      await tester.pumpAndSettle();
    }

    /// Three cards — ours, ours, outsourced with its vendor — with an empty card second when
    /// [withEmpty], so the outsourced card is the screen's fourth and the request's third.
    Future<void> threeOrders(WidgetTester tester, {bool withEmpty = false}) async {
      await add(tester, 'علب سادة');
      await addOrder(tester);
      if (withEmpty) await addOrder(tester);
      await add(tester, 'أكياس سادة', card: withEmpty ? 2 : 1);
      await addOrder(tester);
      await add(tester, 'أكواب', card: withEmpty ? 3 : 2);
      await type(tester, 'علب سادة', '300');
      await type(tester, 'أكياس سادة', '200');
      await type(tester, 'أكواب', '100');
      await pickVendor(tester);
    }

    /// «نقل إلى…» on [name]'s line.
    Future<void> openMove(WidgetTester tester, String name) async {
      await reveal(tester, rowOf(name));
      await tapOn(tester, find.descendant(of: rowOf(name), matching: find.byTooltip('نقل إلى…')));
    }

    testWidgets('one card and no group is today’s screen, and sends today’s POST /orders', (
      tester,
    ) async {
      // Arrange
      await open(tester);
      await add(tester, 'علب سادة');
      await type(tester, 'علب سادة', '300');

      // Assert — nothing of the cards is in the clerk's way.
      expect(find.text('بدون مجموعة'), findsOneWidget);
      expect(find.text('الطلبية 1'), findsNothing);
      expect(find.textContaining('في مجموعة واحدة'), findsNothing);
      expect(find.byTooltip('نقل إلى…'), findsNothing);
      expect(find.text('إنشاء الطلبية'), findsOneWidget);

      // Act
      await save(tester, 'إنشاء الطلبية');

      // Assert — today's body, key for key, and no bundle call.
      final sent = verify(() => orders.create(captureAny())).captured.single as NewOrder;
      expect(sent.toJson(), {
        'customer_id': 7,
        'city_id': 1,
        'design_source': 'none',
        'items': [
          {'product_id': 2, 'product_variant_id': 21, 'quantity': '300', 'sort_order': 0},
        ],
        'recipient_phone': '0913334444',
      });
      verifyNever(() => bundles.create(any()));
      verifyNever(() => bundles.addOrders(any(), any()));
    });

    testWidgets('an outsourced product after one of ours opens a second card', (tester) async {
      // Arrange
      await open(tester);

      // Act
      await add(tester, 'أكياس مطبوعة');
      await add(tester, 'أكواب');

      // Assert
      expect(find.text('الطلبية 1'), findsOneWidget);
      expect(find.text('الطلبية 2'), findsOneWidget);
      expect(find.text('ستُحفظ طلبيتين في مجموعة واحدة'), findsOneWidget);
      expect(find.text('مجموعة جديدة'), findsOneWidget);
      expect(find.text('حفظ طلبيتين في مجموعة واحدة'), findsOneWidget);
      expect(find.text(mixedBenchesMessage), findsNothing);
    });

    testWidgets('only the open order is drawn, and the tabs and button say what is missing', (
      tester,
    ) async {
      // Arrange
      await open(tester);
      await add(tester, 'أكياس مطبوعة');

      // Act — the mugs land on a second order, which opens.
      await add(tester, 'أكواب');

      // Assert — the second order's heading and line, not the first's.
      expect(find.text('الطلبية 2 · مورد خارجي'), findsOneWidget);
      expect(rowOf('أكواب'), findsOneWidget);
      expect(rowOf('أكياس مطبوعة'), findsNothing);
      expect(find.text('ينقصها: الكمية، المورد'), findsOneWidget);
      expect(find.textContaining('الطلبية 2 (الكمية، المورد)'), findsOneWidget);

      // Act — back to the first.
      await openTab(tester, 1);

      // Assert
      expect(find.text('الطلبية 1 · إنتاج لدينا'), findsOneWidget);
      expect(rowOf('أكياس مطبوعة'), findsOneWidget);
      expect(rowOf('أكواب'), findsNothing);
    });

    testWidgets('«نقل إلى…» on an outsourced line offers only the cards it fits', (tester) async {
      // Arrange — ours, outsourced, and an empty card.
      await open(tester);
      await add(tester, 'أكياس مطبوعة');
      await add(tester, 'أكواب');
      await addOrder(tester);

      // Act
      await openMove(tester, 'أكواب');

      // Assert
      expect(find.widgetWithText(PopupMenuItem<int>, 'الطلبية 3'), findsOneWidget);
      expect(find.widgetWithText(PopupMenuItem<int>, 'طلبية جديدة'), findsOneWidget);
      expect(find.widgetWithText(PopupMenuItem<int>, 'الطلبية 1'), findsNothing);
      expect(find.widgetWithText(PopupMenuItem<int>, 'الطلبية 2'), findsNothing);
    });

    testWidgets('a card left empty by a move is removed', (tester) async {
      // Arrange — two of ours on one card, an outsourced one on the second.
      await open(tester);
      await add(tester, 'علب سادة');
      await add(tester, 'أكياس مطبوعة');
      await add(tester, 'أكواب');
      await openMove(tester, 'أكياس مطبوعة');
      await tester.tap(find.widgetWithText(PopupMenuItem<int>, 'طلبية جديدة'));
      await tester.pumpAndSettle();
      expect(find.text('الطلبية 3'), findsOneWidget);

      // Act — back onto the first card.
      await openMove(tester, 'أكياس مطبوعة');
      await tester.tap(find.widgetWithText(PopupMenuItem<int>, 'الطلبية 1'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('الطلبية 3'), findsNothing);
      expect(find.text('ستُحفظ طلبيتين في مجموعة واحدة'), findsOneWidget);
    });

    testWidgets('with compensation on, a mixed product is refused as today, on one card', (
      tester,
    ) async {
      // Arrange
      session.adopt(userWith(['orders.manage', 'orders.compensation']));
      await open(tester);
      await tapOn(tester, find.text('طلبية تعويض — بلا مقابل'));

      // Act
      await add(tester, 'أكياس مطبوعة');
      await add(tester, 'أكواب');

      // Assert
      expect(find.text(mixedBenchesMessage), findsOneWidget);
      expect(find.text('الطلبية 2'), findsNothing);
      expect(find.text('المجموعة'), findsNothing);
      expect(find.text('إضافة طلبية'), findsNothing);
    });

    testWidgets('opened from a bundle, the group is that bundle and cannot be changed', (
      tester,
    ) async {
      // Arrange
      session.adopt(userWith(['orders.manage', 'orders.compensation']));

      // Act
      await open(tester, bundleId: 12);
      await tapOn(tester, find.text('مجموعة G12'));

      // Assert — no sheet to choose another, and no compensation inside a bundle.
      expect(find.text('مجموعة G12'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('طلبية تعويض — بلا مقابل'), findsNothing);
    });

    testWidgets('one card opened from a bundle goes to POST /orders with the bundle named', (
      tester,
    ) async {
      // Arrange
      await open(tester, bundleId: 12);
      await add(tester, 'علب سادة');
      await type(tester, 'علب سادة', '300');

      // Act
      await save(tester, 'إنشاء الطلبية');

      // Assert
      final sent = verify(() => orders.create(captureAny())).captured.single as NewOrder;
      expect(sent.toJson()['order_bundle_id'], 12);
      verifyNever(() => bundles.addOrders(any(), any()));
    });

    testWidgets('two cards are saved as one new bundle', (tester) async {
      // Arrange — a second order of ours, split by hand.
      await open(tester);
      await add(tester, 'علب سادة');
      await addOrder(tester);
      await add(tester, 'أكياس سادة', card: 1);
      await type(tester, 'علب سادة', '300');
      await type(tester, 'أكياس سادة', '200');

      // Act
      await save(tester, 'حفظ طلبيتين في مجموعة واحدة');

      // Assert
      final sent = verify(() => bundles.create(captureAny())).captured.single as NewOrderBundle;
      expect(sent.customerId, 7);
      expect(sent.cityId, 1);
      expect(sent.clientToken, hasLength(32));
      expect([for (final order in sent.orders) order.items.single.productId], [2, 4]);
      verifyNever(() => orders.create(any()));
    });

    testWidgets('an empty card is ignored: one filled card is still a plain order', (tester) async {
      // Arrange
      await open(tester);
      await add(tester, 'علب سادة');
      await type(tester, 'علب سادة', '300');
      await addOrder(tester);

      // Act
      await save(tester, 'إنشاء الطلبية');

      // Assert
      final sent = verify(() => orders.create(captureAny())).captured.single as NewOrder;
      expect(sent.toJson().containsKey('order_bundle_id'), isFalse);
      verifyNever(() => bundles.create(any()));
    });

    testWidgets('one card keeps today’s rows: no «نقل إلى…» even with several lines', (
      tester,
    ) async {
      // Arrange / Act
      await open(tester);
      await add(tester, 'علب سادة');
      await add(tester, 'أكياس سادة');

      // Assert
      expect(find.byType(OrderLineRow), findsNWidgets(2));
      expect(find.byTooltip('نقل إلى…'), findsNothing);
    });

    testWidgets('one card with «مجموعة جديدة» is saved as a bundle of one', (tester) async {
      // Arrange
      await open(tester);
      await oneCardInANewGroup(tester);

      // Act — one order, so the button keeps today's word.
      await save(tester, 'إنشاء الطلبية');

      // Assert
      final sent = verify(() => bundles.create(captureAny())).captured.single as NewOrderBundle;
      expect(sent.customerId, 7);
      expect(sent.clientToken, hasLength(32));
      expect(sent.orders, hasLength(1));
      verifyNever(() => orders.create(any()));
    });

    testWidgets('a shared field refused on one order is said under that field', (tester) async {
      // Arrange — `RegionRequiredForCity` from inside the bundle's first `CreateOrder`.
      refuseBundle({
        'orders.0.region_id': ['اختر المنطقة لهذه المدينة'],
      });
      await open(tester);
      await oneCardInANewGroup(tester);

      // Act
      await save(tester, 'إنشاء الطلبية');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('اختر المنطقة لهذه المدينة'), findsOneWidget);
    });

    testWidgets('an order refused as a whole is said even on an unframed card', (tester) async {
      // Arrange
      refuseBundle({
        'orders.0': ['لا تُؤخذ هذه الطلبية'],
      });
      await open(tester);
      await oneCardInANewGroup(tester);

      // Act
      await save(tester, 'إنشاء الطلبية');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('لا تُؤخذ هذه الطلبية'), findsOneWidget);
    });

    testWidgets('a refusal of the third order is painted on the third card', (tester) async {
      // Arrange
      refuseBundle({
        'orders.2.vendor_id': ['المورد موقوف'],
      });
      await open(tester);
      await threeOrders(tester);

      // Act
      await save(tester, 'حفظ 3 طلبيات في مجموعة واحدة');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('المورد موقوف'), findsOneWidget);
      expect(inCard(3, find.text('المورد موقوف')), findsOneWidget);
    });

    testWidgets('after an empty card is dropped, the refusal still finds its card', (
      tester,
    ) async {
      // Arrange — the empty second card is not sent, so the outsourced fourth card is
      // `orders.2`.
      refuseBundle({
        'orders.2.vendor_id': ['المورد موقوف'],
      });
      await open(tester);
      await threeOrders(tester, withEmpty: true);

      // Act
      await save(tester, 'حفظ 3 طلبيات في مجموعة واحدة');
      await tester.pumpAndSettle();

      // Assert
      final sent = verify(() => bundles.create(captureAny())).captured.single as NewOrderBundle;
      expect(sent.orders.last.vendorId, 6);
      expect(inCard(4, find.text('المورد موقوف')), findsOneWidget);
      expect(find.text('المورد موقوف'), findsOneWidget);
    });

    testWidgets('a size already on the card a product lands on is refused in the picker', (
      tester,
    ) async {
      // Arrange — ours on the first card, the mugs on the second.
      await open(tester);
      await add(tester, 'علب سادة');
      await add(tester, 'أكواب');

      // Act — mugs again from the first card: they would land on the second.
      await tapOn(tester, find.widgetWithText(TextButton, 'إضافة منتج').at(0));
      await tester.tap(
        find.descendant(of: find.byType(BottomSheet), matching: find.text('أكواب')),
      );
      await tester.pumpAndSettle();

      // Assert — refused where it is chosen, as on the card whose button was tapped.
      expect(find.text('مضاف — عدّل كميته من البنود'), findsOneWidget);
    });

    testWidgets('«نقل إلى…» refuses a card that already holds the size', (tester) async {
      // Arrange — the same boxes on two cards of ours.
      await open(tester);
      await add(tester, 'علب سادة');
      await addOrder(tester);
      await add(tester, 'علب سادة', card: 1);

      // Act
      await tapOn(
        tester,
        inCard(2, find.descendant(of: rowOf('علب سادة'), matching: find.byTooltip('نقل إلى…'))),
      );

      // Assert
      final refused = tester.widget<PopupMenuItem<int>>(
        find.widgetWithText(PopupMenuItem<int>, 'الطلبية 1 — المقاس مضاف فيها'),
      );
      expect(refused.enabled, isFalse);
    });

    group('once saved', () {
      const saved = Order(
        id: 41,
        code: '1337',
        status: OrderStatus.taken,
        statusLabel: 'جديدة',
        isFinal: false,
        customerId: 7,
        cityId: 1,
        designSource: 'none',
        cityName: 'طرابلس',
        fulfilmentTypeLabel: 'توصيل',
        isOfficePickup: false,
        designSourceLabel: 'بدون تصميم',
        itemsTotal: '32.00',
        designFee: '0.00',
        deliveryPrice: '0.00',
        discount: '0.00',
        grandTotal: '32.00',
      );

      /// The screen inside a real router, opened from `/` by a push (or by [open], when given),
      /// with the bundle page and the order page stubbed.
      Future<void> routed(
        WidgetTester tester,
        String path, {
        void Function(BuildContext context)? open,
      }) async {
        tester.view
          ..physicalSize = const Size(800, 4000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(800, 4000),
            builder: (context, _) => MaterialApp.router(
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, _) => Scaffold(
                      body: TextButton(
                        onPressed: () => open != null
                            ? open(context)
                            : unawaited(context.push<void>(path)),
                        child: const Text('افتح'),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: '/new',
                    builder: (_, state) => NewOrderPage(
                      customerId: 7,
                      bundleId: int.tryParse(state.uri.queryParameters['bundle'] ?? ''),
                    ),
                  ),
                  GoRoute(
                    path: '/order-bundles/:id',
                    builder: (_, state) =>
                        Scaffold(body: Text('المجموعة ${state.pathParameters['id']}')),
                  ),
                  GoRoute(
                    path: '/orders/:id',
                    builder: (_, state) =>
                        Scaffold(body: Text('الطلبية ${state.pathParameters['id']}')),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.tap(find.text('افتح'));
        await tester.pumpAndSettle();
      }

      testWidgets('several orders open the bundle they were saved in', (tester) async {
        // Arrange
        when(() => bundles.create(any())).thenAnswer((_) async => const Right(bundle));
        await routed(tester, '/new');
        await add(tester, 'علب سادة');
        await addOrder(tester);
        await add(tester, 'أكياس سادة', card: 1);
        await type(tester, 'علب سادة', '300');
        await type(tester, 'أكياس سادة', '200');

        // Act
        await save(tester, 'حفظ طلبيتين في مجموعة واحدة');
        await tester.pumpAndSettle();

        // Assert — the form is replaced, not gone to: the opener is still under the bundle, so
        // back returns to it instead of leaving the app.
        expect(find.text('المجموعة 12'), findsOneWidget);
        expect(find.byType(NewOrderPage), findsNothing);
        final router = GoRouter.of(tester.element(find.text('المجموعة 12')));
        expect(router.canPop(), isTrue);

        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('افتح'), findsOneWidget);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      });

      testWidgets('an opener waiting on an order gets the bundle’s first, and the form closes', (
        tester,
      ) async {
        // Arrange — «طلبية جديدة» on a follow-up task, which links the call to an order.
        when(
          () => bundles.create(any()),
        ).thenAnswer((_) async => Right(bundle.copyWith(orders: [saved, saved.copyWith(id: 42)])));
        Order? handed;
        var answered = false;
        await routed(
          tester,
          '/new',
          open: (context) async {
            handed = await context.pushForResult<Order>('/new');
            answered = true;
          },
        );
        await add(tester, 'علب سادة');
        await addOrder(tester);
        await add(tester, 'أكياس سادة', card: 1);
        await type(tester, 'علب سادة', '300');
        await type(tester, 'أكياس سادة', '200');

        // Act
        await save(tester, 'حفظ طلبيتين في مجموعة واحدة');
        await tester.pumpAndSettle();

        // Assert — back on the opener, holding the first order; the bundle is not opened.
        expect(answered, isTrue);
        expect(handed?.id, 41);
        expect(find.text('افتح'), findsOneWidget);
        expect(find.text('المجموعة 12'), findsNothing);
        expect(find.byType(NewOrderPage), findsNothing);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      });

      testWidgets('opened from a bundle, one order goes back to the bundle page', (tester) async {
        // Arrange — the bundle page pushed this screen and is waiting on it to reload.
        when(() => orders.create(any())).thenAnswer((_) async => const Right(saved));
        await routed(tester, '/new?bundle=12');
        await add(tester, 'علب سادة');
        await type(tester, 'علب سادة', '300');

        // Act
        await save(tester, 'إنشاء الطلبية');
        await tester.pumpAndSettle();

        // Assert — back where it was opened, not on the order.
        expect(find.text('افتح'), findsOneWidget);
        expect(find.text('الطلبية 41'), findsNothing);
        expect(find.byType(NewOrderPage), findsNothing);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      });

      testWidgets('opened from a bundle, several orders go back to it too', (tester) async {
        // Arrange
        when(() => bundles.addOrders(12, any())).thenAnswer((_) async => const Right(bundle));
        await routed(tester, '/new?bundle=12');
        await add(tester, 'علب سادة');
        await addOrder(tester);
        await add(tester, 'أكياس سادة', card: 1);
        await type(tester, 'علب سادة', '300');
        await type(tester, 'أكياس سادة', '200');

        // Act
        await save(tester, 'حفظ طلبيتين في مجموعة واحدة');
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('افتح'), findsOneWidget);
        expect(find.byType(NewOrderPage), findsNothing);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      });
    });
  });
}

/// The real Cubit, with a way to say «the server stored it» without filling a form in — what
/// the form does next is the thing under test, not how the lines are typed.
class _SavedOrderCubit extends TakeOrderCubit {
  _SavedOrderCubit(OrderRepository orders) : super(takeOrder: TakeOrder(orders), customerId: 7);

  void saved(Order order) => emit(TakeOrderState.success(order));
}
