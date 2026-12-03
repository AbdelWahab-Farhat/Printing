// A harness, not a test: it draws the «متابعة العملاء» screens to PNGs, light and dark, with
// sample data, so the design can be checked without a phone or a database full of tasks. Named
// outside `test/` so `flutter test` never collects it.
//
//   PREVIEW_OUT=/tmp flutter test tool/preview/followups_preview.dart
//
// The bundled Almarai is registered under the family the theme asks for, and Material's icon
// font is loaded from the Flutter SDK so the glyphs draw instead of empty squares.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/theme.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_board_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_log_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_reassign_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_settings_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_workers_cubit.dart';
import 'package:dayaa/features/followups/presentation/views/customer_followup_log_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_board_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_reassign_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_settings_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_workers_page.dart';
import 'package:dayaa/features/followups/presentation/views/followups_page.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.now();

String _day(int offset) {
  final day = DateTime(_now.year, _now.month, _now.day + offset);

  return '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
}

String _ago(int days) =>
    _now.subtract(Duration(days: days)).toUtc().toIso8601String();

Map<String, dynamic> _customer(
  int id,
  String name,
  String code, {
  bool facebook = false,
}) => {
  'id': id,
  'code': code,
  'name': name,
  'phone': '0912345678',
  'social_links': [
    if (facebook) {'id': 1, 'url': 'https://facebook.com/shop$id'},
  ],
};

FollowupTask _task(Map<String, dynamic> json) => FollowupTask.fromJson({
  'message': 'أهلاً وسهلاً، نتمنى أن تكون الطلبية قد أعجبتكم.',
  'assignee': {'id': 1, 'name': 'هدى'},
  ...json,
});

final _tasks = [
  _task({
    'id': 1,
    'reason': {'key': 'callback', 'label': 'موعد متفق عليه'},
    'due_on': _day(-2),
    'days_late': 2,
    'customer': _customer(1, 'سارة بن علي', 'A133', facebook: true),
    'last_order_at': _ago(62),
    'last_attempt': {
      'id': 9,
      'outcome': {'key': 'interested', 'label': 'مهتم'},
      'note': 'تريد عرض سعر لـ 2000 كيس قبل العيد.',
      'contacted_at': _ago(10),
      'user': {'id': 1, 'name': 'هدى'},
    },
  }),
  _task({
    'id': 2,
    'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
    'due_on': _day(-1),
    'days_late': 1,
    'no_answer_count': 1,
    'customer': _customer(2, 'مخبز السنبلة', 'A262'),
    'last_order_at': _ago(95),
  }),
  _task({
    'id': 3,
    'reason': {'key': 'callback', 'label': 'موعد متفق عليه'},
    'due_on': _day(0),
    'customer': _customer(3, 'محمد الورفلي', 'A416'),
    'last_order_at': _ago(36),
  }),
  _task({
    'id': 4,
    'reason': {'key': 'delivered', 'label': 'بعد الاستلام'},
    'due_on': _day(0),
    'customer': _customer(4, 'حلويات الأمل', 'A522', facebook: true),
    'order': {'id': 1651, 'code': '1651'},
    'last_order_at': _ago(3),
  }),
  _task({
    'id': 5,
    'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
    'due_on': _day(0),
    'customer': _customer(5, 'بوتيك ليال', 'A441'),
    'last_order_at': _ago(120),
  }),
];

final _done = [
  _task({
    'id': 11,
    'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
    'due_on': _day(0),
    'customer': _customer(11, 'مطبعة النور', 'A310'),
    'outcome': {'key': 'order_created', 'label': 'تم إنشاء طلب'},
    'closed_at': _ago(0),
    'last_attempt': {
      'id': 31,
      'outcome': {'key': 'order_created', 'label': 'تم إنشاء طلب'},
      'note': 'طلب 500 كيس بنفس التصميم السابق.',
      'contacted_at': _ago(0),
      'order': {'id': 1702, 'code': '1702'},
    },
  }),
  _task({
    'id': 12,
    'reason': {'key': 'callback', 'label': 'موعد متفق عليه'},
    'due_on': _day(0),
    'customer': _customer(12, 'صيدلية الشفاء', 'A118'),
    'outcome': {'key': 'follow_up_later', 'label': 'متابعة لاحقاً'},
    'closed_at': _ago(0),
    'last_attempt': {
      'id': 32,
      'outcome': {'key': 'follow_up_later', 'label': 'متابعة لاحقاً'},
      'contacted_at': _ago(0),
      'callback_on': _day(4),
    },
  }),
];

