import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/card_pressable.dart';
import 'package:dayaa/features/access/presentation/viewmodel/employee_detail_cubit.dart';
import 'package:dayaa/features/access/presentation/views/employee_detail_page.dart';
import 'package:dayaa/features/access/repositories/access_repository.dart';
import 'package:dayaa/features/access/usecases/change_user_photo.dart';
import 'package:dayaa/features/access/usecases/get_user.dart';
import 'package:dayaa/features/access/usecases/set_employee_service_price.dart';
import 'package:dayaa/features/access/usecases/set_user_activation.dart';
import 'package:dayaa/features/access/usecases/set_user_auto_salary.dart';
import 'package:dayaa/features/access/usecases/set_user_password.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_tile.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// What the employee screen shows, and — mostly — what it refuses to show.
///
/// **Four different guards meet on this one screen**, which is what makes it worth a widget
/// test rather than a look: `users.manage` for the details and the activation, `users.salary`
/// for the wage *card*, the administrator alone for the password, and «not yourself» for
/// stopping an account. Each is a section or an action that has to be *absent*, and absence is
/// the thing nobody notices has broken.
///
/// The wage has no action of its own — it is a field on the edit form — so what is checked here
/// is only whether the card that displays it is drawn.
///
/// Arrange - Act - Assert throughout.
class _MockAccessRepository extends Mock implements AccessRepository {}

class _MockWalletRepository extends Mock implements EmployeeWalletRepository {}

