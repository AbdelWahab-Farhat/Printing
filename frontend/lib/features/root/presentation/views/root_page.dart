import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:dayaa/features/tickets/presentation/widgets/tickets_button.dart';
import 'package:dayaa/features/tools/presentation/widgets/tools_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The four tabs under one app bar. The bottom bar and the side menu around them belong to
/// [AppFrame], which keeps them on screen above the tabs as well.
///
/// **Why a shell and not an app bar per tab.** Each tab building its own would mean the bar
/// rebuilding on every switch — the title sliding — and four copies of the same widget to keep
/// in step. Here the bar is built once and only the body swaps.
///
/// [StatefulShellRoute.indexedStack] rather than a plain `IndexedStack` behind a counter: each
/// destination keeps its own navigation stack and its own scroll position, so leaving the
/// catalogue half-scrolled and coming back does not send the user to the top of a reloaded page.
class RootPage extends StatelessWidget {
  const RootPage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// The destinations, in the order they appear in the bar — and in the same order as the
  /// branches in [AppRouter], which is what `navigationShell.currentIndex` indexes into.
  ///
  /// المخزون sits where المنتجات used to: the workshop opens the stock every day and the
  /// catalogue once in a while, so the daily thing gets the bar and the rare thing moved to
  /// the drawer. It is also the one tab that carries a permission — the other three are
  /// readable by every role, so gating them would be rows of `null`.
  static const List<_Destination> _destinations = [
    _Destination(title: 'الرئيسية', label: 'الرئيسية', icon: _IconOf.home, path: Routes.home),
    _Destination(
      title: 'قائمة الطلبات',
      label: 'الطلبات',
      icon: _IconOf.orders,
      path: Routes.orders,
    ),
    _Destination(
      title: 'المخزن',
      label: 'المخزون',
      icon: _IconOf.warehouse,
      path: Routes.warehouse,
      permission: AppPermission.viewInventory,
    ),
    // **Three registers, one tab.** «العملاء» named only the first of them once الموردون and
    // المستثمرون moved out of the drawer and onto this screen — see [PartiesPage].
    _Destination(
      title: 'الجهات',
      label: 'الجهات',
      icon: _IconOf.customers,
      path: Routes.customers,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _destinations[navigationShell.currentIndex];

    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: Text(current.title),
        centerTitle: true,
        titleTextStyle: context.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: context.colorScheme.onSurface,
        ),
        backgroundColor: context.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        // The default hamburger is a Material glyph on both platforms; this one follows the
        // device like every other icon in the app. The drawer is the frame's, not this
        // scaffold's, so the same menu opens from every page.
        leading: IconButton(
          onPressed: () => AppFrame.openMenu(context),
          icon: Icon(AppIcons.menu),
          tooltip: 'القائمة',
        ),
        actions: [
          // **لا جرسَ هنا منذ ٢٠٢٦-١٠-٢٣**: انتقل إلى بطاقة الموظف في الرئيسية بجانب الدور، كبطاقة
          // بريمولا — طلبُ المالك. بوّابةُ المستثمر وحدها تُبقي جرسها في شريطها. See
          // `NotificationBell`.
          //
          // In the bar rather than under a drawer heading — الأدوات are the one thing in
          // this app that reads nothing and writes nothing, opened mid-order and left again, so
          // they belong where the hand already is instead of three taps away. See
          // [ToolsMenuButton].
          ToolsMenuButton(canQuotePrices: sl<Session>().can(AppPermission.viewProducts)),
          // Third beside them, and out of the drawer for the same reason الأدوات left it: the
          // designer opens the queue every morning and the employee opens it to see where the
          // thing they asked for got to, both of them on their way back to the screen they were
          // already on. Unlike الأدوات it carries a grant — there are records behind it.
          // **«التذاكر» منذ 2026-09-25**: تذاكرُ الدعم انتقلت إليه من الدرج، تبويباً ثانياً بجانب
          // التصميم. See [TicketsButton].
          const TicketsButton(),
          // The workshop-wide ledger — the door [WarehousesPage] hung off its own bar when it
          // lived behind the drawer. The shell owns the bar now, so the shell offers it, and
          // only on the tab it is about.
          if (current.icon == _IconOf.warehouse)
            IconButton(
              tooltip: 'سجل الحركات',
              onPressed: () => context.push(Routes.stockMovements),
              icon: Icon(AppIcons.history),
            ),
        ],
      ),
      body: navigationShell,
    );
  }
}