Map<String, dynamic> _figures({int scale = 1}) => {
  'due': 96 ~/ scale,
  'done': 81 ~/ scale,
  'open': 15 ~/ scale,
  'late': 4 ~/ scale,
  'attempts': 132 ~/ scale,
  'contacts': 67 ~/ scale,
  'customers_contacted': 61 ~/ scale,
  'outcomes': [
    {'key': 'no_answer', 'label': 'لم يرد', 'count': 65 ~/ scale},
    {'key': 'interested', 'label': 'مهتم', 'count': 22 ~/ scale},
    {'key': 'follow_up_later', 'label': 'متابعة لاحقاً', 'count': 14 ~/ scale},
    {'key': 'order_created', 'label': 'تم إنشاء طلب', 'count': 9 ~/ scale},
    {'key': 'complaint', 'label': 'لديه شكوى', 'count': 4 ~/ scale},
    {'key': 'not_interested', 'label': 'غير مهتم', 'count': 15 ~/ scale},
    {'key': 'do_not_contact', 'label': 'لا يرغب بالتواصل', 'count': 3 ~/ scale},
  ],
  'orders': {
    'direct': {
      'count': 9 ~/ scale,
      'value': scale == 1 ? '12300.00' : '6150.00',
    },
    'after_contact': {
      'count': 5 ~/ scale,
      'value': scale == 1 ? '6120.00' : '2070.00',
    },
  },
};

final _board = FollowupBoard.fromJson({
  'from': _day(-20),
  'to': _day(0),
  'order_window_days': 14,
  'totals': _figures(),
  'employees': [
    {
      ..._figures(scale: 2),
      'user': {'id': 1, 'name': 'هدى'},
    },
    {
      ..._figures(scale: 3),
      'user': {'id': 2, 'name': 'ريم'},
    },
  ],
  'orders': [
    for (final (i, name) in [
      'حلويات الأمل',
      'مخبز السنبلة',
      'محمد الورفلي',
      'مطبعة النور',
      'بوتيك ليال',
      'صيدلية الشفاء',
      'مقهى الواحة',
    ].indexed)
      {
        'id': 1651 - i * 7,
        'code': '${1651 - i * 7}',
        'kind': i.isEven ? 'direct' : 'after_contact',
        'grand_total': '${2450 - i * 210}.00',
        'customer_name': name,
        'placed_at': _ago(i * 3 + 1),
        'user': {'id': 1, 'name': i.isEven ? 'هدى' : 'ريم'},
      },
  ],
});

