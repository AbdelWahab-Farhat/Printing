import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/storage/quick_access_store.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Whether معدلات تكلفة التصنيع appears in the drawer.
///
/// **Hidden, not removed.** The screen, its route, its permissions, its repository and its
/// tests are all still here and still passing — this drawer row is the only door to them, so
/// closing the door is the whole change. Flip this to `true` to reopen it.
///
/// A flag rather than a deleted block: the code stays compiled and covered, so it cannot rot
/// quietly while it is out of sight, and coming back is one word rather than an archaeology
/// exercise in the history.
const bool showManufacturingCostRates = false;

/// The sidebar: everything that is not a tab, filed under headings that open one at a time.
///
/// Signing out used to live at the bottom of this panel. It moved into الإعدادات with the rest
/// of the account, because two ways to do the irreversible thing is one more than necessary —
/// and a drawer is for going somewhere, which is what this now does.
///
/// **Why headings and not a flat list.** Eleven rows in one column is a list you read rather
/// than a list you aim at: nothing groups مدن التوصيل with شركات التوصيل, and المنتجات sits four
/// rows away from تصنيفات المنتجات. Folded, the panel is four lines and a destination is two
/// taps — and the second tap lands in a list of three, which is a glance rather than a search.
///
/// **One open at a time**, so the panel never grows past what a short screen shows: opening a
/// heading is also the gesture that closes the one before it, and nobody has to tidy up after
/// themselves.
///
/// Its own file rather than a private class in `root_page.dart`: the shell needs a
/// [StatefulNavigationShell] to build at all, and this does not — so out here it is testable
/// under a bare router, which is where its permission rules are pinned down.
///
/// **«الوصول السريع» sits above the headings**: up to [QuickAccessStore.max] rows the employee
/// picks from the headings below, saved on this phone per user. It is added on top; the
/// headings and their rows are unchanged, and only grow a ＋ / ✓ while the list is edited.
class RootDrawer extends StatefulWidget {
  const RootDrawer({super.key});

  @override
  State<RootDrawer> createState() => _RootDrawerState();
}

class _RootDrawerState extends State<RootDrawer> {
  /// Which heading the reader opened, and whether they have opened one at all.
  ///
  /// Two fields rather than one nullable, because "closed everything by hand" and "has not
  /// touched it yet" are different answers: the first must stay closed, the second falls back
  /// to the heading holding the screen currently on top.
  int? _open;
  bool _chosen = false;

  /// The saved quick-access routes, read once per signed-in user. May name screens this account
  /// can no longer open; those are filtered out when drawn, not deleted.
  List<String> _pins = const [];
  int? _pinsUserId;
  bool _pinsLoaded = false;

  /// Whether «تعديل» is on: rows under the headings pin instead of opening.
  bool _editing = false;

  void _loadPins(int? userId) {
    if (_pinsLoaded && _pinsUserId == userId) return;
    _pinsLoaded = true;
    _pinsUserId = userId;
    _pins = userId == null ? const [] : sl<QuickAccessStore>().read(userId);
  }

  /// Pins [route], or unpins it when it is pinned already. [shownCount] is how many pins are
  /// on screen, which is what the limit counts.
  void _togglePin(String route, int shownCount) {
    final next = List.of(_pins);
    if (next.contains(route)) {
      next.remove(route);
    } else if (shownCount < QuickAccessStore.max) {
      next.add(route);
    } else {
      return;
    }

    setState(() => _pins = next);
    final userId = _pinsUserId;
    if (userId != null) sl<QuickAccessStore>().write(userId, next);
  }