/// The bottom bar [AppFrame] shows under every signed-in page.
///
/// A tap on a tab goes to it and closes every page open above the tabs. Each branch holds a
/// single route, so going to it restores the tab as the user left it: same scroll, same filters.
class RootTabBar extends StatelessWidget {
  const RootTabBar({required this.tab, super.key});

  /// The tab beneath the current page, or null when the page was reached without the tabs
  /// under it (a cold deep link). Then no tab is marked.
  final int? tab;

  @override
  Widget build(BuildContext context) {
    final session = sl<Session>();
    const destinations = RootPage._destinations;

    // Rebuilt when the session changes, for the same reason [PermissionGate] listens: a
    // permission set really does change with the tree mounted — pulling to refresh the home
    // screen re-reads `/auth/me`, and so does the healing refresh after a 403.
    return ValueListenableBuilder<int>(
      valueListenable: session.revision,
      builder: (context, _, _) {
        // Gated, not greyed, exactly as the drawer's rows are: a tab whose every screen
        // this account cannot read is a tab to leave out. The branch's own redirect is the
        // boundary; this is the courtesy. The tab the user is *on* always stays, so a grant
        // revoked mid-visit cannot leave the bar pointing at nothing.
        final visible = [
          for (var i = 0; i < destinations.length; i++)
            if (destinations[i].permission == null ||
                session.can(destinations[i].permission!) ||
                i == tab)
              i,
        ];
        final selected = tab == null ? -1 : visible.indexOf(tab!);
        final marked = selected >= 0;

        return NavigationBar(
          // [NavigationBar] always marks one destination; with no tab beneath the page it
          // marks the first one invisibly.
          selectedIndex: marked ? selected : 0,
          onDestinationSelected: (index) => context.go(destinations[visible[index]].path),
          backgroundColor: context.colorScheme.surface,
          indicatorColor: marked ? context.colorScheme.primaryContainer : Colors.transparent,
          surfaceTintColor: Colors.transparent,
          height: 72.h,
          destinations: [
            for (final branch in visible)
              NavigationDestination(
                icon: Icon(destinations[branch].icon.outlined),
                selectedIcon: Icon(
                  marked ? destinations[branch].icon.filled : destinations[branch].icon.outlined,
                ),
                label: destinations[branch].label,
              ),
          ],
        );
      },
    );
  }
}

/// One tab: what the bar calls it, what the app bar calls it, and what it looks like.
///
/// Two strings because the two places have different room. "قائمة الطلبات" is the screen's
/// name and reads correctly at the top; in a four-tab bar it would be squeezed to "قائمة…".
class _Destination {
  const _Destination({
    required this.title,
    required this.label,
    required this.icon,
    required this.path,
    this.permission,
  });

  final String title;
  final String label;
  final _IconOf icon;

  /// Where the tab's branch lives; a tap on the tab goes here.
  final String path;

  /// What reading the tab's screen needs, when it needs anything: without the grant the tab
  /// is left out of the bar. Null for the tabs every role may read.
  final AppPermission? permission;
}

/// The two states a bar icon has, resolved per platform through [AppIcons].
///
/// An enum rather than two [IconData] fields on [_Destination], so a destination cannot be
/// declared with a filled icon from one idea and an outline from another.
enum _IconOf {
  home,
  orders,
  warehouse,
  customers;

  IconData get filled => switch (this) {
    _IconOf.home => AppIcons.home,
    _IconOf.orders => AppIcons.orders,
    _IconOf.warehouse => AppIcons.warehouse,
    _IconOf.customers => AppIcons.customers,
  };

  /// Material has a matching outline for each; Cupertino's set is filled-only, so the same
  /// glyph stands in and the selection indicator behind it carries the state.
  IconData get outlined => AppIcons.isCupertino
      ? filled
      : switch (this) {
          _IconOf.home => Icons.home_outlined,
          _IconOf.orders => Icons.receipt_long_outlined,
          _IconOf.warehouse => Icons.inventory_2_outlined,
          _IconOf.customers => Icons.people_alt_outlined,
        };
}
