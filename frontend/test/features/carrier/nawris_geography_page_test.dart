import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_snackbar.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/presentation/viewmodel/nawris_geography_cubit.dart';
import 'package:dayaa/features/carrier/presentation/views/nawris_geography_page.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/usecases/nawris_geography.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCarrierRepository extends Mock implements CarrierRepository {}

Paginated<T> _page<T>(List<T> items) => Paginated<T>(
  items: items,
  meta: PageMeta(currentPage: 1, perPage: 50, lastPage: 1, total: items.length),
);

NawrisGeographyChange _change(
  int id, {
  String kind = 'region_missing',
  int affected = 0,
  int cityId = 3,
  String? newName,
}) => NawrisGeographyChange(
  id: id,
  kind: kind,
  kindLabel: 'نوع $id',
  status: 'pending',
  city: NamedRef(id: cityId, name: 'طرابلس'),
  region: NamedRef(id: id, name: 'السبعة'),
  oldName: 'السبعة',
  newName: newName,
  affectedOrders: affected,
  detectedAt: DateTime.utc(2026, 12, 3),
);

void main() {
  late _MockCarrierRepository repository;

  Future<void> open(WidgetTester tester, {required bool canManage}) async {
    sl.registerSingleton<Session>(
      Session()..adopt(
        AuthUser(
          id: 1,
          name: 'م',
          phone: '0911234567',
          permissions: [
            AppPermission.viewCarrierParcels.wire,
            if (canManage) AppPermission.manageDeliveryLocations.wire,
          ],
        ),
      ),
    );
    sl
      ..registerSingleton<GetNawrisGeographyChangeOrders>(GetNawrisGeographyChangeOrders(repository))
      ..registerFactory<NawrisGeographyCubit>(
        () => NawrisGeographyCubit(
          getRuns: GetNawrisGeographyRuns(repository),
          getRun: GetNawrisGeographyRun(repository),
          sync: SyncNawrisGeography(repository),
          getChanges: GetNawrisGeographyChanges(repository),
          approve: ApproveNawrisGeographyChange(repository),
          reject: RejectNawrisGeographyChange(repository),
          rejectNewAreas: RejectNawrisNewAreas(repository),
          pollInterval: Duration.zero,
        ),
      );

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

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
          home: NawrisGeographyPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  setUp(() async {
    await Injector.reset();
    repository = _MockCarrierRepository();
    when(
      () => repository.geographyRuns(page: any(named: 'page')),
    ).thenAnswer((_) async => Right(_page(<NawrisGeographyRun>[])));
    when(
      () => repository.geographyChanges(
        status: 'applied',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) async => Right(_page(<NawrisGeographyChange>[])));
  });

  tearDown(() async {
    resetSnackBars();
    await Injector.reset();
  });

  void pending(List<NawrisGeographyChange> rows, {int? total}) {
    when(
      () => repository.geographyChanges(
        status: 'pending',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer(
      (_) async => Right(
        Paginated<NawrisGeographyChange>(
          items: rows,
          meta: PageMeta(currentPage: 1, perPage: 100, lastPage: 1, total: total ?? rows.length),
        ),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('without manage permission no sync, approve or reject buttons show', (tester) async {
    // Arrange
    pending([_change(1), _change(2, kind: 'area_new', newName: 'حي جديد')]);

    // Act
    await open(tester, canManage: false);

    // Assert
    expect(find.text('نوع 1'), findsOneWidget);
    expect(find.text('معاينة'), findsNothing);
    expect(find.text('مزامنة الآن'), findsNothing);
    expect(find.text('موافقة'), findsNothing);
    expect(find.text('رفض'), findsNothing);
    expect(find.text('تجاهل كل المناطق الجديدة لهذه المدينة'), findsNothing);
  });

  testWidgets('with manage permission the buttons show', (tester) async {
    // Arrange
    pending([_change(1), _change(2, kind: 'area_new', newName: 'حي جديد')]);

    // Act
    await open(tester, canManage: true);

    // Assert
    expect(find.text('معاينة'), findsOneWidget);
    expect(find.text('مزامنة الآن'), findsOneWidget);
    expect(find.text('موافقة'), findsNWidgets(2));
    expect(find.text('تجاهل كل المناطق الجديدة لهذه المدينة'), findsOneWidget);
  });

  testWidgets('affected orders show a red line, none shows nothing', (tester) async {
    // Arrange
    pending([_change(1, affected: 4), _change(2)]);

    // Act
    await open(tester, canManage: false);

    // Assert
    expect(find.text('4 طلبيات لم تُرسل بعد تستخدمها'), findsOneWidget);
    expect(find.textContaining('لم تُرسل بعد'), findsOneWidget);
  });

  testWidgets('bulk ignore asks first, then calls rejectNewAreas for that city', (tester) async {
    // Arrange
    pending([_change(1, kind: 'area_new', newName: 'حي')]);
    when(() => repository.rejectNewAreas(3)).thenAnswer((_) async => const Right(1));
    await open(tester, canManage: true);

    // Act
    await tester.tap(find.text('تجاهل كل المناطق الجديدة لهذه المدينة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    verifyNever(() => repository.rejectNewAreas(any()));
    await tester.tap(find.text('تجاهل الكل').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Assert
    verify(() => repository.rejectNewAreas(3)).called(1);
  });

  testWidgets('a new area is approved with the suffix-stripped name', (tester) async {
    // Arrange
    pending([_change(1, kind: 'area_new', newName: 'حي الأندلس (s18)')]);
    when(
      () => repository.approveGeographyChange(1, name: any(named: 'name')),
    ).thenAnswer((_) async => Right(_change(1)));
    await open(tester, canManage: true);

    // Act
    await tester.tap(find.byKey(const ValueKey('geo-approve-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('geo-approve-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Assert
    verify(() => repository.approveGeographyChange(1, name: 'حي الأندلس')).called(1);
  });

  testWidgets('the pending tab counts what the server holds, not what was loaded', (tester) async {
    // Arrange
    pending([_change(1), _change(2)], total: 340);

    // Act
    await open(tester, canManage: false);

    // Assert
    expect(find.text('بانتظار المراجعة (340)'), findsOneWidget);
  });

  testWidgets('approving a missing city asks first and approves only once confirmed', (tester) async {
    // Arrange
    pending([_change(1, kind: 'city_missing')]);
    when(
      () => repository.approveGeographyChange(1, name: any(named: 'name')),
    ).thenAnswer((_) async => Right(_change(1, kind: 'city_missing')));
    await open(tester, canManage: true);

    // Act - asked, then cancelled.
    await tester.tap(find.byKey(const ValueKey('geo-approve-1')));
    await settle(tester);

    // Assert
    expect(
      find.text('سيُزال ربط المدينة بنورس، ولن تُرسل طلبياتها إلى نورس حتى تُربط من جديد.'),
      findsOneWidget,
    );
    await tester.tap(find.text('إلغاء').hitTestable());
    await settle(tester);
    verifyNever(() => repository.approveGeographyChange(any(), name: any(named: 'name')));

    // Act - asked again, then confirmed.
    await tester.tap(find.byKey(const ValueKey('geo-approve-1')));
    await settle(tester);
    await tester.tap(find.text('إزالة الربط').hitTestable());
    await settle(tester);

    // Assert
    verify(() => repository.approveGeographyChange(1)).called(1);
  });

  testWidgets('approving a missing region states that orders go with the city only', (tester) async {
    // Arrange
    pending([_change(1)]);
    await open(tester, canManage: true);

    // Act
    await tester.tap(find.byKey(const ValueKey('geo-approve-1')));
    await settle(tester);

    // Assert
    expect(find.text('سيُزال ربط المنطقة بنورس، وستُرسل طلبياتها بالمدينة فقط.'), findsOneWidget);
    expect(find.text('إزالة الربط'), findsOneWidget);
    verifyNever(() => repository.approveGeographyChange(any(), name: any(named: 'name')));
  });

  testWidgets('a failed orders load says so and offers a retry', (tester) async {
    // Arrange
    pending([_change(1, affected: 4)]);
    var calls = 0;
    when(() => repository.geographyChangeOrders(1, page: any(named: 'page'))).thenAnswer(
      (_) async => calls++ == 0
          ? const Left(Failure.network(message: 'تعذّر الاتصال'))
          : Right(_page(<Order>[])),
    );
    await open(tester, canManage: false);

    // Act
    await tester.tap(find.byKey(const ValueKey('geo-orders-1')));
    await settle(tester);

    // Assert - the failure, not an empty list.
    expect(find.text('تعذّر الاتصال'), findsOneWidget);
    expect(find.text('لا طلبيات'), findsNothing);

    // Act
    await tester.tap(find.text('إعادة المحاولة'));
    await settle(tester);

    // Assert
    expect(find.text('لا طلبيات'), findsOneWidget);
    expect(calls, 2);
  });
}