  /// The rows, in the order they appear, grouped as the panel groups them.
  ///
  /// Declared as data rather than as a column of widgets so the two rules that used to live in
  /// prose — the permission each row needs, and which heading it belongs under — are readable
  /// in one place, and so a heading can count its surviving rows before deciding to appear.
  static const List<_Section> _sections = [
    // المخزن sat in this group until it traded places with the المنتجات tab: the catalogue is
    // opened once in a while, the stock every day.
    //
    // **أصناف المخزون and مجموعات الأصناف are not here.** They were rows in this drawer while
    // their balances sat under a tab, which put the screen that *explains* «كيس شحن 25*35»
    // further away than the numbers it explains. They are segments of the المخزون tab now; see
    // [InventoryTabPage].
    _Section(
      title: 'المنتجات والخدمات',
      icon: _SectionIcon.products,
      items: [
        _Link(
          icon: _LinkIcon.products,
          label: 'المنتجات',
          route: Routes.products,
          permission: AppPermission.viewProducts,
        ),
        // Gated on *reading* products, not on managing them: somebody who may see the
        // catalogue may see how it is organised. Adding and renaming is hidden inside.
        _Link(
          icon: _LinkIcon.productCategory,
          label: 'تصنيفات المنتجات',
          route: Routes.productCategories,
          permission: AppPermission.viewProducts,
        ),
        // Not gated: `business_fields.view` is granted to every role, because the customer
        // form cannot be filled in without this list. The screen itself hides the controls an
        // account without `business_fields.manage` cannot use.
        _Link(
          icon: _LinkIcon.businessField,
          label: 'مجالات العمل',
          route: Routes.businessFields,
        ),
        // **«تذاكر التصميم» ليست هنا** — قرار المستخدم، ٢٠٢٦-٠٩-١٩. كانت صفّاً تحت هذا العنوان
        // على أن التصميم خدمةٌ من خدمات الورشة، وهو تصنيفٌ صادق لكنه يقيس الشاشة بما هي لا بمن
        // يفتحها: المصمّم يفتح الصفّ كل صباح، فصار أيقونةً في الشريط بجانب الأدوات — انظر
        // [TicketsButton]. وبقيت صلاحيّته معه، فما تحجبه هذه الرفوف يحجبه ذاك الزرّ.
      ],
    ),
    // **ولا «الدعم» أيضاً** (طلب المستخدم، ٢٠٢٦-٠٩-٢٥). كان قسماً من صفٍّ واحد، «تذاكر الدعم»،
    // وانتقل إلى خانة تذاكر التصميم في الشريط: «التذاكر» بتبويبين، «تصميم» و«العملاء». انظر
    // [TicketsButton] و`TicketsPage`.
    _Section(
      title: 'المشتريات والتوصيل',
      icon: _SectionIcon.purchaseOrders,
      items: [
        // The paperwork raised against the suppliers. Its own grant, not vendors.*: agreeing
        // terms with a supplier and raising an order against them are two jobs.
        _Link(
          icon: _LinkIcon.purchaseOrders,
          label: 'أوامر الشراء',
          route: Routes.purchaseOrders,
          permission: AppPermission.viewPurchaseOrders,
        ),
        // **النواقص belongs beside أوامر الشراء, not in a section of its own.** A shortage is
        // something to go out and buy; it sits in the same person's day as the paperwork above
        // it. And a heading exists to group rows — one row does not earn one.
        _Link(
          icon: _LinkIcon.shortages,
          label: 'النواقص',
          route: Routes.shortages,
          permission: AppPermission.viewShortages,
        ),
        // Gated: unlike the map of cities below, this list is not needed to fill any form in —
        // a carrier is chosen from the dispatch screen's own picker.
        _Link(
          icon: _LinkIcon.warehouse,
          label: 'شركات التوصيل',
          route: Routes.shippingCompanies,
          permission: AppPermission.viewShippingCompanies,
        ),
        _Link(icon: _LinkIcon.city, label: 'مدن التوصيل', route: Routes.cities),
        // How Nawris's governments and areas map onto the cities above: delivery setup, not
        // finance, so it sits here rather than beside the Nawris settlement link.
        _Link(
          icon: _LinkIcon.city,
          label: 'مناطق نورس',
          route: Routes.nawrisGeography,
          permission: AppPermission.viewCarrierParcels,
        ),
        // The office-pickup cities as branches: warehouse, accounts, employees, active switch.
        // INSTANT-ORDERS-PLAN.md §8.
        _Link(
          icon: _LinkIcon.city,
          label: 'إعدادات الفروع',
          route: Routes.branches,
          permission: AppPermission.manageBranches,
        ),
        // Filed here because it is the same kind of back-office reference data as أوامر
        // الشراء: a standing figure curated once and read by every order that reaches الطباعة.
        //
        // Hidden for now — see [showManufacturingCostRates].
        _Link(
          icon: _LinkIcon.manufacturingCostRates,
          label: 'معدلات تكلفة التصنيع',
          route: Routes.manufacturingCostRates,
          permission: AppPermission.viewManufacturingCostRates,
          shown: showManufacturingCostRates,
        ),
      ],
    ),
    // **الاستثمار قسمٌ قائمٌ بذاته، لا سطراً تحت غيره.**
    //
    // الصندوقُ كيانٌ واحد مستمرّ: كلُّ شيءٍ فيه — المستثمرون ونسبُهم وفتراتُه وأرباحُه — يُقرأ
    // من بابه هو. ودمجُه مع التقارير كان يقرأ كأنه تقريرٌ ثالث، وهو ليس تقريراً.
    //
    // **و«صفقات المستثمرين» ليست هنا عن قصد.** الصفقةُ صارت دفعةَ شراءٍ داخلية لا كياناً
    // يديره أحد — «لا أريد تحريك موضوع الصفقات للمستخدم» — فبابُها أُزيل من الواجهة. مسارُها
    // ما زال قائماً فلا شيء ضاع، لكن لا شيء يقود إليه.
    _Section(
      title: 'الاستثمار',
      icon: _SectionIcon.investorDeals,
      items: [
        _Link(
          icon: _LinkIcon.investorDeals,
          label: 'الصندوق الاستثماري',
          route: Routes.investmentFund,
          permission: AppPermission.viewInvestors,
        ),
        // **سجلُّ الناس، لا سجلُّ المال.** الصندوقُ يعرض من يملك وحداتٍ الآن؛ وهنا يُضاف من
        // لم يدخل بعد ويُقرأ كشفُ من خرج. كان بلا بابٍ في الواجهة منذ أن أُزيلت شاشةُ
        // الصفقات، فلم يكن يمكن إضافةُ مستثمرٍ أصلاً.
        _Link(
          icon: _LinkIcon.investors,
          label: 'المستثمرون',
          route: Routes.investors,
          permission: AppPermission.viewInvestors,
        ),
        _Link(
          icon: _LinkIcon.report,
          label: 'سجل الفترات',
          route: Routes.investmentPeriods,
          permission: AppPermission.viewInvestors,
        ),
        // خلف `settings.view` لا `investors.view`: قواعدُ الصندوق إعداداتُ شركةٍ لا سجلُّ
        // مستثمرين، وقد يملك المرءُ أحدهما دون الآخر.
        _Link(
          icon: _LinkIcon.settings,
          label: 'إعدادات الاستثمار',
          route: Routes.investmentSettings,
          permission: AppPermission.viewCompanySettings,
        ),
      ],
    ),
    // المالية — TREASURY-DESIGN §٢، القرار ٨. **بلا صلاحية، وعن قصد**: من يحمل حساباً باسمه —
    // عهدةُ مندوب، «مصرف علي» — يقرؤه بلا `treasury.view`، وهذا الصف طريقه الوحيد إليه. الشاشة
    // تُري كلَّ شخصٍ ما يسمح له الخادم برؤيته، وتقول ذلك حين لا يكون شيئاً.
    _Section(
      title: 'المالية',
      icon: _SectionIcon.treasury,
      items: [
        _Link(
          icon: _LinkIcon.treasury,
          label: 'الحسابات والكاش',
          route: Routes.treasury,
        ),
        // «المعاملات المالية» — حركات العملاء والموظفين والمدفوعات الإلكترونية، كلٌّ بصلاحيته.
        // واحدةٌ تكفي للصف، والشاشة تعرض ما تملكه. Docs/payments/CUSTOMER-WALLET.md.
        _Link(
          icon: _LinkIcon.wallet,
          label: 'المعاملات المالية',
          route: Routes.walletTransactions,
          anyOf: [
            AppPermission.viewCustomerWallets,
            AppPermission.viewEmployeeWallets,
            AppPermission.viewOnlinePayments,
          ],
        ),
        // تقرير النورس. صلاحيته صلاحية «تم التسوية» نفسها لا صلاحية تسوية الدفعات: يغلق الطلبيات.
        _Link(
          icon: _LinkIcon.treasury,
          label: 'تسوية ملف النورس',
          route: Routes.nawrisSettlement,
          permission: AppPermission.settleOrders,
        ),
        // «تسوية الدفعات» خرجت من هنا — صارت «مراجعة وتسوية الدفعات» تحت «حالات الدفع» في
        // الرئيسية، قرار صاحب العمل ٢٠٢٦-١٠-٠٨.
        // الافتراضيات والقواعد وتاريخ القفل ووجهة العهدة — للمالك. التصنيفاتُ صفٌّ وحدها أدناه.
        _Link(
          icon: _LinkIcon.settings,
          label: 'إعدادات المالية',
          route: Routes.treasurySettings,
          permission: AppPermission.manageTreasury,
        ),
        // **صفٌّ وحده، لا قسمٌ في آخر الإعدادات** — طلب المستخدم، ٢٠٢٦-١٠-٠١. كان تحت الحسابات
        // فلا يُبلغ إلا بتمريرٍ طويل، وهو قائمةٌ تُدار لا قاعدةٌ تُضبط. خلف الحقّ نفسه:
        // `treasury.manage` هو ما يكتب التصنيفات على الخادم.
        _Link(
          icon: _LinkIcon.expense,
          label: 'تصنيفات المصروفات',
          route: Routes.expenseCategories,
          permission: AppPermission.manageTreasury,
        ),
      ],
    ),
    _Section(
      title: 'التقارير المالية',
      icon: _SectionIcon.report,
      items: [
        // The one screen in the panel that is read rather than curated.
        _Link(
          icon: _LinkIcon.report,
          label: 'الأرباح والخسائر',
          route: Routes.profitAndLoss,
          permission: AppPermission.viewProfitAndLossReport,
        ),
        // Beside it rather than under it: the two are read together, and a person may hold
        // either grant without the other.
        _Link(
          icon: _LinkIcon.salesStatistics,
          label: 'إحصائيات المبيعات',
          route: Routes.salesStatistics,
          permission: AppPermission.viewSalesStatisticsReport,
        ),
      ],
    ),
    // «متابعة العملاء» — CUSTOMER-FOLLOWUP-PLAN.md. The list is the worker's, the settings the
    // manager's; somebody holding neither sees no heading.
    _Section(
      title: 'متابعة العملاء',
      icon: _SectionIcon.followups,
      items: [
        _Link(
          icon: _LinkIcon.followups,
          label: 'مهام اليوم',
          route: Routes.followups,
          permission: AppPermission.workCustomerFollowups,
          // The morning run never hands an administrator tasks.
          hiddenForAdmins: true,
        ),
        _Link(
          icon: _LinkIcon.report,
          label: 'لوحة المتابعة',
          route: Routes.followupBoard,
          anyOf: [
            AppPermission.viewAllCustomerFollowups,
            AppPermission.manageCustomerFollowups,
          ],
        ),
        _Link(
          icon: _LinkIcon.employees,
          label: 'موظفو المتابعة',
          route: Routes.followupWorkers,
          anyOf: [
            AppPermission.viewAllCustomerFollowups,
            AppPermission.manageCustomerFollowups,
          ],
        ),
        _Link(
          icon: _LinkIcon.settings,
          label: 'إعدادات المتابعة',
          route: Routes.followupSettings,
          permission: AppPermission.manageCustomerFollowups,
        ),
      ],
    ),
    _Section(
      title: 'الإدارة والصلاحيات',
      icon: _SectionIcon.employees,
      items: [
        _Link(
          icon: _LinkIcon.employees,
          label: 'الموظفون',
          route: Routes.employees,
          permission: AppPermission.viewUsers,
        ),
        _Link(
          icon: _LinkIcon.roles,
          label: 'الأدوار والصلاحيات',
          route: Routes.roles,
          permission: AppPermission.manageRoles,
        ),
        // The wording of the messages staff copy — ready and return to customers, and the
        // vendor message. Company settings, so behind `settings.view`; saving needs
        // `settings.manage`.
        _Link(
          icon: _LinkIcon.settings,
          label: 'نصوص الرسائل',
          route: Routes.customerMessages,
          permission: AppPermission.viewCompanySettings,
        ),
      ],
    ),
    // **عنوانٌ بصفٍّ واحد، وهو يخالف قاعدة الشريط عمداً** — قرار المستخدم، ٢٠٢٦-٠٩-١٠. البديل
    // كان دفنَه تحت «الإدارة والصلاحيات» بجانب «الموظفون» و«الأدوار»، ورُفض: الأرشيف بابٌ يُقصد
    // لذاته لا صنفٌ من الشاشات، ومن يفتحه إنما يفتحه للبحث عن طلبيةٍ ضائعة — فإخفاؤه خلف عنوانٍ
    // عن الموظفين يجعل الشاشة التي تُفتح في لحظة ارتباك أبعدَ ما تكون عن اليد.
    //
    // **آخر العناوين**، منذ خرجت «الأدوات» من هذا الدرج إلى جانب الجرس — انظر
    // [ToolsMenuButton]. والدرج كلّه اليوم خريطةُ النظام: كل عنوانٍ فيه يصنّف سجلّاً، والأرشيف
    // سجلّ. وهو كذلك يترك البابَ مفتوحاً لأرشيف العملاء والمنتجات لاحقاً، صفّاً يُضاف هنا بلا
    // إعادة ترتيب أيّ عنوانٍ آخر.
    //
    // وبصلاحيته وحده: من يقرأ الأرشيف ليس بالضرورة من يحذف منه أو يستعيد إليه.
    _Section(
      title: 'الأرشيف',
      icon: _SectionIcon.archive,
      items: [
        _Link(
          icon: _LinkIcon.orderArchive,
          label: 'أرشيف الطلبيات',
          route: Routes.archivedOrders,
          permission: AppPermission.viewOrderArchive,
        ),
      ],
    ),
  ];

