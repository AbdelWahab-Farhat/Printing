import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/core/widgets/profile_photo_sheet.dart';
import 'package:dayaa/features/customers/presentation/widgets/customer_picker_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/my_wallet_row.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_day_watch.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_home_box.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_cubit.dart';
import 'package:dayaa/features/home/presentation/widgets/employee_card.dart';
import 'package:dayaa/features/home/presentation/widgets/follow_up_alerts.dart';
import 'package:dayaa/features/home/presentation/widgets/payment_board.dart';
import 'package:dayaa/features/home/presentation/widgets/quick_actions.dart';
import 'package:dayaa/features/home/presentation/widgets/status_board.dart';
import 'package:dayaa/features/home/presentation/widgets/summary_tiles.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
import 'package:dayaa/features/instant_prices/presentation/widgets/instant_sale_section.dart';
import 'package:dayaa/features/internal_tickets/presentation/viewmodel/internal_tickets_home_cubit.dart';
import 'package:dayaa/features/internal_tickets/presentation/widgets/internal_tickets_card_section.dart';
import 'package:dayaa/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:dayaa/features/orders/models/orders_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The first screen of the signed-in app.
///
/// There is no `Scaffold` here and no app bar: this is a *body*. The frame around it — the bar,
/// the tabs, the drawer — belongs to the shell in `RootPage`, which is why switching tabs does
/// not rebuild it.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Screen-scoped and closed with the screen; `..load()` so the first frame is already
        // asking rather than waiting for someone to pull down.
        BlocProvider<HomeCubit>(create: (_) => sl<HomeCubit>()..load()),
        // تذاكرُ الموظفين على بطاقة الموظف — هنا لا في البطاقة، كي يعيد سحبُ التحديث قراءتها مع
        // الرئيسية. وتُسأل مع الرئيسية لا بعدها، فتصل الصفوفُ والبطاقةُ معاً.
        BlocProvider<InternalTicketsHomeCubit>(
          create: (_) => sl<InternalTicketsHomeCubit>()..load(),
        ),
        // محفظةُ الموظف على بطاقته، للسبب نفسه: يقرؤها سحبُ التحديث مع الرئيسية.
        BlocProvider<MyWalletCubit>(create: (_) => sl<MyWalletCubit>()..load()),
        // «متابعة العملاء» — only for those who get a daily list; nobody else sends the request.
        if (_HomeView.getsFollowupTasks)
          BlocProvider<FollowupTodayCubit>(create: (_) => sl<FollowupTodayCubit>()..load()),
        // «البيع الفوري» — the prices, for everybody who sells instantly: counter staff and the
        // managers above them (owner's call, 2026-12-02). Asked with the home, not after it.
        if (_HomeView.seesInstantPrices)
          BlocProvider<InstantPricesCubit>(create: (_) => sl<InstantPricesCubit>()..load()),
      ],
      // The follow-up box is today's only: read again when the app comes back on a later day.
      child: _HomeView.getsFollowupTasks
          ? const FollowupDayWatch(child: _HomeView())
          : const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();

  /// Whether this reader sells instantly, and so sees «البيع الفوري»'s prices: with its
  /// counters for counter staff, without them for whoever also runs the workshop (owner's call,
  /// 2026-12-02).
  static bool get seesInstantPrices => sl<Session>().can(AppPermission.createInstantOrders);

  /// Whether this reader is handed follow-up tasks: holds the work grant and is not an
  /// administrator — who passes every check but is never given tasks, and would only ever see
  /// the box at zero.
  static bool get getsFollowupTasks {
    final session = sl<Session>();

    return session.can(AppPermission.workCustomerFollowups) && !session.isAdmin;
  }
}

class _HomeViewState extends State<_HomeView> {
  GoRouter? _router;

  /// Whether the home screen was the page in front at the last route change.
  bool _wasInFront = true;

  /// A pull is running: [RefreshIndicator] draws its own spinner, so the slim bar stays away.
  bool _pulling = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `maybeOf`: a test may build the screen without a router, and then there is no way back
    // to watch for.
    final router = GoRouter.maybeOf(context);
    if (identical(router, _router)) return;

    _router?.routerDelegate.removeListener(_onRouteChanged);
    _router = router?..routerDelegate.addListener(_onRouteChanged);
    if (router != null) _wasInFront = _isInFront(router);
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  /// Read from the route information, not the delegate's match list: a `push` leaves the
  /// match list's own location on the page underneath, so `/` would still read as in front
  /// with a list open over it.
  static bool _isInFront(GoRouter router) =>
      router.routeInformationProvider.value.uri.path == Routes.home;

