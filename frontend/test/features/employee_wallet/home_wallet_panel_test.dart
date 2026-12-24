import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/balance_visibility_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/home_wallet_panel.dart';
import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRepository extends Mock implements EmployeeWalletRepository {}

/// The wallet on the home card and above the designer's queue: hidden until asked for, per
/// employee, and never a hint of what is hidden.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockRepository repository;
  late SharedPreferences prefs;
  late int reader;

  const pending = WithdrawalRequest(
    id: 9,
    userId: 1,
    amount: '400.00',
    method: 'cash',
    methodLabel: 'كاش',
    status: 'pending',
    statusLabel: 'قيد المراجعة',
  );

  const wallet = EmployeeWallet(
    balance: '1000.00',
    held: '400.00',
    available: '600.00',
    pendingRequest: pending,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    reader = 1;
    repository = _MockRepository();
    when(repository.myWallet).thenAnswer((_) async => const Right(wallet));

    sl
      ..registerFactory<MyWalletCubit>(() => MyWalletCubit(getWallet: GetMyWallet(repository)))
      ..registerFactory<BalanceVisibilityCubit>(
        () => BalanceVisibilityCubit(
          repository: BalanceVisibilityRepositoryImpl(prefs, () => reader),
        ),
      );
  });

  tearDown(() => sl.reset());

  /// [handsBack] is what «محفظتي» read before the reader left it.
  Future<void> pump(
    WidgetTester tester, {
    Widget panel = const HomeWalletPanel(),
    EmployeeWallet? handsBack,
    Size size = const Size(430, 932),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: BlocProvider(
              create: (_) => sl<MyWalletCubit>()..load(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(child: panel),
              ),
            ),
          ),
        ),
        GoRoute(
          path: Routes.myWallet,
          builder: (context, state) => _WalletStandIn(handsBack: handsBack),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Finder eye(String tooltip) => find.byTooltip(tooltip);

  testWidgets('hidden at first: no figure anywhere, and the eye offers to show it', (tester) async {
    // Act
    await pump(tester);

    // Assert
    expect(find.text('محفظتي · المتاح'), findsOneWidget);
    expect(find.text('•••••'), findsOneWidget);
    expect(find.textContaining('600'), findsNothing);
    expect(eye('إظهار الرصيد'), findsOneWidget);
  });

  testWidgets('the eye shows what is available, not the total, and hides it again', (tester) async {
    // Arrange
    await pump(tester);

    // Act
    await tester.tap(eye('إظهار الرصيد'));
    await tester.pump();

    // Assert
    expect(find.text('600 د.ل'), findsOneWidget);
    expect(find.textContaining('1,000'), findsNothing);
    expect(find.text('•••••'), findsNothing);

    // Act
    await tester.tap(eye('إخفاء الرصيد'));
    await tester.pump();

    // Assert
    expect(find.text('•••••'), findsOneWidget);
  });

  testWidgets('the next employee on the same phone starts hidden', (tester) async {
    // Arrange
    await pump(tester);
    await tester.tap(eye('إظهار الرصيد'));
    await tester.pump();

    // Act
    await tester.pumpWidget(const SizedBox.shrink());
    reader = 2;
    await pump(tester);

    // Assert
    expect(find.text('•••••'), findsOneWidget);
    expect(find.textContaining('600'), findsNothing);
  });

  testWidgets('hiding also hides that the balance is a debt', (tester) async {
    // Arrange
    final semantics = tester.ensureSemantics();
    when(
      repository.myWallet,
    ).thenAnswer((_) async => const Right(EmployeeWallet(balance: '-75.00', available: '-75.00')));

    // Act
    await pump(tester);

    // Assert
    expect(find.textContaining('مدين'), findsNothing);
    expect(find.textContaining('75'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('75|مدين')), findsNothing);

    // Act
    await tester.tap(eye('إظهار الرصيد'));
    await tester.pump();

    // Assert
    expect(find.text('مدين'), findsOneWidget);
    expect(find.text('75 د.ل'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an open request is mentioned without its amount', (tester) async {
    // Act
    await pump(tester);

    // Assert
    expect(find.text('طلب سحب قيد المراجعة'), findsOneWidget);
    expect(find.textContaining('400'), findsNothing);
  });

  testWidgets('no chip when nothing is open', (tester) async {
    // Arrange
    when(repository.myWallet).thenAnswer(
      (_) async => const Right(EmployeeWallet(balance: '1000.00', available: '1000.00')),
    );

    // Act
    await pump(tester);

    // Assert
    expect(find.text('طلب سحب قيد المراجعة'), findsNothing);
  });

  testWidgets('a failed read shows a dash, offers no eye, and still opens «محفظتي»', (
    tester,
  ) async {
    // Arrange
    when(
      repository.myWallet,
    ).thenAnswer((_) async => const Left(Failure.network(message: FailureMessages.noConnection)));
    await pump(tester);
    expect(find.text('—'), findsOneWidget);
    expect(find.byType(Tooltip), findsNothing);

    // Act
    await tester.tap(find.text('محفظتي · المتاح'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Assert
    expect(find.byType(_WalletStandIn), findsOneWidget);
  });

  testWidgets('coming back from «محفظتي» draws what it read, without asking again', (tester) async {
    // Arrange
    await pump(
      tester,
      handsBack: const EmployeeWallet(balance: '900.00', available: '900.00'),
    );
    await tester.tap(eye('إظهار الرصيد'));
    await tester.pump();
    await tester.tap(find.text('محفظتي · المتاح'));
    await tester.pumpAndSettle();

    // Act
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('900 د.ل'), findsOneWidget);
    expect(find.text('طلب سحب قيد المراجعة'), findsNothing);
    verify(repository.myWallet).called(1);
  });

  testWidgets('opened from a notification instead, coming back reads the wallet again', (
    tester,
  ) async {
    // Arrange — the panel did not open the page, so nothing is handed back to it.
    await pump(tester);
    await tester.tap(eye('إظهار الرصيد'));
    await tester.pump();
    expect(find.text('طلب سحب قيد المراجعة'), findsOneWidget);
    unawaited(GoRouter.of(tester.element(find.byType(HomeWalletPanel))).push(Routes.myWallet));
    await tester.pumpAndSettle();
    when(
      repository.myWallet,
    ).thenAnswer((_) async => const Right(EmployeeWallet(balance: '600.00', available: '600.00')));

    // Act
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('طلب سحب قيد المراجعة'), findsNothing);
    expect(find.text('600 د.ل'), findsOneWidget);
    verify(repository.myWallet).called(2);
  });

  testWidgets('a reading that fails on the way back keeps the figure that was there', (
    tester,
  ) async {
    // Arrange
    await pump(tester);
    await tester.tap(eye('إظهار الرصيد'));
    await tester.pump();
    unawaited(GoRouter.of(tester.element(find.byType(HomeWalletPanel))).push(Routes.myWallet));
    await tester.pumpAndSettle();
    when(
      repository.myWallet,
    ).thenAnswer((_) async => const Left(Failure.network(message: FailureMessages.noConnection)));

    // Act
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('600 د.ل'), findsOneWidget);
  });

  testWidgets('a screen reader hears one way in, and only that the balance is hidden', (
    tester,
  ) async {
    // Arrange
    final semantics = tester.ensureSemantics();

    // Act
    await pump(tester);

    // Assert
    expect(find.bySemanticsLabel(RegExp('محفظتي(.|\n)*الرصيد مخفي')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('600')), findsNothing);
    semantics.dispose();
  });

  testWidgets('the eye is at least 44 across, on the card and on the strip', (tester) async {
    for (final panel in const [HomeWalletPanel(), HomeWalletPanel.strip()]) {
      // Act
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, panel: panel, size: const Size(320, 640));

      // Assert
      final size = tester.getSize(eye('إظهار الرصيد'));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('fits a narrow phone with enlarged text, shown and hidden', (tester) async {
    // Arrange
    when(repository.myWallet).thenAnswer(
      (_) async => const Right(
        EmployeeWallet(balance: '-1234567.25', available: '-1234567.25', pendingRequest: pending),
      ),
    );

    for (final panel in const [HomeWalletPanel(), HomeWalletPanel.strip()]) {
      // Act
      await tester.pumpWidget(const SizedBox.shrink());
      await prefs.clear();
      await pump(tester, panel: panel, size: const Size(320, 640), textScale: 1.6);
      await tester.tap(eye('إظهار الرصيد'));
      await tester.pump();

      // Assert
      expect(tester.takeException(), isNull);
    }
  });
}

/// Stands where «محفظتي» opens, and hands back the wallet it would have read.
class _WalletStandIn extends StatefulWidget {
  const _WalletStandIn({required this.handsBack});

  final EmployeeWallet? handsBack;

  @override
  State<_WalletStandIn> createState() => _WalletStandInState();
}

class _WalletStandInState extends State<_WalletStandIn> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(
      Future<void>.microtask(() {
        if (mounted && widget.handsBack != null) context.handBack(widget.handsBack);
      }),
    );
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('محفظتي'));
}