  /// Where the router is, so a row can say «this is the screen you are reading».
  ///
  /// `maybeOf`, and the top state rather than this widget's own: a pushed screen is what the
  /// reader is looking at, and it is the row for *that* which has to light up.
  String get _location => GoRouter.maybeOf(context)?.state.uri.path ?? '';

  @override
  Widget build(BuildContext context) {
    final session = sl<Session>();

    return Drawer(
      backgroundColor: context.colorScheme.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
              child: Row(
                children: [
                  Image.asset('assets/images/logo.png', height: 44.w, width: 44.w),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'دعاية',
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Rebuilt when the session changes, for the same reason [PermissionGate] listens: a
            // permission set really does change with the tree mounted — pulling to refresh the
            // home screen re-reads `/auth/me`, and so does the healing refresh after a 403.
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: session.revision,
                builder: (context, _, _) => _sectionList(session),
              ),
            ),
            const Divider(height: 1),
            // Outside the headings and last, because it is where the panel ends rather than one
            // more place to go: the account, the theme, and the way out.
            _LinkTile(
              icon: AppIcons.settings,
              label: 'الإعدادات',
              route: Routes.settings,
              active: _isActive(Routes.settings),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  /// The headings, each with the rows this account may actually open.
  ///
  /// A list rather than a column: with a heading open on a short phone the panel is taller than
  /// the screen, and a drawer that clips its last row is a row nobody can reach.
  Widget _sectionList(Session session) {
    // Gated, not greyed: a link that only ever leads to a screen this account cannot read is a
    // row to leave out, not one to explain. The route guards it again — this is the courtesy,
    // that is the boundary. And a heading whose every row went that way is a heading that
    // promises nothing, so it goes too.
    final visible = [
      for (final section in _sections)
        if (section.itemsFor(session) case final items when items.isNotEmpty)
          (section: section, items: items),
    ];

    // Untouched, the panel opens itself on whatever screen is being read — so a reload or a
    // deep link lands with its own heading already unfolded, and the row beneath the finger.
    final holdingCurrent = visible.indexWhere((s) => s.items.any((i) => _isActive(i.route)));
    final open = _chosen ? _open : (holdingCurrent >= 0 ? holdingCurrent : null);

    // Quick access draws only rows this account can open now, so a pin whose permission was
    // taken away is hidden here (and kept saved) rather than leading to a 403.
    _loadPins(session.user?.id);
    final byRoute = {
      for (final s in visible)
        for (final item in s.items) item.route: item,
    };
    final pinned = [
      for (final route in _pins) ?byRoute[route],
    ].take(QuickAccessStore.max).toList();
    final pinnedRoutes = {for (final item in pinned) item.route};
    final full = pinned.length >= QuickAccessStore.max;

    void startEditing() => setState(() {
      _editing = true;
      // Something to pick from straight away.
      if (open == null && visible.isNotEmpty) {
        _chosen = true;
        _open = 0;
      }
    });

    // Offset by one: the quick-access block is the first entry, the headings follow it.
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      itemCount: visible.length + (byRoute.isEmpty ? 0 : 1),
      itemBuilder: (context, position) {
        if (byRoute.isNotEmpty && position == 0) {
          return _QuickAccess(
            pinned: pinned,
            editing: _editing,
            isActive: _isActive,
            onEdit: startEditing,
            onDone: () => setState(() => _editing = false),
            onUnpin: (item) => _togglePin(item.route, pinned.length),
          );
        }

        final index = byRoute.isEmpty ? position : position - 1;
        final (:section, :items) = visible[index];
        final isOpen = index == open;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: Icon(section.icon.data, color: context.colorScheme.onSurfaceVariant),
              title: Text(
                section.title,
                style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              // Turned rather than swapped: the arrow travelling from ‹ to ⌄ is what says the
              // heading moved, where two different glyphs would only say it changed.
              trailing: AnimatedRotation(
                turns: isOpen ? 0 : (Directionality.of(context) == TextDirection.rtl ? .25 : -.25),
                duration: const Duration(milliseconds: 180),
                child: Icon(AppIcons.expand, color: context.colorScheme.onSurfaceVariant),
              ),
              onTap: () => setState(() {
                _chosen = true;
                _open = isOpen ? null : index;
              }),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: isOpen
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in items)
                          _LinkTile(
                            icon: item.icon.data,
                            label: item.label,
                            route: item.route,
                            // Lit once: in quick access when it is pinned, here otherwise.
                            active:
                                !_editing &&
                                !pinnedRoutes.contains(item.route) &&
                                _isActive(item.route),
                            nested: true,
                            // While editing, a tap pins or unpins instead of opening; once six
                            // are pinned, an unpinned row does nothing.
                            navigates: !_editing,
                            onTap: _editing
                                ? _pinAction(item, pinnedRoutes, full, pinned.length)
                                : null,
                            trailing: _editing
                                ? _PinButton(
                                    label: item.label,
                                    pinned: pinnedRoutes.contains(item.route),
                                    onTap: _pinAction(item, pinnedRoutes, full, pinned.length),
                                  )
                                : null,
                          ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  /// Whether [route] is the screen on top — or the one it was pushed from.
  ///
  /// The prefix arm is what keeps «أوامر الشراء» lit while a single order is open on top of the
  /// list: a detail screen is somewhere *inside* its row, not somewhere else. The trailing
  /// slash is load-bearing — without it `/products` would claim `/product-categories`.
  bool _isActive(String route) =>
      _location == route || _location.startsWith('$route/');

  /// What tapping [item] does while editing: unpin it, pin it, or nothing when the list is full.
  VoidCallback? _pinAction(_Link item, Set<String> pinnedRoutes, bool full, int shownCount) =>
      pinnedRoutes.contains(item.route) || !full
      ? () => _togglePin(item.route, shownCount)
      : null;
}

/// «الوصول السريع»: the header with its count and «تعديل», then the pinned rows.
class _QuickAccess extends StatelessWidget {
  const _QuickAccess({
    required this.pinned,
    required this.editing,
    required this.isActive,
    required this.onEdit,
    required this.onDone,
    required this.onUnpin,
  });

  final List<_Link> pinned;
  final bool editing;
  final bool Function(String route) isActive;
  final VoidCallback onEdit;
  final VoidCallback onDone;
  final ValueChanged<_Link> onUnpin;

  @override
  Widget build(BuildContext context) {
    final muted = context.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Drawn like a heading, so it reads as one more entry in the same list.
        ListTile(
          leading: Icon(AppIcons.quickAccess, color: muted),
          title: Text(
            'الوصول السريع',
            style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${pinned.length}/${QuickAccessStore.max}',
                style: context.textTheme.bodySmall?.copyWith(color: muted),
              ),
              SizedBox(width: 4.w),
              TextButton(
                onPressed: editing ? onDone : onEdit,
                child: Text(editing ? 'تم' : 'تعديل'),
              ),
            ],
          ),
        ),
        if (editing)
          Padding(
            padding: EdgeInsetsDirectional.only(start: 32.w, end: 16.w, bottom: 4.h),
            child: Text(
              'اختر حتى ${QuickAccessStore.max} صفحات من الأقسام بالأسفل بزر ＋، أو احذف من هنا.',
              style: context.textTheme.bodySmall?.copyWith(color: muted, height: 1.6),
            ),
          ),
        if (pinned.isEmpty && !editing)
          ListTile(
            contentPadding: EdgeInsetsDirectional.only(start: 32.w, end: 16.w),
            leading: Icon(AppIcons.add, size: 20.w, color: context.colorScheme.primary),
            title: Text(
              'إضافة صفحات',
              style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.primary),
            ),
            onTap: onEdit,
          ),
        for (final item in pinned)
          _LinkTile(
            icon: item.icon.data,
            label: item.label,
            route: item.route,
            active: !editing && isActive(item.route),
            nested: true,
            navigates: !editing,
            onTap: editing ? () => onUnpin(item) : null,
            trailing: editing
                ? IconButton(
                    tooltip: 'إزالة ${item.label} من الوصول السريع',
                    onPressed: () => onUnpin(item),
                    icon: Icon(AppIcons.unpin, color: context.colorScheme.error),
                  )
                : null,
          ),
        const Divider(height: 1),
      ],
    );
  }
}

/// The ＋ / ✓ on a heading's row while quick access is being edited. Greyed when six are
/// pinned and this row is not one of them.
class _PinButton extends StatelessWidget {
  const _PinButton({required this.label, required this.pinned, required this.onTap});