final _log = FollowupLog.fromJson({
  'attempts': [
    {
      'id': 4,
      'reason': {'key': 'callback', 'label': 'موعد متفق عليه'},
      'outcome': {'key': 'follow_up_later', 'label': 'متابعة لاحقاً'},
      'note': 'تراجع الميزانية وترد علينا، طلبت اتصال يوم السبت.',
      'callback_on': _day(4),
      'contacted_at': _ago(0),
      'user': {'id': 1, 'name': 'هدى'},
    },
    {
      'id': 3,
      'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
      'outcome': {'key': 'interested', 'label': 'مهتم'},
      'note': 'تريد عرض سعر لـ 2000 كيس قبل العيد.',
      'callback_on': _day(-2),
      'contacted_at': _ago(10),
      'user': {'id': 1, 'name': 'هدى'},
    },
    {
      'id': 2,
      'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
      'outcome': {'key': 'no_answer', 'label': 'لم يرد'},
      'contacted_at': _ago(11),
      'user': {'id': 1, 'name': 'هدى'},
    },
    {
      'id': 1,
      'reason': {'key': 'delivered', 'label': 'بعد الاستلام'},
      'outcome': {'key': 'order_created', 'label': 'تم إنشاء طلب'},
      'contacted_at': _ago(89),
      'user': {'id': 2, 'name': 'ريم'},
      'order': {'id': 1402, 'code': '1402'},
    },
  ],
  'open_task': {
    'id': 1,
    'reason': {'key': 'callback', 'label': 'موعد متفق عليه'},
    'due_on': _day(4),
    'customer': _customer(1, 'سارة بن علي', 'A133', facebook: true),
    'assignee': {'id': 1, 'name': 'هدى'},
    'last_order_at': _ago(62),
    'message': 'أهلاً',
  },
  'marketing_opt_out': false,
});

const _workers = [
  FollowupWorker(
    id: 1,
    name: 'هدى',
    openFollowups: 9,
    lateFollowups: 2,
    doneToday: 4,
    employeeCode: 'E-07',
  ),
  FollowupWorker(
    id: 2,
    name: 'ريم',
    openFollowups: 7,
    lateFollowups: 2,
    doneToday: 3,
    employeeCode: 'E-12',
  ),
  FollowupWorker(id: 3, name: 'أشرف', openFollowups: 5, doneToday: 6),
];

class _Stub implements FollowupRepository {
  @override
  Future<Either<Failure, FollowupToday>> today({int? assigneeId}) async =>
      Right(
        FollowupToday(
          date: _day(0),
          tasks: _tasks,
          lateCount: 2,
          doneToday: 4,
          done: _done,
        ),
      );

  @override
  Future<Either<Failure, void>> record({
    required int customerId,
    required FollowupOutcome outcome,
    int? taskId,
    String? note,
    DateTime? callbackOn,
    int? orderId,
  }) async => const Right(null);

  @override
  Future<Either<Failure, List<FollowupLinkableOrder>>> linkableOrders(
    int customerId,
  ) async => const Right([]);

  @override
  Future<Either<Failure, FollowupBoard>> board({
    required DateTime from,
    required DateTime to,
    int? userId,
  }) async => Right(_board);

