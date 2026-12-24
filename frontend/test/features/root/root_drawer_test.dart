import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/storage/quick_access_store.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/root/presentation/widgets/root_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The sidebar, now that its rows are filed under headings.
///
/// The thing worth proving is that folding the list did not lose anything or leak anything: every
/// row still reachable, still under the heading it belongs to, and still absent for an account the
/// server would answer with 403 — including the heading itself, once nothing is left under it.
///
/// Arrange - Act - Assert throughout.
void main() {
  /// Everything the drawer asks for, so a test about layout is not silently a test about grants.
  const allGrants = [
    'products.view',
    'purchase_orders.view',
    'shipping_companies.view',
    'investors.view',
    'settings.view',
    'reports.pnl.view',
    'users.view',
    'roles.manage',
    'orders.archive.view',
    'design_tickets.view',
    'treasury.manage',
  ];

  /// Every screen the drawer can reach — the router has to know them, because tapping a row
  /// pushes one.
  const paths = [
    '/products',
    '/product-categories',
    '/business-fields',
    '/purchase-orders',
    '/shipping-companies',
    '/cities',
    '/investment',
    '/investment-settings',
    '/reports/profit-loss',
    '/employees',
    '/roles',
    '/settings',
    '/tools/qr',
    '/orders/archive',
    '/tools/bag-preview',
    '/treasury',
    '/treasury/settings',
    '/treasury/expense-categories',
    '/wallet-transactions',
  ];

  final scaffoldKey = GlobalKey<ScaffoldState>();

  /// [pins] is what this phone already has saved, per user id.
  Future<void> arrange(
    List<String> permissions, {
    int userId = 1,
    Map<int, List<String>> pins = const {},
  }) async {
    await Injector.reset();
    SharedPreferences.setMockInitialValues({
      for (final MapEntry(:key, :value) in pins.entries) QuickAccessStore.keyFor(key): value,
    });
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: userId, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
      )
      ..registerSingleton<QuickAccessStore>(
        QuickAccessStore(await SharedPreferences.getInstance()),
      );
  }

  List<String> saved(int userId) => sl<QuickAccessStore>().read(userId);

  tearDown(Injector.reset);

  Widget host({String initialLocation = '/'}) {
    Widget page(BuildContext context, GoRouterState state) => Scaffold(
      key: state.uri.path == initialLocation ? scaffoldKey : null,
      drawer: const RootDrawer(),
      body: const SizedBox.shrink(),
    );

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/', builder: page),
        for (final path in paths) GoRoute(path: path, builder: page),
      ],
    );

    return ScreenUtilInit(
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
    );
  }

  /// Opens the drawer on a phone-sized screen (the app's design size), since «الوصول السريع» on
  /// top pushes the last headings past the default 800×600 test surface. [phone] false keeps a
  /// size the test set itself.
  Future<void> open(WidgetTester tester, {String at = '/', bool phone = true}) async {
    if (phone) {
      tester.view
        ..physicalSize = const Size(430 * 3, 932 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(host(initialLocation: at));
    await tester.pumpAndSettle();
    scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();
  }

  testWidgets('closed, the drawer is headings and nothing else', (tester) async {
    // Arrange
    await arrange(allGrants);

    // Act
    await open(tester);

    // Assert — the headings are there and none of their rows is.
    expect(find.text('المنتجات والخدمات'), findsOneWidget);
    expect(find.text('المشتريات والتوصيل'), findsOneWidget);
    // **الاستثمار قسمٌ قائمٌ بذاته**، والتقاريرُ قسمٌ آخر — كانا واحداً يقرأ الصندوقَ تقريراً.
    expect(find.text('الاستثمار'), findsOneWidget);
    expect(find.text('التقارير المالية'), findsOneWidget);
    expect(find.text('الإدارة والصلاحيات'), findsOneWidget);
    expect(find.text('المنتجات'), findsNothing);
    expect(find.text('أوامر الشراء'), findsNothing);
  });

  testWidgets('a heading opens onto its own rows', (tester) async {
    // Arrange
    await arrange(allGrants);
    await open(tester);

    // Act
    await tester.tap(find.text('المنتجات والخدمات'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('المنتجات'), findsOneWidget);
    expect(find.text('تصنيفات المنتجات'), findsOneWidget);
    expect(find.text('مجالات العمل'), findsOneWidget);
  });

  testWidgets('opening one heading closes the one before it', (tester) async {
    // Arrange
    await arrange(allGrants);
    await open(tester);
    await tester.tap(find.text('المنتجات والخدمات'));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('المشتريات والتوصيل'));
    await tester.pumpAndSettle();

    // Assert — the second is open, the first has folded itself away.
    expect(find.text('أوامر الشراء'), findsOneWidget);
    expect(find.text('شركات التوصيل'), findsOneWidget);
    expect(find.text('مدن التوصيل'), findsOneWidget);
    expect(find.text('المنتجات'), findsNothing);
  });

  testWidgets('every row of the old drawer is still filed somewhere', (tester) async {
    // Arrange
    await arrange(allGrants);
    await open(tester);

    // Act — open each heading in turn and collect what falls out of it.
    final found = <String>{};
    for (final heading in const [
      'المنتجات والخدمات',
      'المشتريات والتوصيل',
      'الاستثمار',
      'التقارير المالية',
      'الإدارة والصلاحيات',
    ]) {
      // القسمُ المفتوحُ قبله يدفع ما تحته خارج الشاشة، فيُمرَّر إلى العنوان قبل نقره.
      await tester.scrollUntilVisible(find.text(heading), 120);
      await tester.pumpAndSettle();

      await tester.tap(find.text(heading));
      await tester.pumpAndSettle();
      for (final row in const [
        'المنتجات',
        'تصنيفات المنتجات',
        'مجالات العمل',
        'أوامر الشراء',
        'شركات التوصيل',
        'مدن التوصيل',
        'الصندوق الاستثماري',
        'الأرباح والخسائر',
        'الموظفون',
        'الأدوار والصلاحيات',
      ]) {
        if (find.text(row).evaluate().isNotEmpty) found.add(row);
      }
    }

    // Assert
    expect(found, hasLength(10));
  });

  testWidgets('a heading with nothing left under it does not appear', (tester) async {
    // Arrange — may read the catalogue, may not touch staff or roles.
    await arrange(['products.view']);

    // Act
    await open(tester);

    // Assert
    expect(find.text('المنتجات والخدمات'), findsOneWidget);
    expect(find.text('الإدارة والصلاحيات'), findsNothing);
    expect(find.text('الاستثمار والمالية'), findsNothing);
  });

  testWidgets('a row this reader may not open is not under its heading', (tester) async {
    // Arrange — orders yes, carriers no.
    await arrange(['purchase_orders.view']);
    await open(tester);

    // Act
    await tester.tap(find.text('المشتريات والتوصيل'));
    await tester.pumpAndSettle();

    // Assert — مدن التوصيل carries no grant at all, so it stays.
    expect(find.text('أوامر الشراء'), findsOneWidget);
    expect(find.text('مدن التوصيل'), findsOneWidget);
    expect(find.text('شركات التوصيل'), findsNothing);
  });

  testWidgets('الإعدادات stays a row of its own, outside every heading', (tester) async {
    // Arrange
    await arrange(allGrants);

    // Act
    await open(tester);

    // Assert
    expect(find.text('الإعدادات'), findsOneWidget);
  });

  testWidgets('الأدوات are not in this panel at all any more', (tester) async {
    // Arrange — every grant there is, so nothing is missing for want of a permission.
    await arrange(allGrants);

    // Act
    await open(tester);

    // Assert — neither the heading nor the rows it used to hold: they are an app bar button
    // beside the bell now, see [ToolsMenuButton]. An account granted nothing still reaches
    // them, which is what that widget's own test pins down.
    expect(find.text('الأدوات'), findsNothing);
    expect(find.text('إنشاء QR'), findsNothing);
    expect(find.text('معاينة التصميم'), findsNothing);
  });

  testWidgets('تذاكر التصميم are not in this panel any more either', (tester) async {
    // Arrange — `design_tickets.view` among the grants, so an absence here is a row that moved
    // and not a row that was hidden.
    await arrange(allGrants);
    await open(tester);

    // Act — under the heading they used to sit in.
    await tester.tap(find.text('المنتجات والخدمات'));
    await tester.pumpAndSettle();

    // Assert — the queue is an app bar button beside الأدوات now, see [TicketsButton];
    // that widget's own test pins down the grant it still carries.
    expect(find.text('تذاكر التصميم'), findsNothing);
  });

  testWidgets('«الدعم» is not in this panel any more: it is a tab in «التذاكر»', (tester) async {
    // Arrange — `support.view` added to the grants, so an absence here is a section that moved
    // and not one that was hidden (طلب المستخدم، 2026-09-25).
    await arrange([...allGrants, 'support.view']);

    // Act
    await open(tester);

    // Assert — the customers' tickets are «العملاء» beside «تصميم», behind [TicketsButton].
    expect(find.text('الدعم'), findsNothing);
    expect(find.text('تذاكر الدعم'), findsNothing);
  });

  testWidgets('the screen being read opens its heading and marks its row', (tester) async {
    // Arrange
    await arrange(allGrants);

    // Act — arriving straight at تصنيفات المنتجات, as a reload or a deep link does.
    await open(tester, at: '/product-categories');

    // Assert — the heading unfolded itself, and the row says which screen this is.
    expect(find.text('تصنيفات المنتجات'), findsOneWidget);
    final tile = tester.widget<ListTile>(
      find.ancestor(of: find.text('تصنيفات المنتجات'), matching: find.byType(ListTile)),
    );
    expect(tile.selected, isTrue);
  });

  testWidgets('the drawer scrolls rather than overflowing a short screen', (tester) async {
    // Arrange — a small phone, with a heading open on top of everything else.
    tester.view
      ..physicalSize = const Size(320 * 2, 480 * 2)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await arrange(allGrants);
    await open(tester, phone: false);

    // Act
    await tester.tap(find.text('المنتجات والخدمات'));
    await tester.pumpAndSettle();

    // Assert — no overflow was painted, and الإعدادات is still reachable at the foot.
    expect(tester.takeException(), isNull);
    expect(find.text('الإعدادات'), findsOneWidget);
  });

  testWidgets('الأرشيف is a heading of its own, not a row under الإدارة', (tester) async {
    // Arrange — §٨'s decision, and it breaks the panel's own rule that a heading gathers rows.
    // The alternative was filing it beside الموظفون and الأدوار, and it was rejected because of
    // who opens this screen and when: somebody hunting a طلبية that has gone missing, who
    // would not think to look for it under a heading about staff.
    await arrange(allGrants);

    // Act
    await open(tester);

    // Assert — folded like every other heading, so the row it holds is not on screen yet.
    expect(find.text('الأرشيف'), findsOneWidget);
    expect(find.text('أرشيف الطلبيات'), findsNothing);

    await tester.tap(find.text('الأرشيف'));
    await tester.pumpAndSettle();

    expect(find.text('أرشيف الطلبيات'), findsOneWidget);
  });

  testWidgets('الأرشيف is the last heading, after الإدارة والصلاحيات', (tester) async {
    // Arrange — the ordering is the half of the decision that is easy to lose. The panel is the
    // map of the system and every heading in it classifies a record; الأرشيف is a register like
    // the rest, and it comes last now that الأدوات have left the panel for the app bar.
    await arrange(allGrants);

    // Act
    await open(tester);

    // Assert — read down the panel by where each heading was painted.
    double top(String heading) => tester.getTopLeft(find.text(heading)).dy;

    expect(top('الأرشيف'), greaterThan(top('الإدارة والصلاحيات')));
    expect(find.text('الإعدادات'), findsOneWidget);
  });

  testWidgets('a reader without orders.archive.view is shown no الأرشيف at all', (tester) async {
    // Arrange — its own grant, separate from deleting and from restoring: whoever audits what
    // was removed is not necessarily whoever removes or brings back. And with the one row gone
    // the heading goes with it, by the same rule that takes الإدارة away from an account that
    // may open neither screen under it.
    await arrange(['users.view', 'roles.manage']);

    // Act
    await open(tester);

    // Assert — الإدارة is still there for the two rows this reader may open; الأرشيف is not.
    expect(find.text('الإدارة والصلاحيات'), findsOneWidget);
    expect(find.text('الأرشيف'), findsNothing);
    expect(find.text('أرشيف الطلبيات'), findsNothing);
  });

  testWidgets('the archive row opens the archive and nothing else', (tester) async {
    // Arrange — the row and the route are declared in two files, and a typo in either is a tap
    // that lands on go_router's error page rather than anywhere a test would notice.
    await arrange(allGrants);
    await open(tester);
    await tester.tap(find.text('الأرشيف'));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('أرشيف الطلبيات'));
    await tester.pumpAndSettle();

    // Assert — the drawer closed behind it, and no route was missing.
    expect(tester.takeException(), isNull);
    expect(find.text('أرشيف الطلبيات'), findsNothing);
  });

  testWidgets('الاستثمار is a heading of its own, and the fund is what it opens on', (
    tester,
  ) async {
    // Arrange — كان سطراً تحت «الاستثمار والمالية» بجانب تقريرين، فيُقرأ كأنه تقريرٌ ثالث.
    await arrange(allGrants);
    await open(tester);

    // Act
    await tester.tap(find.text('الاستثمار'));
    await tester.pumpAndSettle();

    // Assert — الصندوقُ أوّلُ ما فيه، وقواعدُه بجانبه.
    expect(find.text('الصندوق الاستثماري'), findsOneWidget);
    expect(find.text('إعدادات الاستثمار'), findsOneWidget);

    // **ولا بابَ للصفقات.** صارت دفعةَ شراءٍ داخلية لا كياناً يديره أحد؛ مسارُها قائمٌ ولا
    // شيء يقود إليه.
    expect(find.text('صفقات المستثمرين'), findsNothing);
  });

  testWidgets('a reader of investors who cannot read settings sees only the fund', (
    tester,
  ) async {
    // Arrange — حقّان لا واحد: الصندوقُ بـ`investors.view`، وقواعدُه بإعدادات الشركة.
    await arrange(['investors.view']);
    await open(tester);

    // Act
    await tester.tap(find.text('الاستثمار'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('الصندوق الاستثماري'), findsOneWidget);
    expect(find.text('إعدادات الاستثمار'), findsNothing);
  });

  testWidgets('تصنيفات المصروفات is a row of its own under المالية, beside the settings', (
    tester,
  ) async {
    // Arrange — كانت قسماً في آخر «إعدادات المالية»؛ صارت باباً وحدها.
    await arrange(allGrants);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصنيفات المصروفات'));
    await tester.pumpAndSettle();

    // Assert — the drawer closed behind it, and no route was missing.
    expect(tester.takeException(), isNull);
    expect(find.text('تصنيفات المصروفات'), findsNothing);
  });

  testWidgets('without treasury.manage, المالية offers the accounts alone', (tester) async {
    // Arrange — الإعداداتُ والتصنيفاتُ كلاهما خلف `treasury.manage`.
    await arrange([]);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('الحسابات والكاش'), findsOneWidget);
    expect(find.text('إعدادات المالية'), findsNothing);
    expect(find.text('تصنيفات المصروفات'), findsNothing);
  });

  testWidgets('«محفظتي» ليست في القائمة، ولا «المعاملات المالية» بلا صلاحية', (tester) async {
    // Arrange
    await arrange([]);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();

    // Assert — مدخلُها سطرُ الرئيسية وسطرُ المصمم، طلبُ صاحب العمل ٢٠٢٦-١١-٠٧.
    expect(find.text('محفظتي'), findsNothing);
    expect(find.text('المعاملات المالية'), findsNothing);
  });

  testWidgets('من يرى محافظ الموظفين وحدها يصل إلى «المعاملات المالية»', (tester) async {
    // Arrange
    await arrange(['users.wallet.view']);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المعاملات المالية'));
    await tester.pumpAndSettle();

    // Assert — the drawer closed behind it, and no route was missing.
    expect(tester.takeException(), isNull);
    expect(find.text('المعاملات المالية'), findsNothing);
  });

  testWidgets('whoever approves withdrawals alone finds «المعاملات المالية»', (tester) async {
    // Arrange
    await arrange(['users.wallet.approve_withdrawal']);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('المعاملات المالية'), findsOneWidget);
  });

  testWidgets('صفٌّ واحد لمن يملك الثلاث، فالبقية تبويباتٌ فيه', (tester) async {
    // Arrange
    await arrange(['customers.wallet.view', 'users.wallet.view', 'payments.online.view']);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('المعاملات المالية'), findsOneWidget);
    expect(find.text('حركات محافظ الموظفين'), findsNothing);
    expect(find.text('المدفوعات الإلكترونية'), findsNothing);
  });

  testWidgets('من يرى المدفوعات الإلكترونية وحدها يجد «المعاملات المالية»', (tester) async {
    // Arrange
    await arrange(['payments.online.view']);
    await open(tester);

    // Act
    await tester.tap(find.text('المالية'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('المعاملات المالية'), findsOneWidget);
  });
  testWidgets(
    '«مهام اليوم» is for follow-up employees, not administrators — they never get tasks',
    (tester) async {
      // Arrange — an administrator holding every follow-up grant
      await Injector.reset();
      sl.registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'المالك',
            phone: '0911234567',
            isAdmin: true,
            permissions: [
              'customer_followups.work',
              'customer_followups.view_all',
              'customer_followups.manage',
            ],
          ),
        ),
      );
      SharedPreferences.setMockInitialValues({});
      sl.registerSingleton<QuickAccessStore>(
        QuickAccessStore(await SharedPreferences.getInstance()),
      );
      await open(tester);

      // Act
      await tester.tap(find.text('متابعة العملاء'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('مهام اليوم'), findsNothing);
      expect(find.text('لوحة المتابعة'), findsOneWidget);
      expect(find.text('موظفو المتابعة'), findsOneWidget);
    },
  );

  testWidgets('a follow-up employee sees her list and not the board', (tester) async {
    // Arrange
    await arrange(['customer_followups.work']);
    await open(tester);

    // Act
    await tester.tap(find.text('متابعة العملاء'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('مهام اليوم'), findsOneWidget);
    expect(find.text('لوحة المتابعة'), findsNothing);
  });

  group('quick access', () {
    /// Six pages [allGrants] can open, all under the first two headings.
    const sixPins = [
      '/products',
      '/product-categories',
      '/business-fields',
      '/purchase-orders',
      '/shipping-companies',
      '/cities',
    ];

    testWidgets('with nothing pinned it offers to add pages', (tester) async {
      // Arrange
      await arrange(allGrants);

      // Act
      await open(tester);

      // Assert
      expect(find.text('الوصول السريع'), findsOneWidget);
      expect(find.text('0/6'), findsOneWidget);
      expect(find.text('إضافة صفحات'), findsOneWidget);
    });

    testWidgets('a page pinned from its heading shows on top and is saved', (tester) async {
      // Arrange
      await arrange(allGrants);
      await open(tester);

      // Act — «تعديل» opens the first heading, so its rows are there to pin.
      await tester.tap(find.text('تعديل'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('إضافة المنتجات إلى الوصول السريع'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();

      // Assert — on top and still under its heading, which is still open.
      expect(find.text('1/6'), findsOneWidget);
      expect(find.text('المنتجات'), findsNWidgets(2));
      expect(saved(1), ['/products']);
    });

    testWidgets('a seventh page cannot be pinned', (tester) async {
      // Arrange
      await arrange(allGrants, pins: {1: sixPins});
      await open(tester);

      // Act
      await tester.tap(find.text('تعديل'));
      await tester.pumpAndSettle();
      expect(find.text('6/6'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('المالية'), 120);
      await tester.tap(find.text('المالية'));
      await tester.pumpAndSettle();

      // Assert — the ＋ is there but dead, and nothing was added.
      final add = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('إضافة الحسابات والكاش إلى الوصول السريع'),
          matching: find.byType(IconButton),
        ),
      );
      expect(add.onPressed, isNull);
      expect(saved(1), sixPins);
    });

    testWidgets('a pinned page is removed with its − while editing', (tester) async {
      // Arrange
      await arrange(allGrants, pins: {1: ['/products', '/employees']});
      await open(tester);

      // Act
      await tester.tap(find.text('تعديل'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.unpin).first);
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('1/6'), findsOneWidget);
      expect(saved(1), ['/employees']);
    });

    testWidgets('each employee on the phone sees their own pins', (tester) async {
      // Arrange — two people have pinned on this phone; the second is signed in.
      await arrange(allGrants, userId: 2, pins: {1: ['/products'], 2: ['/employees']});

      // Act
      await open(tester);

      // Assert — no heading is open, so a row on screen is a pinned row.
      expect(find.text('الموظفون'), findsOneWidget);
      expect(find.text('المنتجات'), findsNothing);
    });

    testWidgets('a pin whose permission was taken away is hidden but kept', (tester) async {
      // Arrange — pinned الموظفون once; may no longer read staff.
      await arrange(['products.view'], pins: {1: ['/employees', '/products']});

      // Act
      await open(tester);

      // Assert — hidden and not counted, but still saved for when the grant comes back.
      expect(find.text('الموظفون'), findsNothing);
      expect(find.text('المنتجات'), findsOneWidget);
      expect(find.text('1/6'), findsOneWidget);
      expect(saved(1), ['/employees', '/products']);
    });

    testWidgets('a pinned row opens its screen and closes the drawer', (tester) async {
      // Arrange
      await arrange(allGrants, pins: {1: ['/employees']});
      await open(tester);

      // Act
      await tester.tap(find.text('الموظفون'));
      await tester.pumpAndSettle();

      // Assert
      expect(tester.takeException(), isNull);
      expect(find.text('الموظفون'), findsNothing);
    });

    testWidgets('the screen being read is lit once, in quick access', (tester) async {
      // Arrange
      await arrange(allGrants, pins: {1: ['/product-categories']});

      // Act — its heading unfolds too, so the row is drawn twice.
      await open(tester, at: '/product-categories');

      // Assert
      final tiles = tester.widgetList<ListTile>(
        find.ancestor(of: find.text('تصنيفات المنتجات'), matching: find.byType(ListTile)),
      );
      expect(tiles, hasLength(2));
      expect(tiles.where((t) => t.selected), hasLength(1));
      expect(tiles.first.selected, isTrue);
    });
  });
}