  final String label;
  final bool pinned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: pinned ? 'إزالة $label من الوصول السريع' : 'إضافة $label إلى الوصول السريع',
    onPressed: onTap,
    icon: Icon(
      pinned ? AppIcons.picked : AppIcons.pin,
      color: pinned ? context.colorScheme.primary : context.colorScheme.onSurfaceVariant,
    ),
  );
}

/// One heading and the rows filed under it.
class _Section {
  const _Section({required this.title, required this.icon, required this.items});

  final String title;
  final _SectionIcon icon;
  final List<_Link> items;

  /// The rows this account may open. Empty means the heading itself is not drawn.
  List<_Link> itemsFor(Session session) => [
    for (final item in items)
      if (item.shown && item.isOpenTo(session)) item,
  ];
}

/// One row: where it goes, and what it takes to be allowed there.
class _Link {
  const _Link({
    required this.icon,
    required this.label,
    required this.route,
    this.permission,
    this.anyOf = const [],
    this.shown = true,
    this.hiddenForAdmins = false,
  });

  final _LinkIcon icon;
  final String label;
  final String route;

  /// What reading the screen needs, when it needs anything. Null for the lists every role may
  /// read — a form somewhere cannot be filled in without them.
  final AppPermission? permission;

  /// لشاشةٍ تجمع قوائم، لكلٍّ صلاحيته: واحدةٌ من هذه تكفي، مكان [permission].
  final List<AppPermission> anyOf;