void main() {
  late _MockAccessRepository repository;
  late _MockWalletRepository wallets;

  const employee = AuthUser(
    id: 4,
    name: 'محمد عز الدين',
    phone: '0944909851',
    employeeCode: 'E4',
    salary: '2500.00',
    roles: [UserRole(name: 'accountant', label: 'محاسب')],
  );

  /// The signed-in reader — never the employee being looked at, unless a test says so.
  AuthUser reader({
    List<AppPermission> permissions = const [],
    bool isAdmin = false,
    int id = 99,
  }) {
    return AuthUser(
      id: id,
      name: 'القارئ',
      phone: '0910000000',
      isAdmin: isAdmin,
      permissions: [for (final permission in permissions) permission.wire],
    );
  }

  void arrange(AuthUser signedIn, {AuthUser shown = employee}) {
    when(() => repository.user(4)).thenAnswer((_) async => Right(shown));

    sl
      ..registerSingleton<Session>(Session()..adopt(signedIn))
      ..registerFactoryParam<EmployeeDetailCubit, int, void>(
        (userId, _) => EmployeeDetailCubit(
          userId: userId,
          getUser: GetUser(repository),
          setPassword: SetUserPassword(repository),
          setServicePrice: SetEmployeeServicePrice(repository),
          setActivation: SetUserActivation(repository),
          setAutoSalary: SetUserAutoSalary(repository),
          changePhoto: ChangeUserPhoto(repository),
        ),
      )
      ..registerFactoryParam<EmployeeWalletCubit, int, void>(
        (userId, _) => EmployeeWalletCubit(
          userId: userId,
          getWallet: GetEmployeeWallet(wallets),
          deposit: DepositToEmployeeWallet(wallets),
          credit: CreditEmployeeWallet(wallets),
          withdraw: WithdrawFromEmployeeWallet(wallets),
          adjust: AdjustEmployeeWallet(wallets),
        ),
      );
  }

  setUp(() {
    repository = _MockAccessRepository();
    wallets = _MockWalletRepository();
    when(
      () => wallets.wallet(4),
    ).thenAnswer((_) async => const Right(EmployeeWallet(balance: '1500.00')));
  });

  tearDown(() => sl.reset());

  /// The app's own frame: ScreenUtil at the reference size, Arabic, RTL.
  Widget host() {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => const MaterialApp(
        locale: Locale('ar'),
        supportedLocales: [Locale('ar')],
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: EmployeeDetailPage(userId: 4),
        ),
      ),
    );
  }

  // ─────────────────────────── what it says ───────────────────────────

  testWidgets('the employee is on screen once they arrive', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('محمد عز الدين'), findsWidgets);
    expect(find.text('0944909851'), findsOneWidget);
    expect(find.text('محاسب'), findsOneWidget);
  });

  const designer = EmployeeServicePrice(
    service: 'design',
    label: 'التصميم',
    suggestedPrice: '75.00',
  );

  testWidgets('a designer shows the suggested price to whoever reads the wages', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
      shown: employee.copyWith(services: const [designer]),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('أجرة المصمم المقترحة'), findsOneWidget);
    expect(find.text('75 د.ل'), findsOneWidget);
  });

  testWidgets('nobody else is given the row, and neither is an employee who does not design', (
    tester,
  ) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('أجرة المصمم المقترحة'), findsNothing);
  });

  testWidgets('the price card shows that it opens for editing', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
      shown: employee.copyWith(services: const [designer]),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.descendant(of: find.byType(CardPressable), matching: find.byIcon(AppIcons.edit)),
      findsOneWidget,
    );
  });

  testWidgets('tapping the price opens it and saves the new one', (tester) async {
    // Arrange
    final shown = employee.copyWith(services: const [designer]);
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
      shown: shown,
    );
    when(
      () => repository.setServicePrice(4, 'design', '90'),
    ).thenAnswer((_) async => Right(shown));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('75 د.ل'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '75'), '90');
    await tester.pump();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    verify(() => repository.setServicePrice(4, 'design', '90')).called(1);
  });

  testWidgets('a stopped account says so, loudly and once', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers]),
      shown: employee.copyWith(isActive: false),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — the one fact that changes what every action below it means.
    expect(find.text('هذا الحساب موقوف — لا يستطيع تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('a working account carries no band announcing that it works', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — a badge on every screen stops being read, which is the whole reason the stopped
    // one is worth drawing.
    expect(find.textContaining('موقوف'), findsNothing);
  });

  // ─────────────────────────── the wallet ───────────────────────────

  testWidgets('صفّ المحفظة لمن يملك رؤيتها، برصيدها', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers, AppPermission.viewEmployeeWallets]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(EmployeeWalletTile), findsOneWidget);
    expect(find.text('رصيد المحفظة'), findsOneWidget);
    expect(find.text('1,500 د.ل'), findsOneWidget);
  });

  testWidgets('لا صفّ ولا طلب لمن لا يملك رؤيتها', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(EmployeeWalletTile), findsNothing);
    verifyNever(() => wallets.wallet(any()));
  });

  testWidgets('الموظف الموقوف باقٍ صفُّ محفظته، فمالُه باقٍ', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.viewEmployeeWallets]),
      shown: employee.copyWith(isActive: false),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(EmployeeWalletTile), findsOneWidget);
  });

  testWidgets('فشل قراءة الرصيد لا يُسقط الصفحة: الصفّ يبقى بلا رقم', (tester) async {
    // Arrange
    when(() => wallets.wallet(4)).thenAnswer(
      (_) async => const Left(Failure.network(message: FailureMessages.noConnection)),
    );
    arrange(reader(permissions: [AppPermission.viewUsers, AppPermission.viewEmployeeWallets]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('محمد عز الدين'), findsWidgets);
    expect(find.byType(EmployeeWalletTile), findsOneWidget);
    expect(find.textContaining('د.ل'), findsNothing);
  });

  testWidgets('سحب التحديث يعيد قراءة الرصيد مع الموظف', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers, AppPermission.viewEmployeeWallets]));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    // Assert
    verify(() => wallets.wallet(4)).called(2);
  });

  // ─────────────────────────── the wage ───────────────────────────

  testWidgets('the salary is drawn for a reader holding that permission', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — grouped and named in dinars, not the raw '2500.00' the wire carries.
    expect(find.text('الراتب الشهري'), findsOneWidget);
    expect(find.text('2,500 د.ل'), findsOneWidget);
  });

  testWidgets('the whole salary section is absent without it', (tester) async {
    // Arrange — the server sends no `salary` key to this reader at all; drawing an empty card
    // would imply there is a figure they are not being shown.
    arrange(reader(permissions: [AppPermission.viewUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('الراتب الشهري'), findsNothing);
  });

  testWidgets('an employee with no agreed wage says «لم يُحدَّد» rather than zero', (
    tester,
  ) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
      shown: employee.copyWith(salary: null),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — «0 د.ل» would be a wage of nothing, which is a different claim.
    expect(find.text('لم يُحدَّد'), findsOneWidget);
  });

  // ─────────────────────────── «راتب تلقائي» ───────────────────────────

  testWidgets('the salary card carries the automatic-salary switch, on by default', (
    tester,
  ) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('راتب تلقائي'), findsOneWidget);
    expect(tester.widget<Switch>(find.byKey(const ValueKey('auto-salary'))).value, isTrue);
  });

  testWidgets('no switch for an employee with no agreed wage: there is nothing to post', (
    tester,
  ) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
      shown: employee.copyWith(salary: null),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('راتب تلقائي'), findsNothing);
  });

  testWidgets('flipping the switch saves it and draws the answer', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUserSalaries]),
    );
    when(
      () => repository.setUserAutoSalary(4, on: false),
    ).thenAnswer((_) async => Right(employee.copyWith(autoSalary: false)));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.ensureVisible(find.byKey(const ValueKey('auto-salary')));
    await tester.tap(find.byKey(const ValueKey('auto-salary')));
    await tester.pumpAndSettle();
    final after = tester.widget<Switch>(find.byKey(const ValueKey('auto-salary'))).value;
    // The success snackbar dismisses itself after three seconds.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    verify(() => repository.setUserAutoSalary(4, on: false)).called(1);
    expect(after, isFalse);
  });

  // ─────────────────────────── the actions ───────────────────────────

  testWidgets('a reader who may only look is offered nothing to do', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert — every action on this screen is guarded, so an empty dial is not rendered at all.
    expect(find.text('تعديل البيانات'), findsNothing);
    expect(find.text('تغيير كلمة المرور'), findsNothing);
    expect(find.text('إيقاف الحساب'), findsNothing);
  });

  testWidgets('resetting a password is offered to an administrator and to nobody else', (
    tester,
  ) async {
    // Arrange — every permission the catalogue has, and not an administrator. The server guards
    // this one with a gate ability that cannot be ticked onto a role, so no permission can buy
    // it here either.
    arrange(reader(permissions: AppPermission.values));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('تغيير كلمة المرور'), findsNothing);
    expect(find.text('تعديل البيانات'), findsOneWidget);
  });

  testWidgets('an administrator is offered it', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers], isAdmin: true));

    // Act — one surviving action is drawn as a plain button rather than a dial, so there is
    // nothing to open.
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('تغيير كلمة المرور'), findsOneWidget);
  });

  testWidgets('nobody is offered a way to stop their own account', (tester) async {
    // Arrange — the reader *is* the employee on screen.
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUsers], id: 4),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert — it would revoke the token making the request and lock them out of the screen
    // that undoes it. The server refuses it too; this only spares the tap.
    expect(find.text('إيقاف الحساب'), findsNothing);
    expect(find.text('تعديل البيانات'), findsOneWidget);
  });

  testWidgets('the wage has no action of its own — it is a field on the edit form', (
    tester,
  ) async {
    // Arrange — every permission there is, so nothing is hidden for want of one.
    arrange(reader(permissions: AppPermission.values, isAdmin: true));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert — the card that *shows* the wage is on the page; the dial offers «تعديل البيانات»
    // and no separate way to set it.
    expect(find.text('الراتب الشهري'), findsOneWidget);
    expect(find.text('تعديل البيانات'), findsOneWidget);
  });

  testWidgets('stopping somebody else is offered, with the permission to manage users', (
    tester,
  ) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers, AppPermission.manageUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('إيقاف الحساب'), findsOneWidget);
  });

  testWidgets('a stopped account is offered the way back on, not the way off', (tester) async {
    // Arrange
    arrange(
      reader(permissions: [AppPermission.viewUsers, AppPermission.manageUsers]),
      shown: employee.copyWith(isActive: false),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('تشغيل الحساب'), findsOneWidget);
    expect(find.text('إيقاف الحساب'), findsNothing);
  });

  testWidgets('«إشعارات الهاتف» is offered with the permission to manage users', (tester) async {
    // Arrange
    arrange(reader(permissions: [AppPermission.viewUsers, AppPermission.manageUsers]));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('إشعارات الهاتف'), findsOneWidget);
  });

  testWidgets('and not without it', (tester) async {
    // Arrange — everything but `users.manage`, and an administrator, so the dial still has
    // two actions (password and history) and opens rather than drawing one plain button.
    arrange(
      reader(
        permissions: [
          for (final permission in AppPermission.values)
            if (permission != AppPermission.manageUsers) permission,
        ],
        isAdmin: true,
      ),
    );

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Assert — the dial is open, and the action is not in it.
    expect(find.text('سجل التغييرات'), findsOneWidget);
    expect(find.text('إشعارات الهاتف'), findsNothing);
  });
}
