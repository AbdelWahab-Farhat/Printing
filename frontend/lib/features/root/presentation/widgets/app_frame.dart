import 'dart:async';

import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/root/presentation/views/root_page.dart';
import 'package:dayaa/features/root/presentation/widgets/root_drawer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The frame around every signed-in page: the side menu and the bottom bar, built once and
/// kept while the pages inside it change.
///
/// **Why around every page and not only around the tabs.** The tabs used to own the bar, so
/// every page pushed above them covered it, and a page opened from the side menu offered only
/// a back arrow. Now the tabs and every page above them share one navigator inside this frame:
/// the bar stays on screen, the menu is one tap away, and a tap on a tab clears whatever was
/// opened above the tabs.
///
/// The bar and the menu button read the router's own match list instead of tracking it on the
/// side, so a deep link, a notification tap or a back swipe cannot leave them out of step with
/// what is on screen.
class AppFrame extends StatefulWidget {
  const AppFrame({required this.child, super.key});

  /// The navigator inside the frame: the tabs at its bottom, every pushed page above them.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'app-frame',
  );

  /// The frame's navigator, as go_router hands it to the shell builder.
  final Widget child;

  /// Opens the side menu of the frame [context] sits in. Does nothing outside a frame.
  static void openMenu(BuildContext context) =>
      context.findAncestorStateOfType<_AppFrameState>()?._openMenu();

  /// The ☰ button for a page opened from the side menu, or null for the default back arrow.
  ///
  /// The menu button replaces the arrow only on the first page above the tabs (or the first
  /// page of the frame, when it was reached without the tabs beneath it): there the back arrow
  /// would only lead to the tab the bottom bar already shows. Deeper pages keep the arrow,
  /// because there it leads somewhere the bar does not.
  ///
  /// Outside a frame (a widget test pumping the page on its own) the answer is always null.
  static Widget? menuButtonFor(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final page = ModalRoute.of(context)?.settings;
    if (router == null || page is! Page<Object?>) return null;

    final stack = _FrameStack.of(router);
    if (stack == null) return null;

    final at = stack.pages.indexWhere((match) => match.pageKey == page.key);
    if (at < 0 || at != stack.base) return null;

    return const _MenuButton();
  }

  /// Opens [route] from the side menu so the stack never grows past one page above the tabs.
  ///
  /// - Nothing above the tabs: push it.
  /// - One page above them: replace that page, so back still lands on the tab.
  /// - Deeper: go back to the tab first, then push it after the frame settles.
  ///
  /// Without a frame (the drawer's own tests) it simply pushes.
  static void openFromMenu(BuildContext context, String route) {
    final router = GoRouter.of(context);
    final stack = _FrameStack.of(router);

    if (stack == null || stack.above == 0) {
      unawaited(router.push<void>(route));

      return;
    }

    if (stack.above == 1) {
      unawaited(router.pushReplacement<void>(route));

      return;
    }

    router.go(stack.tabLocation ?? Routes.home);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(router.push<void>(route)));
  }

  @override
  State<AppFrame> createState() => _AppFrameState();
}

class _AppFrameState extends State<AppFrame> {
  final GlobalKey<ScaffoldState> _scaffold = GlobalKey<ScaffoldState>();

  GoRouter? _router;

  /// The futures `push` handed out for the pages open above the tabs, as of the last change.
  Set<Completer<Object?>> _waiting = const {};

  void _openMenu() => _scaffold.currentState?.openDrawer();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (identical(router, _router)) return;

    _router?.routerDelegate.removeListener(_settleLeftPages);
    _router = router..routerDelegate.addListener(_settleLeftPages);
    _waiting = _FrameStack.of(router)?.waiting ?? const {};
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_settleLeftPages);
    super.dispose();
  }

  /// Completes, with null, the `push` future of every page that left the frame without being
  /// popped: a tap on a tab, a page chosen from the menu, a notification that goes elsewhere.
  ///
  /// go_router completes that future only on a pop, so before this a screen that waited for a
  /// page to close (to read its numbers again) kept waiting forever once the bar made those
  /// exits possible. A null result is what a closed page with nothing to say returns anyway.
  ///
  /// Leaving the frame altogether (signing out) completes nothing: every waiting screen goes
  /// with it.
  void _settleLeftPages() {
    final router = _router;
    final stack = router == null ? null : _FrameStack.of(router);
    if (stack == null) return;

    final now = stack.waiting;
    for (final completer in _waiting) {
      if (!now.contains(completer) && !completer.isCompleted) completer.complete();
    }
    _waiting = now;
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);

    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final stack = _FrameStack.of(router);

        return Scaffold(
          key: _scaffold,
          drawer: const RootDrawer(),
          // In RTL the drawer and the iOS back swipe both start at the right edge. Above the
          // tabs the swipe has to win, so the drawer opens from its button only.
          drawerEnableOpenDragGesture: stack == null || stack.above == 0,
          body: widget.child,
          bottomNavigationBar: RootTabBar(tab: stack?.tab),
        );
      },
    );
  }
}

/// The ☰ that opens the frame's side menu, the same glyph and label the tabs use.
class _MenuButton extends StatelessWidget {
  const _MenuButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => AppFrame.openMenu(context),
      icon: Icon(AppIcons.menu),
      tooltip: 'القائمة',
    );
  }
}

/// What the frame's navigator holds, read from the router's current match list.
class _FrameStack {
  const _FrameStack(this.pages);

  /// The frame's pages bottom first, or null when the current location is outside the frame
  /// (the splash, the login screen, the investor portal) or the router has no frame at all.
  static _FrameStack? of(GoRouter router) {
    for (final match in router.routerDelegate.currentConfiguration.matches) {
      final route = match.route;
      if (match is ShellRouteMatch &&
          route is ShellRoute &&
          identical(route.navigatorKey, AppFrame.navigatorKey)) {
        return _FrameStack(match.matches);
      }
    }

    return null;
  }

  final List<RouteMatchBase> pages;

  /// The tabs, when they are the bottom page of the frame.
  ShellRouteMatch? get _tabs {
    final first = pages.isEmpty ? null : pages.first;

    return first is ShellRouteMatch && first.route is StatefulShellRoute ? first : null;
  }

  /// How many pages lie under the first page that is not a tab: one for the tabs, or none.
  int get base => _tabs == null ? 0 : 1;

  /// How many pages are open above the tabs.
  int get above => pages.length - base;

  /// The `push` futures of the pages open above the tabs. Only the frame's own pages: a page
  /// pushed inside a tab stays alive, offstage, while another tab is shown.
  Set<Completer<Object?>> get waiting => {
    for (final page in pages)
      if (page is ImperativeRouteMatch) page.completer,
  };

  /// The index of the tab beneath everything, or null when the frame was reached without one.
  int? get tab {
    final tabs = _tabs;
    if (tabs == null || tabs.matches.isEmpty) return null;

    final branches = (tabs.route as StatefulShellRoute).branches;
    final index = branches.indexWhere((branch) => branch.routes.contains(tabs.matches.first.route));

    return index < 0 ? null : index;
  }

  /// Where the tab beneath everything lives, for going back to it.
  String? get tabLocation {
    final tabs = _tabs;

    return tabs == null || tabs.matches.isEmpty ? null : tabs.matches.first.matchedLocation;
  }
}