  @override
  Future<Either<Failure, Paginated<FollowupAttempt>>> boardAttempts(
    FollowupAttemptsFilter filter, {
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> reassignOne({
    required int taskId,
    required int toUserId,
  }) async => const Right(null);

  @override
  Future<Either<Failure, FollowupLog>> log(int customerId) async => Right(_log);

  @override
  Future<Either<Failure, bool>> setOptOut(
    int customerId, {
    required bool optOut,
  }) async => Right(optOut);

  @override
  Future<Either<Failure, FollowupSettings>> settings() async => const Right(
    FollowupSettings(
      dailyQuota: 5,
      lapsedDays: 60,
      deliveredAfterDays: 2,
      lapsedCooldownDays: 30,
      notInterestedCooldownDays: 90,
      deliveredCooldownDays: 3,
      noAnswerTries: 3,
      ownerDays: 90,
      offDays: [5],
    ),
  );

  @override
  Future<Either<Failure, FollowupSettings>> updateSettings(
    Map<String, Object> values,
  ) => settings();

  @override
  Future<Either<Failure, List<FollowupWorker>>> workers() async =>
      const Right(_workers);

  @override
  Future<Either<Failure, int>> reassignAll({
    required int fromUserId,
    required int toUserId,
    List<int>? taskIds,
  }) async => const Right(0);

  @override
  Future<Either<Failure, List<FollowupTask>>> openTasksOf(int userId) async =>
      Right(_tasks);
}

/// Each screen: its file name, the page, how tall to draw it, and what to do before the shot.
final _screens =
    <(String, Widget, double, Future<void> Function(WidgetTester)?)>[
      ('today', const FollowupsPage(), 1500, null),
      (
        'outcome',
        const FollowupsPage(),
        932,
        (tester) async {
          await tester.tap(find.text('تسجيل النتيجة').first);
          await tester.pumpAndSettle();
          await tester.tap(find.text('متابعة لاحقاً'));
          await tester.pump();
          await tester.tap(find.text('بعد 3 أيام'));
          await tester.pumpAndSettle();
        },
      ),
      (
        'done',
        const FollowupsPage(),
        932,
        (tester) async {
          await tester.tap(find.text('المنجزة اليوم (2)'));
          await tester.pumpAndSettle();
        },
      ),
      (
        'log',
        const CustomerFollowupLogPage(
          customerId: 1,
          customerName: 'سارة بن علي',
        ),
        1150,
        null,
      ),
      ('board', const FollowupBoardPage(), 2050, null),
      ('workers', const FollowupWorkersPage(), 1000, null),
      (
        'reassign',
        const FollowupReassignPage(),
        1100,
        (tester) async {
          await tester.tap(find.text('من').last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('هدى').last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('سارة بن علي'));
          await tester.tap(find.text('بوتيك ليال'));
          await tester.pumpAndSettle();
        },
      ),
      (
        'settings',
        const FollowupSettingsPage(),
        1650,
        (tester) async {
          await tester.tap(find.byTooltip('زيادة').at(2));
          await tester.pumpAndSettle();
        },
      ),
    ];

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final cairo = FontLoader('Cairo');
    for (final file in ['Almarai-Regular.ttf', 'Almarai-Bold.ttf']) {
      cairo.addFont(
        File(
          'assets/fonts/$file',
        ).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
      );
    }
    await cairo.load();

    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          File(
            '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
        );
      await icons.load();
    }
  });

  for (final dark in [false, true]) {
    for (final (name, page, height, prepare) in _screens) {
      testWidgets('draw $name (${dark ? 'dark' : 'light'})', (tester) async {
        await Injector.reset();
        final repository = _Stub();
        sl
          ..registerSingleton<Session>(
            Session()..adopt(
              const AuthUser(
                id: 1,
                name: 'هدى',
                phone: '0911234567',
                permissions: [
                  'customer_followups.work',
                  'customer_followups.view_all',
                  'customer_followups.manage',
                  'orders.manage',
                  'orders.view',
                  'settings.view',
                ],
              ),
            ),
          )
          ..registerFactoryParam<FollowupTodayCubit, int?, void>(
            (assigneeId, _) => FollowupTodayCubit(
              repository: repository,
              assigneeId: assigneeId,
            ),
          )
          ..registerFactory<FollowupBoardCubit>(
            () => FollowupBoardCubit(repository: repository),
          )
          ..registerFactory<FollowupWorkersCubit>(
            () => FollowupWorkersCubit(repository: repository),
          )
          ..registerFactory<FollowupReassignCubit>(
            () => FollowupReassignCubit(repository: repository),
          )
          ..registerFactory<FollowupSettingsCubit>(
            () => FollowupSettingsCubit(repository: repository),
          )
          ..registerFactoryParam<FollowupLogCubit, int, void>(
            (customerId, _) => FollowupLogCubit(
              repository: repository,
              customerId: customerId,
            ),
          );

        tester.view.physicalSize = Size(430 * 2, height * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final key = GlobalKey();
        final text = dark
            ? Typography.material2021().white
            : Typography.material2021().black;
        final theme = MaterialTheme(text.apply(fontFamily: 'Cairo'));

        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ScreenUtilInit(
              designSize: const Size(430, 932),
              builder: (context, _) => MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? theme.dark() : theme.light(),
                locale: const Locale('ar'),
                supportedLocales: const [Locale('ar')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: page,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (prepare != null) await prepare(tester);

        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '${Platform.environment['PREVIEW_OUT'] ?? '.'}/followups-$name-${dark ? 'dark' : 'light'}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
        });
      });
    }
  }
}