  /// Reads the numbers again whenever the screen comes back to the front — from a list it
  /// opened, a form, the orders tab or a page from the menu — because whatever was done there
  /// may have moved an order between the cards (dashboard.md §10, QA43). Quietly: the old
  /// numbers stay up until the new ones land, and the folds are not touched.
  void _onRouteChanged() {
    final router = _router;
    if (router == null || !mounted) return;

    final inFront = _isInFront(router);
    final cameBack = inFront && !_wasInFront;
    _wasInFront = inFront;

    if (cameBack) context.read<HomeCubit>().refresh();
  }

  Future<void> _pull() async {
    setState(() => _pulling = true);
    try {
      await Future.wait([
        context.read<HomeCubit>().refresh(),
        context.read<InternalTicketsHomeCubit>().load(),
        context.read<MyWalletCubit>().load(),
        if (_HomeView.getsFollowupTasks) context.read<FollowupTodayCubit>().load(),
        if (_HomeView.seesInstantPrices) context.read<InstantPricesCubit>().refresh(),
      ]);
    } finally {
      if (mounted) setState(() => _pulling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) => switch (state) {
        HomeInitial() || HomeLoading() => const _HomeSkeleton(),
        HomeFailure(:final failure) => _FailureView(
          message: failure.message,
          onRetry: context.read<HomeCubit>().load,
        ),
        HomeLoaded(:final user, :final summary, :final isRefreshing, :final refreshError) => Stack(
          children: [
            RefreshIndicator(
              onRefresh: _pull,
              child: _content(context, user, summary, refreshError),
            ),
            // A later refresh that the reader did not pull for (a retry, the way back to the
            // screen) shows as a slim bar over the top edge, and blocks nothing underneath.
            if (isRefreshing && !_pulling)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 2, semanticsLabel: 'جارٍ تحديث الأرقام'),
              ),
          ],
        ),
      },
    );
  }

  Widget _content(BuildContext context, AuthUser user, HomeSummary summary, Failure? error) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      children: [
        // The last refresh failed: the numbers below are the previous ones, kept rather
        // than zeroed, and this says so with a way to try again (QA28).
        if (error != null) ...[
          _RefreshErrorBanner(message: error.message, onRetry: context.read<HomeCubit>().refresh),
          SizedBox(height: 16.h),
        ],
        // ما ينتظر ردّي من تذاكر الموظفين على البطاقة نفسها، كبطاقة بريمولا — طلبُ المالك
        // ٢٠٢٦-١٠-٢٣. يُردّ من مكانه بلا فتح المحادثة، وبلا عدّادات.
        EmployeeCard(
          user: user,
          onChangePhoto: () => _changeMyPhoto(context, hasPhoto: user.photoUrl != null),
          // الجرسُ بجانب الدور، لا في الشريط — كبطاقة بريمولا.
          action: const NotificationBell(onCard: true),
          // سطرُ «محفظتي» تحت رأس البطاقة وفوق التذاكر — الخيار «أ»، ٢٠٢٦-١١-٠٦.
          bottom: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 14.h),
              const MyWalletRow(),
              const InternalTicketsCardSection(),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        if (_actionsFor(context) case final actions when actions.isNotEmpty) ...[
          QuickActions(actions: actions),
          SizedBox(height: 20.h),
        ],
        // The search, after the shortcuts (dashboard.md §2 item 4): for whoever may read
        // orders, and for counter staff, whose search reads every order (§11).
        if (summary.instant != null || sl<Session>().can(AppPermission.viewOrders)) ...[
          _OrderSearchBox(onTap: () => context.go(Routes.orders)),
          SizedBox(height: summary.instant == null ? 24.h : 16.h),
        ],
        // «البيع الفوري» (dashboard.md §2 item 5), from the instant-prices feature: the prices,
        // confirmed by each employee, and «إنشاء طلب فوري», which waits for confirmed prices.
        // Counter staff also get its «جديدة» and «تم الاستلام» counters (owner's decision 1,
        // 2026-12-02); whoever also runs the workshop reads the instant counters in the «الطلبات
        // الفورية» tab further down instead.
        if (summary.instant case final board?) ...[
          if (_HomeView.seesInstantPrices) ...[
            InstantSaleSection(
              board: board,
              showCounters: _isCounterOnly(summary),
              onNewOrder: () => context.push(Routes.newInstantOrder),
              onOpenStatus: (status) => _openInstantOrders(context, status),
            ),
            SizedBox(height: 24.h),
          ] else if (_isCounterOnly(summary)) ...[
            // Reads instant orders but may not sell: no prices to confirm, only the counters.
            OrderStatusBoard(
              statuses: const [],
              statusGroups: const [],
              instant: board,
              instantOnly: true,
              onOpenStatus: (status) => _openInstantOrders(context, status),
              onOpenInstantStatus: (status) => _openInstantOrders(context, status),
              onOpenLate: () => _openLateOrders(context),
            ),
            SizedBox(height: 24.h),
          ] else
            SizedBox(height: 8.h),
        ],
        // Counter staff never get the shop boards below, so their follow-up box closes the
        // counter layout instead of sitting above «تحتاج إلى متابعة».
        if (_isCounterOnly(summary) && _showsFollowups) ...[
          FollowupHomeBox(onOpen: () => _openFollowups(context)),
          SizedBox(height: 24.h),
        ],
        // **The counter layout ends there** (§11): an employee who sells but does not run
        // the workshop has no use for the shop-wide boards below — and hiding them hides
        // no order, the search still finds every one.
        if (!_isCounterOnly(summary)) ..._shopBoards(context, summary),
      ],
    );
  }

  /// Whether this reader gets a daily follow-up list — and so has the box and its Cubit.
  bool get _showsFollowups => _HomeView.getsFollowupTasks;

  /// «الصورة الشخصية» from the card: pick or remove, then upload. Backing out says nothing.
  Future<void> _changeMyPhoto(BuildContext context, {required bool hasPhoto}) async {
    final cubit = context.read<HomeCubit>();
    final change = await pickProfilePhotoChange(context, hasPhoto: hasPhoto);
    if (change == null || !context.mounted) return;

    final failure = await cubit.changePhoto(change);
    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);
    } else {
      context.showSuccess(
        change is RemoveProfilePhoto ? 'تم حذف الصورة الشخصية' : 'تم حفظ الصورة الشخصية',
      );
    }
  }

  /// Opens «مهام اليوم», and reads the box again on the way back: calls made there change it.
  Future<void> _openFollowups(BuildContext context) async {
    final cubit = context.read<FollowupTodayCubit>();
    await context.push<Object?>(Routes.followups);
    if (!cubit.isClosed) await cubit.load();
  }

  /// Whether this reader works the counter and not the workshop.
  bool _isCounterOnly(HomeSummary summary) =>
      summary.instant != null && !sl<Session>().can(AppPermission.manageOrders);

  List<Widget> _shopBoards(BuildContext context, HomeSummary summary) {
    // Each row is present only for whoever the server counted it for, and opens with the filter
    // it was counted with, so the number and the list it opens cannot disagree.
    final alerts = FollowUpAlerts(
      readyMessage: summary.readyMessage,
      returnMessage: summary.returnMessage,
      shortage: summary.shortage,
      onOpenReadyMessage: () => _openOrders(
        context,
        OrdersFilter(title: summary.readyMessage?.label ?? '', readyMessageSent: false),
      ),
      onOpenReturnMessage: () => _openOrders(
        context,
        OrdersFilter(title: summary.returnMessage?.label ?? '', returnMessageSent: false),
      ),
      onOpenShortage: () => _openOrders(
        context,
        OrdersFilter(title: summary.shortage?.label ?? '', hasShortage: true),
      ),
    );

    return [
      SummaryTiles(
        summary: summary,
        // Two of these switch tabs and two open a screen, and the difference is what
        // the number means: «الطلبات الكلية» *is* the orders tab, while «طلبات اليوم»
        // is a question the tab has no way to ask.
        onAllOrders: () => context.go(Routes.orders),
        onCustomers: () => context.go(Routes.customers),
        onDay: () =>
            _openOrders(context, OrdersFilter(title: 'طلبات اليوم', from: _today, to: _today)),
        onMonth: () => _openOrders(
          context,
          OrdersFilter(title: 'طلبات هذا الشهر', from: _firstOfMonth, to: _today),
        ),
      ),
      SizedBox(height: 24.h),
      // «متابعة العملاء» — the caller's own calls for today (CUSTOMER-FOLLOWUP-PLAN.md),
      // first among the queues to work through: the owner's choice of 2026-12-14.
      if (_showsFollowups) ...[
        FollowupHomeBox(onOpen: () => _openFollowups(context)),
        SizedBox(height: alerts.hasRows ? 16.h : 24.h),
      ],
      // «تحتاج إلى متابعة» (dashboard.md §4): the three queues somebody works through,
      // above the two boards that split every order along their axes.
      if (alerts.hasRows) ...[alerts, SizedBox(height: 24.h)],
      // **The money first, above the statuses.** It sat under fourteen status cards to
      // begin with, which meant the question the shop opens this screen to ask — «كم
      // طلبية لم تُدفع» — was two screens of scrolling away. Three cards ahead of
      // fourteen also reads better than the other way round.
      //
      // **Its own board, not three more status cards**, because the two axes cross: an
      // order can be finished and unpaid, or paid before it is printed, so this is
      // unanswerable from the statuses however they are arranged.
      PaymentBoard(
        payments: summary.payments,
        onOpen: (payment) => _openOrders(
          context,
          // The *payment* axis, so a card reading «غير مدفوعة ١٢» opens every unpaid
          // order whatever stage each is at — which is what the number counted.
          OrdersFilter(title: payment.label, paymentStatuses: [payment.status]),
        ),
        // «مراجعة وتسوية الدفعات» بجانب حالات الدفع — قرار صاحب العمل ٢٠٢٦-١٠-٠٨، بدل
        // القائمة الجانبية. لمن يراجع أو يسوّي، فالصفحة تُري كلَّ واحدٍ تبويباته.
        onReviewAndSettle:
            sl<Session>().can(AppPermission.reviewOrderPayments) ||
                sl<Session>().can(AppPermission.settleOrderPayments)
            ? () => context.push(Routes.paymentSettlement)
            : null,
      ),
      SizedBox(height: 24.h),
      OrderStatusBoard(
        statuses: summary.statuses,
        statusGroups: summary.statusGroups,
        instant: summary.instant,
        // The card's own word travels with it: this app holds no table of status names,
        // so the title of the screen it opens can only come from the card that opened it.
        // `normal`, because that is what the server counted the card from.
        onOpenStatus: (status) => _openOrders(
          context,
          OrdersFilter(title: status.label, statuses: [status.status], orderType: 'normal'),
        ),
        onOpenInstantStatus: (status) => _openInstantOrders(context, status),
        onOpenLate: () => _openLateOrders(context),
      ),
    ];
  }

  void _openInstantOrders(BuildContext context, OrderStatusCount status) => _openOrders(
    context,
    OrdersFilter(
      title: 'الطلبات الفورية — ${status.label}',
      statuses: [status.status],
      orderType: 'instant',
    ),
  );

  void _openLateOrders(BuildContext context) =>
      _openOrders(context, const OrdersFilter(title: 'طلبات فورية متأخرة', isLate: true));

  void _openOrders(BuildContext context, OrdersFilter filter) {
    // Pushed over the shell rather than switching to the orders tab: this screen shows exactly
    // what the card counted and titles itself with the card's own word, and the date cards
    // («طلبات اليوم») carry no status for the tab's filter to hold at all. A card that opens a
    // screen contradicting it is worse than a card that does nothing.
    context.push(Routes.ordersFiltered, extra: filter);
  }

  /// Today and the first of this month, as the plain days the API filters on.
  ///
  /// Formatted from the phone's own clock, which is the same day the person reading the screen
  /// is living in. Where that day *begins* is the server's business — it knows the shop's
  /// timezone and this does not.
  static String get _today => _day(DateTime.now());

  static String get _firstOfMonth {
    final now = DateTime.now();

    return _day(DateTime(now.year, now.month));
  }

  static String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Both shortcuts push over the shell rather than switching tabs.
  ///
  /// **The two things staff start most often, and nothing else.** Each opens the form itself,
  /// not the tab it lives on: a shortcut that lands on a list the user then has to find an "add"
  /// button on has not saved them anything — it has just moved the tap. The المخزن shortcut that
  /// used to sit here was neither of those things (it opened a screen for reading, which the
  /// drawer already offers by name), and taking an order is the errand this shop opens the app
  /// for.
  List<QuickAction> _actionsFor(BuildContext context) {
    return [
      // Behind `customers.manage`, like the order shortcut below: a branch employee adds a
      // customer only inside an instant sale (INSTANT-ORDERS-PLAN.md §9).
      if (sl<Session>().can(AppPermission.manageCustomers))
        QuickAction(
          label: 'عميل جديد',
          icon: AppIcons.addCustomer,
          onTap: () => context.push(Routes.addCustomer),
        ),
      // Left out entirely without `orders.manage`: the route redirects back to the customer, and
      // a shortcut that bounces the user where they came from reads as a broken button rather
      // than as a permission they do not hold.
      if (sl<Session>().can(AppPermission.manageOrders))
        QuickAction(
          label: 'طلبية جديدة',
          icon: AppIcons.addOrder,
          onTap: () => _takeOrder(context),
        ),
    ];
  }

  /// «طلبية جديدة» from a screen that is about nobody in particular.
  ///
  /// **So it asks who first.** The form itself has no customer field — `customer_id` is read on
  /// create and ignored afterwards, so an order cannot change hands, and naming the customer by
  /// *which screen you are on* is what makes the wrong one unnameable (NEW-ORDER-DESIGN.md §١).
  /// The home screen is about nobody, so the naming happens in the sheet before the form opens,
  /// and the same route does the rest.
  Future<void> _takeOrder(BuildContext context) async {
    final customer = await showCustomerPicker(context: context);

    // Backing out of the sheet is an ordinary ending: no form, no message.
    if (customer == null || !context.mounted) return;

    // The whole customer travels, so the form opens with their name in place instead of a
    // spinner — exactly what their own screen hands it.
    await context.push(Routes.newCustomerOrder(customer.id), extra: customer);
  }
}