  /// Whether the row is offered at all, permissions aside. See [showManufacturingCostRates].
  final bool shown;

  /// For a screen of one's own work that an administrator never has: they pass every permission
  /// check, so without this they would be shown a list that is always empty.
  final bool hiddenForAdmins;

  bool isOpenTo(Session session) {
    if (hiddenForAdmins && session.isAdmin) return false;

    return anyOf.isNotEmpty
        ? session.canAny(anyOf)
        : permission == null || session.can(permission!);
  }
}

/// The glyphs, behind an enum because [AppIcons] resolves per platform at runtime and the rows
/// above are `const`.
enum _SectionIcon {
  products,
  purchaseOrders,
  investorDeals,
  report,
  employees,
  archive,
  treasury,
  followups;

  IconData get data => switch (this) {
    _SectionIcon.treasury => AppIcons.treasury,
    _SectionIcon.followups => AppIcons.phone,
    _SectionIcon.products => AppIcons.products,
    _SectionIcon.purchaseOrders => AppIcons.purchaseOrders,
    _SectionIcon.investorDeals => AppIcons.investorDeals,
    _SectionIcon.report => AppIcons.report,
    _SectionIcon.employees => AppIcons.employees,
    // The same glyph the row under it carries. A heading of one row is the one place in this
    // panel where two icons would say the same thing twice, and picking a *different* one to
    // avoid the repetition would be inventing a distinction that is not there.
    _SectionIcon.archive => AppIcons.archive,
  };
}

