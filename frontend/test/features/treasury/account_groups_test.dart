import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_groups.dart';
import 'package:dayaa/features/treasury/presentation/views/treasury_page.dart';
import 'package:dayaa/features/treasury/repositories/treasury_repository.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockTreasuryRepository extends Mock implements TreasuryRepository {}

TreasuryAccount _account(
  int id,
  String name,
  AccountKind kind,
  String balance, {
  bool isDefault = false,
  bool isActive = true,
  bool isReceivable = false,
  int? vendorId,
  bool isSystem = false,
}) => TreasuryAccount(
  id: id,
  name: name,
  kind: kind,
  kindLabel: kind.wire,
  isDefault: isDefault,
  isActive: isActive,
  isSystem: isSystem,
  isSpendable: kind == AccountKind.cash || kind == AccountKind.bank || kind == AccountKind.wallet,
  isPayable: kind == AccountKind.payable,
  isReceivable: isReceivable,
  vendorId: vendorId,
  balance: balance,
);

/// The accounts page grouped by kind — TREASURY-DESIGN §٢٦. Arrange - Act - Assert throughout.
void main() {
  final primulaGargi = _account(1, 'بريمولا قرجي', AccountKind.cash, '19267.50', isDefault: true);
  final aliTawfiq = _account(2, 'علي توفيق', AccountKind.cash, '0.00');
  final oldBox = _account(3, 'خزنة قديمة', AccountKind.cash, '50.00', isActive: false);
  final bank = _account(4, 'المصرف', AccountKind.bank, '21816.00', isDefault: true);
  final nawris = _account(5, 'النورس', AccountKind.custody, '6828.00', isSystem: true);
  final primula = _account(6, 'بريمولا', AccountKind.payable, '630.00', isReceivable: true);
  final lender = _account(7, 'قرض المالك', AccountKind.payable, '-5100.00', isReceivable: true);
  final vendor = _account(8, 'مطبعة النور', AccountKind.payable, '-900.00', vendorId: 3);
  final paidVendor = _account(9, 'مورد مسدَّد', AccountKind.payable, '0.00', vendorId: 4);

  final all = [primulaGargi, aliTawfiq, oldBox, bank, nawris, primula, lender, vendor, paidVendor];

  group('groupAccounts', () {
    test('lists the kinds in the page order and leaves out a kind with no account', () {
      // Act
      final groups = groupAccounts(all);

      // Assert — no wallet here, so no wallet group
      expect(groups.map((g) => g.kind), [
        AccountKind.cash,
        AccountKind.bank,
        AccountKind.custody,
        AccountKind.payable,
      ]);
    });

    test('counts and adds up the active accounts only, and hides the inactive ones', () {
      // Act
      final cash = groupAccounts(all).first;

      // Assert
      expect(cash.count, 2);
      expect(cash.total, '19267.500');
      expect(cash.accounts, [primulaGargi, aliTawfiq]);
    });

    test('the inactive switch shows a switched-off account without changing the total', () {
      // Act
      final cash = groupAccounts(all, showInactive: true).first;

      // Assert
      expect(cash.accounts, contains(oldBox));
      expect(cash.total, '19267.500');
    });

    test('receivables keep owed to us and we owe apart, and fold the vendors into one row', () {
      // Act
      final receivables = groupAccounts(all).last;

      // Assert — the settled vendor is not listed
      expect(receivables.owedToUs, '630.000');
      expect(receivables.weOwe, '6000.000');
      expect(receivables.accounts, [primula, lender]);
      expect(receivables.combined, [vendor]);
      expect(receivables.combinedTotal, '-900.000');
    });

    test('a search narrows the rows but never the count or the total', () {
      // Act
      final groups = groupAccounts(all, query: 'علي');
      final cash = groups.first;

      // Assert
      expect(cash.accounts, [aliTawfiq]);
      expect(cash.count, 2);
      expect(cash.total, '19267.500');
      expect(cash.matches, isTrue);
      expect(groups[1].matches, isFalse);
    });

    test('a search reads أ and ا alike, and Arabic digits', () {
      // Arrange
      final ahmed = _account(10, 'أحمد ٢', AccountKind.cash, '1.00');

      // Act
      final cash = groupAccounts([ahmed], query: 'احمد 2').first;

      // Assert
      expect(cash.accounts, [ahmed]);
    });

    test('«إخفاء الصفرية» hides the zero accounts', () {
      // Act
      final cash = groupAccounts(all, hideZero: true).first;

      // Assert
      expect(cash.accounts, [primulaGargi]);
    });
  });

  group('AccountGroupsCubit', () {
    blocTest<AccountGroupsCubit, AccountGroupsView>(
      'starts with every group folded',
      build: AccountGroupsCubit.new,
      verify: (cubit) {
        expect(cubit.state.expanded, isEmpty);
        expect(cubit.state.combinedExpanded, isFalse);
      },
    );

    blocTest<AccountGroupsCubit, AccountGroupsView>(
      'a search opens the groups it finds something in, and clearing it leaves them open',
      build: AccountGroupsCubit.new,
      act: (cubit) => cubit
        ..search('مطبعة', all)
        ..search('', all),
      verify: (cubit) {
        expect(cubit.state.expanded, {AccountKind.payable});
        expect(cubit.state.combinedExpanded, isTrue);
        expect(cubit.state.query, '');
      },
    );

    blocTest<AccountGroupsCubit, AccountGroupsView>(
      'expand all opens every group and the combined row; collapse all folds them again',
      build: AccountGroupsCubit.new,
      act: (cubit) => cubit
        ..expandAll([AccountKind.cash, AccountKind.bank])
        ..collapseAll(),
      expect: () => [
        isA<AccountGroupsView>()
            .having((v) => v.expanded, 'expanded', {AccountKind.cash, AccountKind.bank})
            .having((v) => v.combinedExpanded, 'combined', isTrue),
        isA<AccountGroupsView>()
            .having((v) => v.expanded, 'expanded', isEmpty)
            .having((v) => v.combinedExpanded, 'combined', isFalse),
      ],
    );

    blocTest<AccountGroupsCubit, AccountGroupsView>(
      'a group opens and folds on its own',
      build: AccountGroupsCubit.new,
      act: (cubit) => cubit
        ..toggle(AccountKind.cash)
        ..toggle(AccountKind.bank)
        ..toggle(AccountKind.cash),
      verify: (cubit) => expect(cubit.state.expanded, {AccountKind.bank}),
    );
  });

  group('the accounts page', () {
    late _MockTreasuryRepository repository;
    late Session session;

    setUp(() async {
      await sl.reset();
      repository = _MockTreasuryRepository();
      session = Session()
        ..adopt(
          const AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: ['treasury.view']),
        );

      when(() => repository.accounts(activeOnly: any(named: 'activeOnly'))).thenAnswer(
        (_) async => Right(
          TreasuryAccounts(
            accounts: all,
            total: '47911.50',
            canViewAll: true,
            summary: const TreasurySummary(
              liquidity: '41083.50',
              custody: '6828.00',
              owedToUs: '630.00',
              weOwe: '6000.00',
              net: '42541.50',
            ),
          ),
        ),
      );
      when(() => repository.ownership()).thenAnswer((_) async => const Left(_offline));
      when(() => repository.inventoryValue()).thenAnswer((_) async => const Left(_offline));

      sl
        ..registerSingleton<Session>(session)
        ..registerLazySingleton(() => GetTreasuryAccounts(repository))
        ..registerLazySingleton(() => GetTreasuryOwnership(repository))
        ..registerLazySingleton(() => GetInventoryValue(repository))
        ..registerLazySingleton(() => RecordTreasuryOperation(repository))
        ..registerLazySingleton(() => SaveTreasuryAccount(repository))
        ..registerLazySingleton(() => GetTreasuryExpenses(repository))
        ..registerLazySingleton(() => ReverseTreasuryOperation(repository));
    });

    tearDown(() => sl.reset());

    Future<void> openThePage(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(1290, 4200)
        ..devicePixelRatio = 3;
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
            home: TreasuryPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens with every group folded, the liquidity on top, and its details folded', (
      tester,
    ) async {
      // Act
      await openThePage(tester);

      // Assert
      expect(find.text('إجمالي السيولة المتاحة'), findsOneWidget);
      expect(find.text('41,083.5 د.ل'), findsOneWidget);
      expect(find.text('الحسابات النقدية'), findsOneWidget);
      expect(find.text('الذمم المالية'), findsOneWidget);
      expect(find.text('بريمولا قرجي'), findsNothing);
      expect(find.byKey(const ValueKey('liquidity-details')), findsNothing);
    });

    testWidgets('the receivables group says owed to us and we owe apart', (tester) async {
      // Act
      await openThePage(tester);

      // Assert
      expect(find.byKey(const ValueKey('receivables-owed-to-us')), findsOneWidget);
      expect(find.text('لنا 630 د.ل'), findsOneWidget);
      expect(find.text('علينا 6,000 د.ل'), findsOneWidget);
    });

    testWidgets('the financial details open on request, with the net', (tester) async {
      // Arrange
      await openThePage(tester);

      // Act
      await tester.tap(find.byKey(const ValueKey('liquidity-details-toggle')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const ValueKey('summary-net')), findsOneWidget);
      expect(find.text('42,541.5 د.ل'), findsOneWidget);
    });

    testWidgets('«توسيع الكل» opens every group, and «طي الكل» folds them', (tester) async {
      // Arrange
      await openThePage(tester);

      // Act
      await tester.tap(find.text('توسيع الكل'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('بريمولا قرجي'), findsOneWidget);
      expect(find.text('المصرف'), findsOneWidget);
      expect(find.text('بريمولا'), findsOneWidget);
      expect(find.text('طي الكل'), findsOneWidget);

      // Act
      await tester.tap(find.text('طي الكل'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('بريمولا قرجي'), findsNothing);
    });

    testWidgets('a search opens only the group that holds the name', (tester) async {
      // Arrange
      await openThePage(tester);

      // Act
      await tester.enterText(find.byType(SearchField), 'علي');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('علي توفيق'), findsOneWidget);
      expect(find.text('المصرف'), findsNothing);
    });

    testWidgets('coming back from an account keeps the open groups and the scroll (§٢٦)', (
      tester,
    ) async {
      // Arrange — a phone-sized screen, so the list scrolls; an account page to go into and out of
      tester.view
        ..physicalSize = const Size(1290, 1800)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: '/treasury',
        routes: [
          GoRoute(path: '/treasury', builder: (context, state) => const TreasuryPage()),
          GoRoute(
            path: '/treasury/accounts/:id',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('رجوع'),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(430, 932),
          builder: (context, _) => MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      ScrollPosition list() => tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byKey(const PageStorageKey('treasury-accounts')),
              matching: find.byType(Scrollable),
            ).first,
          )
          .position;

      await tester.tap(find.byKey(const ValueKey('group-header-bank')));
      await tester.pumpAndSettle();
      await tester.drag(find.byKey(const PageStorageKey('treasury-accounts')), const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('المصرف'));
      await tester.pumpAndSettle();
      final scrolled = list().pixels;

      // Act — into the account, and back
      await tester.tap(find.text('المصرف'));
      await tester.pumpAndSettle();
      final leftThePage = find.byType(TreasuryPage).hitTestable().evaluate().isEmpty;
      await tester.tap(find.text('رجوع'));
      await tester.pumpAndSettle();

      // Assert — the bank group is still open, the others still folded, the list where it was
      expect(leftThePage, isTrue);
      expect(scrolled, greaterThan(0));
      expect(find.text('المصرف'), findsOneWidget);
      expect(find.text('بريمولا قرجي'), findsNothing);
      expect(list().pixels, scrolled);
    });

    testWidgets('a group opens on its own when tapped', (tester) async {
      // Arrange
      await openThePage(tester);

      // Act
      await tester.tap(find.byKey(const ValueKey('group-header-bank')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('المصرف'), findsOneWidget);
      expect(find.text('بريمولا قرجي'), findsNothing);
    });
  });
}

const _offline = Failure.network(message: 'offline');
