import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/storage/quick_access_store.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:dayaa/features/root/presentation/widgets/root_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The frame around every signed-in page: the bottom bar stays above the tabs, a page opened
/// from the side menu offers ☰ instead of a back arrow, and the menu never piles pages up.
///
/// The router here has the app's shape (the frame's shell route around the tabs and the pages
/// above them) with stand-in pages, so the frame is tested and not the screens.
///
/// Arrange - Act - Assert throughout.
void main() {
  late GoRouter router;

  setUp(() async {
    await Injector.reset();
    SharedPreferences.setMockInitialValues({});
    sl
      ..registerSingleton<Session>(
        Session()..adopt(const AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: [])),
      )
      ..registerSingleton<QuickAccessStore>(
        QuickAccessStore(await SharedPreferences.getInstance()),
      );
  });

  tearDown(Injector.reset);

  Future<void> pumpFrame(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: Routes.orders,
      routes: [
        ShellRoute(
          navigatorKey: AppFrame.navigatorKey,
          builder: (context, state, child) => AppFrame(child: child),
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) => Scaffold(body: shell),
              branches: [
                for (final path in [Routes.home, Routes.orders, Routes.warehouse, Routes.customers])
                  StatefulShellBranch(
                    routes: [GoRoute(path: path, builder: (_, _) => Text('tab $path'))],
                  ),
              ],
            ),
            for (final name in ['a', 'b', 'detail'])
              GoRoute(path: '/$name', builder: (_, _) => _Page(name)),
          ],
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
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
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> push(WidgetTester tester, String location) async {
    // Not awaited: the future completes only when the page closes.
    unawaited(router.push<void>(location));
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('a page opened above the tabs keeps the bottom bar and offers ☰', (tester) async {
    // Arrange
    await pumpFrame(tester);

    // Act
    await push(tester, '/a');

    // Assert — the bar is still there, still marking the tab underneath (الطلبات).
    expect(find.text('page a'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(selectedTab(tester), 1);
    expect(find.byIcon(AppIcons.menu), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('☰ opens the side menu', (tester) async {
    // Arrange
    await pumpFrame(tester);
    await push(tester, '/a');

    // Act
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(RootDrawer), findsOneWidget);
  });

  testWidgets('a page opened from another page keeps its back arrow', (tester) async {
    // Arrange
    await pumpFrame(tester);
    await push(tester, '/a');

    // Act
    await push(tester, '/detail');

    // Assert
    expect(find.text('page detail'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byIcon(AppIcons.menu), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a tap on a tab closes every page above the tabs', (tester) async {
    // Arrange
    await pumpFrame(tester);
    await push(tester, '/a');
    await push(tester, '/detail');

    // Act — the warehouse tab is hidden without its grant, so الجهات is the third one.
    await tester.tap(find.text('الجهات'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('tab ${Routes.customers}'), findsOneWidget);
    expect(find.text('page detail'), findsNothing);
    expect(find.text('page a'), findsNothing);
    expect(selectedTab(tester), 2);
    expect(router.routerDelegate.currentConfiguration.uri.path, Routes.customers);
  });

  testWidgets('the menu replaces the one page above the tabs', (tester) async {
    // Arrange
    await pumpFrame(tester);
    await push(tester, '/a');

    // Act
    AppFrame.openFromMenu(tester.element(find.text('page a')), '/b');
    await tester.pumpAndSettle();

    // Assert — b sits right on the tabs, so back from it lands on the tab.
    expect(find.text('page b'), findsOneWidget);
    expect(find.byIcon(AppIcons.menu), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('tab ${Routes.orders}'), findsOneWidget);
  });

  testWidgets('the menu from a deeper page clears the stack down to the tab', (tester) async {
    // Arrange
    await pumpFrame(tester);
    await push(tester, '/a');
    await push(tester, '/detail');

    // Act
    AppFrame.openFromMenu(tester.element(find.text('page detail')), '/b');
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('page b'), findsOneWidget);
    expect(find.byIcon(AppIcons.menu), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('tab ${Routes.orders}'), findsOneWidget);
    expect(find.text('page a'), findsNothing);
  });

  testWidgets('a screen waiting on a page hears back when a tab tap closes it', (tester) async {
    // Arrange — the home box's way: push, wait, read the numbers again.
    await pumpFrame(tester);
    var closed = 0;
    unawaited(router.push<void>('/a').then((_) => closed++));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('الجهات'));
    await tester.pumpAndSettle();

    // Assert
    expect(closed, 1);
  });

  testWidgets('the menu replacing a page lets its opener know it closed', (tester) async {
    // Arrange
    await pumpFrame(tester);
    var closed = 0;
    unawaited(router.push<void>('/a').then((_) => closed++));
    await tester.pumpAndSettle();

    // Act
    AppFrame.openFromMenu(tester.element(find.text('page a')), '/b');
    await tester.pumpAndSettle();

    // Assert — and b, still open, has not been answered for.
    expect(closed, 1);
    expect(find.text('page b'), findsOneWidget);
  });

  testWidgets('a back pop still hands its result to the opener, once', (tester) async {
    // Arrange
    await pumpFrame(tester);
    final results = <String?>[];
    unawaited(router.push<String>('/a').then(results.add));
    await tester.pumpAndSettle();

    // Act
    router.pop('saved');
    await tester.pumpAndSettle();

    // Assert
    expect(results, ['saved']);
  });

  testWidgets('outside a frame a page keeps the default back arrow', (tester) async {
    // Arrange — a plain router, as the screens' own tests have.
    final plain = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(path: '/a', builder: (_, _) => const _Page('a')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: plain));
    await tester.pumpAndSettle();

    // Act
    unawaited(plain.push<void>('/a'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byIcon(AppIcons.menu), findsNothing);
  });
}

/// A stand-in for a page from the side menu: its app bar asks the frame for its leading button.
class _Page extends StatelessWidget {
  const _Page(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: AppFrame.menuButtonFor(context), title: Text('page $name')),
      body: const SizedBox.shrink(),
    );
  }
}