/// The same trick for the rows. Each keeps the glyph it had as a row of the flat drawer.
enum _LinkIcon {
  settings,
  products,
  productCategory,
  businessField,
  purchaseOrders,
  shortages,
  warehouse,
  city,
  manufacturingCostRates,
  investorDeals,
  investors,
  report,
  salesStatistics,
  employees,
  roles,
  orderArchive,
  treasury,
  wallet,
  expense,
  followups;

  IconData get data => switch (this) {
    _LinkIcon.followups => AppIcons.today,
    _LinkIcon.treasury => AppIcons.treasury,
    _LinkIcon.wallet => AppIcons.wallet,
    _LinkIcon.expense => AppIcons.expense,
    _LinkIcon.products => AppIcons.products,
    _LinkIcon.productCategory => AppIcons.productCategory,
    _LinkIcon.businessField => AppIcons.businessField,
    _LinkIcon.purchaseOrders => AppIcons.purchaseOrders,
    _LinkIcon.shortages => AppIcons.error,
    _LinkIcon.warehouse => AppIcons.warehouse,
    _LinkIcon.city => AppIcons.city,
    _LinkIcon.manufacturingCostRates => AppIcons.manufacturingCostRates,
    _LinkIcon.settings => AppIcons.settings,
    _LinkIcon.investorDeals => AppIcons.investorDeals,
    _LinkIcon.investors => AppIcons.investors,
    _LinkIcon.report => AppIcons.report,
    _LinkIcon.salesStatistics => AppIcons.products,
    _LinkIcon.employees => AppIcons.employees,
    _LinkIcon.roles => AppIcons.roles,
    _LinkIcon.orderArchive => AppIcons.archive,
  };
}