/// «البحث عن طلب: الكود أو الهاتف» — opens the orders tab, whose search reads every order of every
/// branch, status and type (INSTANT-ORDERS-PLAN.md §10).
class _OrderSearchBox extends StatelessWidget {
  const _OrderSearchBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(AppIcons.search, color: scheme.onSurfaceVariant),
              SizedBox(width: 10.w),
              // Expanded, so a large text size wraps the hint inside the box rather than
              // cutting it or running past the edge (dashboard.md §8).
              Expanded(
                child: Text(
                  'البحث عن طلب: الكود أو الهاتف',
                  style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The shape of the page, drawn before its contents arrive.
///
/// A skeleton rather than a spinner: the layout does not jump when the data lands, and the wait
/// is spent looking at where the numbers will be rather than at a circle.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      children: [
        _SkeletonBox(height: 108.h, radius: 24.r),
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: _SkeletonBox(height: 76.h, radius: 20.r),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _SkeletonBox(height: 76.h, radius: 20.r),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        // The height of a status card, so the board does not grow under the reader's eyes when
        // the counts land: [StatusBoard] draws each one a little taller than it is wide.
        for (var row = 0; row < 2; row++) ...[
          Row(
            children: [
              Expanded(
                child: _SkeletonBox(height: 148.h, radius: 20.r),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _SkeletonBox(height: 148.h, radius: 20.r),
              ),
            ],
          ),
          SizedBox(height: 12.h),
        ],
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// «تعذّر تحديث الأرقام» over numbers that are still the previous ones, with a retry.
///
/// Inline and small rather than a page or a dialog: the board under it is still worth reading,
/// it is only possibly behind.
class _RefreshErrorBanner extends StatelessWidget {
  const _RefreshErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Material(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(14.w, 10.h, 6.w, 10.h),
        child: Row(
          children: [
            Icon(AppIcons.error, color: scheme.onErrorContainer),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'تعذّر تحديث الأرقام، المعروض هو آخر تحديث',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // The server's own Arabic, which usually says what went wrong.
                  Text(
                    message,
                    style: context.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 48.sp, color: context.colorScheme.error),
            SizedBox(height: 16.h),
            Text(
              // The server's own Arabic, not a generic apology: it usually says what to do.
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 20.h),
            FilledButton.icon(
              onPressed: onRetry,
              icon: Icon(AppIcons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tab whose screen has not been built yet.
///
/// Shipped on purpose: an empty tab that says so is honest, and the alternative — hiding the
/// destination until its screen exists — hides the shape of the app from the people testing it.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({required this.title, required this.icon, super.key});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56.sp, color: context.colorScheme.outline),
          SizedBox(height: 16.h),
          Text(
            title,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'قريباً',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