/// A row that goes somewhere: under a heading, or — for الإعدادات — on its own at the foot.
class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.label,
    required this.route,
    required this.active,
    this.nested = false,
    this.navigates = true,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String route;

  /// Whether a tap opens [route]. Off while quick access is edited, when [onTap] (if any)
  /// pins or unpins instead.
  final bool navigates;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Whether this is the screen being read. Drawn as a tint rather than a bolder weight, so the
  /// row does not change width when the reader arrives on it.
  final bool active;

  /// Whether it sits under a heading — indented and a shade quieter, so the eye reads the
  /// headings as the list and the rows as its contents.
  final bool nested;

  @override
  Widget build(BuildContext context) {
    final tint = active ? context.colorScheme.primary : null;

    return ListTile(
      selected: active,
      selectedTileColor: context.colorScheme.primaryContainer.withValues(alpha: .35),
      // Directional, because the indent belongs on the side the text starts from, and this app
      // is read from the right.
      contentPadding: nested
          ? EdgeInsetsDirectional.only(start: 32.w, end: 16.w)
          : EdgeInsetsDirectional.symmetric(horizontal: 16.w),
      leading: Icon(
        icon,
        size: nested ? 20.w : null,
        color: tint ?? context.colorScheme.onSurfaceVariant,
      ),
      title: Text(
        label,
        style: nested
            ? context.textTheme.bodyMedium?.copyWith(
                color: tint ?? context.colorScheme.onSurfaceVariant,
              )
            : context.textTheme.bodyLarge?.copyWith(color: tint),
      ),
      trailing: trailing,
      onTap: !navigates
          ? onTap
          : () {
              // Closed first: leaving the drawer open behind the screen it opened means finding
              // it still there on the way back. Opened through the frame so a page from the
              // menu replaces the one before it instead of piling up above the tabs.
              Navigator.of(context).pop();
              AppFrame.openFromMenu(context, route);
            },
    );
  }
}
