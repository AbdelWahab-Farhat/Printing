import 'package:dayaa/features/customers/models/social_platform.dart';
import 'package:flutter/foundation.dart';

/// «متابعة العملاء» — Docs/customers/CUSTOMER-FOLLOWUP-PLAN.md.
///
/// Plain classes rather than Freezed: read from the server, drawn, and replaced wholesale after
/// every write — nothing here is copied field by field.

/// The seven answers an employee records, in the request's order.
enum FollowupOutcome {
  noAnswer('no_answer', 'لم يرد'),
  interested('interested', 'مهتم'),
  followUpLater('follow_up_later', 'متابعة لاحقاً'),
  orderCreated('order_created', 'تم إنشاء طلب'),
  complaint('complaint', 'لديه شكوى'),
  notInterested('not_interested', 'غير مهتم'),
  doNotContact('do_not_contact', 'لا يرغب بالتواصل');

  const FollowupOutcome(this.wire, this.label);

  final String wire;
  final String label;

  /// «متابعة لاحقاً» means nothing without the day.
  bool get requiresCallback => this == FollowupOutcome.followUpLater;

  /// Never with «لم يرد» (it comes back tomorrow by itself), and never against the customer's
  /// word. The server says the same; this only hides the date field.
  bool get allowsCallback =>
      this != FollowupOutcome.noAnswer &&
      this != FollowupOutcome.notInterested &&
      this != FollowupOutcome.doNotContact;
}

/// A server enum as it arrives: the key to branch on and the Arabic to show.
@immutable
class FollowupLabel {
  const FollowupLabel({required this.key, required this.label});

  factory FollowupLabel.fromJson(Map<String, dynamic> json) =>
      FollowupLabel(key: json['key'] as String, label: json['label'] as String);

  static FollowupLabel? maybe(Object? json) =>
      json is Map<String, dynamic> ? FollowupLabel.fromJson(json) : null;

  final String key;
  final String label;
}

/// One task card.
@immutable
class FollowupTask {
  const FollowupTask({
    required this.id,
    required this.reason,
    required this.dueOn,
    required this.daysLate,
    required this.noAnswerCount,
    required this.customerId,
    required this.customerName,
    required this.customerCode,
    required this.phone,
    required this.socialLinks,
    required this.message,
    this.agreedOn,
    this.orderId,
    this.orderCode,
    this.assigneeName,
    this.lastOrderAt,
    this.lastAttempt,
    this.outcome,
    this.closedAt,
  });

  factory FollowupTask.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>? ?? const {};
    final order = json['order'] as Map<String, dynamic>?;
    final assignee = json['assignee'] as Map<String, dynamic>?;
    final lastAttempt = json['last_attempt'] as Map<String, dynamic>?;

    return FollowupTask(
      id: json['id'] as int,
      reason: FollowupLabel.fromJson(json['reason'] as Map<String, dynamic>),
      dueOn: DateTime.parse(json['due_on'] as String),
      agreedOn: json['agreed_on'] == null
          ? null
          : DateTime.parse(json['agreed_on'] as String),
      daysLate: json['days_late'] as int? ?? 0,
      noAnswerCount: json['no_answer_count'] as int? ?? 0,
      customerId: customer['id'] as int? ?? 0,
      customerName: customer['name'] as String? ?? '',
      customerCode: customer['code'] as String?,
      phone: customer['phone'] as String?,
      socialLinks: [
        for (final link
            in customer['social_links'] as List<dynamic>? ?? const [])
          (link as Map<String, dynamic>)['url'] as String,
      ],
      orderId: order?['id'] as int?,
      orderCode: order?['code'] as String?,
      assigneeName: assignee?['name'] as String?,
      lastOrderAt: json['last_order_at'] == null
          ? null
          : DateTime.parse(json['last_order_at'] as String).toLocal(),
      lastAttempt: lastAttempt == null
          ? null
          : FollowupAttempt.fromJson(lastAttempt),
      message: json['message'] as String? ?? '',
      outcome: FollowupLabel.maybe(json['outcome']),
      closedAt: json['closed_at'] == null
          ? null
          : DateTime.parse(json['closed_at'] as String).toLocal(),
    );
  }

  /// How a closed task ended — null while it is open.
  final FollowupLabel? outcome;

  /// When it was closed — null while it is open.
  final DateTime? closedAt;

  final int id;

  /// `lapsed`, `delivered` or `callback`, with its Arabic.
  final FollowupLabel reason;
  final DateTime dueOn;

  /// The day the customer agreed, when an off day moved the task.
  final DateTime? agreedOn;
  final int daysLate;
  final int noAnswerCount;
  final int customerId;
  final String customerName;
  final String? customerCode;
  final String? phone;
  final List<String> socialLinks;

  /// The delivered order a post-delivery task is about.
  final int? orderId;
  final String? orderCode;
  final String? assigneeName;
  final DateTime? lastOrderAt;
  final FollowupAttempt? lastAttempt;

  /// The suggested text with the customer's name filled in, ready to copy.
  final String message;

  bool get isLate => daysLate > 0;

  /// The customer's first link on this platform, if they have one.
  String? linkOn(SocialPlatform platform) {
    for (final url in socialLinks) {
      if (SocialPlatform.of(url) == platform) return url;
    }

    return null;
  }
}

/// One line of «سجل المتابعة».
@immutable
class FollowupAttempt {
  const FollowupAttempt({
    required this.id,
    required this.outcome,
    required this.contactedAt,
    this.reason,
    this.note,
    this.callbackOn,
    this.userName,
    this.orderId,
    this.orderCode,
    this.customerId,
    this.customerName,
    this.customerCode,
  });

  factory FollowupAttempt.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final order = json['order'] as Map<String, dynamic>?;
    final customer = json['customer'] as Map<String, dynamic>?;

    return FollowupAttempt(
      customerId: customer?['id'] as int?,
      customerName: customer?['name'] as String?,
      customerCode: customer?['code'] as String?,
      orderId: order?['id'] as int?,
      orderCode: order?['code'] as String?,
      id: json['id'] as int,
      reason: FollowupLabel.maybe(json['reason']),
      outcome: FollowupLabel.fromJson(json['outcome'] as Map<String, dynamic>),
      note: json['note'] as String?,
      callbackOn: json['callback_on'] == null
          ? null
          : DateTime.parse(json['callback_on'] as String),
      contactedAt: DateTime.parse(json['contacted_at'] as String).toLocal(),
      userName: user?['name'] as String?,
    );
  }

  final int id;

  /// Null when it was recorded from the customer page with no task open.
  final FollowupLabel? reason;
  final FollowupLabel outcome;
  final String? note;
  final DateTime? callbackOn;
  final DateTime contactedAt;
  final String? userName;

  /// The order this «تم إنشاء طلب» is directly linked to — the id to open it, the code to show.
  final int? orderId;
  final String? orderCode;

  /// Sent only where a list spans customers — the board's attempt list. Null on a customer's
  /// own log, which already knows whose it is.
  final int? customerId;
  final String? customerName;
  final String? customerCode;
}

/// Which attempts a board number stands for — `scope` on `followups/board/attempts`.
enum FollowupAttemptScope {
  /// Every attempt recorded in the period («محاولات»).
  attempts('attempts'),

  /// Those where somebody answered («تواصل فعلي»).
  contacts('contacts'),

  /// The attempt that closed each task closed in the period («منجزة»).
  done('done');

  const FollowupAttemptScope(this.wire);

  final String wire;
}

/// The question behind a tapped board number: the board's period and employee, the scope, and
/// maybe one answer. [title] is what the list's app bar says it is showing.
@immutable
class FollowupAttemptsFilter {
  const FollowupAttemptsFilter({
    required this.from,
    required this.to,
    required this.title,
    this.scope = FollowupAttemptScope.attempts,
    this.userId,
    this.userName,
    this.outcome,
  });

  final DateTime from;
  final DateTime to;
  final String title;
  final FollowupAttemptScope scope;
  final int? userId;
  final String? userName;

  /// An outcome's wire value, e.g. `complaint`.
  final String? outcome;
}

/// An order «تم إنشاء طلب» may name — the picker in the outcome sheet.
@immutable
class FollowupLinkableOrder {
  const FollowupLinkableOrder({
    required this.id,
    required this.code,
    required this.statusLabel,
    required this.grandTotal,
    this.placedAt,
  });

  factory FollowupLinkableOrder.fromJson(Map<String, dynamic> json) =>
      FollowupLinkableOrder(
        id: json['id'] as int,
        code: json['code'] as String,
        statusLabel:
            (json['status'] as Map<String, dynamic>?)?['label'] as String? ??
            '',
        grandTotal: json['grand_total'] as String? ?? '0',
        placedAt: json['placed_at'] == null
            ? null
            : DateTime.parse(json['placed_at'] as String).toLocal(),
      );

  final int id;
  final String code;
  final String statusLabel;
  final String grandTotal;
  final DateTime? placedAt;
}

/// «لوحة المتابعة» — one employee's figures, or the totals.
@immutable
class FollowupBoardFigures {
  const FollowupBoardFigures({
    required this.due,
    required this.done,
    required this.open,
    required this.late,
    required this.attempts,
    required this.contacts,
    required this.customersContacted,
    required this.outcomes,
    required this.directCount,
    required this.directValue,
    required this.afterContactCount,
    required this.afterContactValue,
    this.userId,
    this.userName,
  });

  factory FollowupBoardFigures.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final orders = json['orders'] as Map<String, dynamic>? ?? const {};
    final direct = orders['direct'] as Map<String, dynamic>? ?? const {};
    final after = orders['after_contact'] as Map<String, dynamic>? ?? const {};

    return FollowupBoardFigures(
      userId: user?['id'] as int?,
      userName: user?['name'] as String?,
      due: json['due'] as int? ?? 0,
      done: json['done'] as int? ?? 0,
      open: json['open'] as int? ?? 0,
      late: json['late'] as int? ?? 0,
      attempts: json['attempts'] as int? ?? 0,
      contacts: json['contacts'] as int? ?? 0,
      customersContacted: json['customers_contacted'] as int? ?? 0,
      outcomes: [
        for (final row in json['outcomes'] as List<dynamic>? ?? const [])
          (
            key: (row as Map<String, dynamic>)['key'] as String? ?? '',
            label: row['label'] as String,
            count: row['count'] as int? ?? 0,
          ),
      ],
      directCount: direct['count'] as int? ?? 0,
      directValue: direct['value'] as String? ?? '0.00',
      afterContactCount: after['count'] as int? ?? 0,
      afterContactValue: after['value'] as String? ?? '0.00',
    );
  }

  final int? userId;
  final String? userName;
  final int due;
  final int done;
  final int open;
  final int late;
  final int attempts;
  final int contacts;
  final int customersContacted;
  /// Attempts per answer; `key` is the outcome's wire value, which the attempt list filters on.
  final List<({String key, String label, int count})> outcomes;
  final int directCount;
  final String directValue;
  final int afterContactCount;
  final String afterContactValue;
}

/// One order the board credits.
@immutable
class FollowupCreditedOrder {
  const FollowupCreditedOrder({
    required this.id,
    required this.code,
    required this.isDirect,
    required this.grandTotal,
    this.customerName,
    this.placedAt,
    this.userName,
  });

  factory FollowupCreditedOrder.fromJson(Map<String, dynamic> json) =>
      FollowupCreditedOrder(
        id: json['id'] as int,
        code: json['code'] as String,
        isDirect: json['kind'] == 'direct',
        grandTotal: json['grand_total'] as String? ?? '0',
        customerName: json['customer_name'] as String?,
        placedAt: json['placed_at'] == null
            ? null
            : DateTime.parse(json['placed_at'] as String).toLocal(),
        userName: (json['user'] as Map<String, dynamic>?)?['name'] as String?,
      );

  final int id;
  final String code;
  final bool isDirect;
  final String grandTotal;
  final String? customerName;
  final DateTime? placedAt;
  final String? userName;
}

/// «لوحة المتابعة» for a period.
@immutable
class FollowupBoard {
  const FollowupBoard({
    required this.from,
    required this.to,
    required this.windowDays,
    required this.totals,
    required this.employees,
    required this.orders,
  });

  factory FollowupBoard.fromJson(Map<String, dynamic> json) => FollowupBoard(
    from: json['from'] as String,
    to: json['to'] as String,
    windowDays: json['order_window_days'] as int? ?? 14,
    totals: FollowupBoardFigures.fromJson(
      json['totals'] as Map<String, dynamic>,
    ),
    employees: [
      for (final row in json['employees'] as List<dynamic>? ?? const [])
        FollowupBoardFigures.fromJson(row as Map<String, dynamic>),
    ],
    orders: [
      for (final row in json['orders'] as List<dynamic>? ?? const [])
        FollowupCreditedOrder.fromJson(row as Map<String, dynamic>),
    ],
  );

  final String from;
  final String to;
  final int windowDays;
  final FollowupBoardFigures totals;
  final List<FollowupBoardFigures> employees;
  final List<FollowupCreditedOrder> orders;
}

/// Today's list, as the server sends it.
@immutable
class FollowupToday {
  const FollowupToday({
    required this.date,
    required this.tasks,
    required this.lateCount,
    required this.doneToday,
    this.done = const [],
  });

  factory FollowupToday.fromJson(Map<String, dynamic> json) => FollowupToday(
    date: json['date'] as String,
    tasks: [
      for (final task in json['tasks'] as List<dynamic>? ?? const [])
        FollowupTask.fromJson(task as Map<String, dynamic>),
    ],
    lateCount: json['late_count'] as int? ?? 0,
    doneToday: json['done_today'] as int? ?? 0,
    done: [
      for (final task in json['done'] as List<dynamic>? ?? const [])
        FollowupTask.fromJson(task as Map<String, dynamic>),
    ],
  );

  final String date;
  final List<FollowupTask> tasks;
  final int lateCount;
  final int doneToday;

  /// «المنجزة اليوم» — closed with an outcome today, latest first; each carries its closing
  /// attempt as [FollowupTask.lastAttempt].
  final List<FollowupTask> done;
}

/// A customer's log: every attempt, the open task, and whether they opted out.
@immutable
class FollowupLog {
  const FollowupLog({
    required this.attempts,
    required this.optedOut,
    this.openTask,
  });

  factory FollowupLog.fromJson(Map<String, dynamic> json) => FollowupLog(
    attempts: [
      for (final attempt in json['attempts'] as List<dynamic>? ?? const [])
        FollowupAttempt.fromJson(attempt as Map<String, dynamic>),
    ],
    openTask: json['open_task'] == null
        ? null
        : FollowupTask.fromJson(json['open_task'] as Map<String, dynamic>),
    optedOut: json['marketing_opt_out'] as bool? ?? false,
  );

  final List<FollowupAttempt> attempts;
  final FollowupTask? openTask;
  final bool optedOut;
}

/// «إعدادات المتابعة» — every number the morning run reads.
@immutable
class FollowupSettings {
  const FollowupSettings({
    required this.dailyQuota,
    required this.lapsedDays,
    required this.deliveredAfterDays,
    required this.lapsedCooldownDays,
    required this.notInterestedCooldownDays,
    required this.deliveredCooldownDays,
    required this.noAnswerTries,
    required this.ownerDays,
    required this.offDays,
    this.orderWindowDays = 14,
  });

  factory FollowupSettings.fromJson(Map<String, dynamic> json) =>
      FollowupSettings(
        dailyQuota: json['daily_quota'] as int,
        lapsedDays: json['lapsed_days'] as int,
        deliveredAfterDays: json['delivered_after_days'] as int,
        lapsedCooldownDays: json['lapsed_cooldown_days'] as int,
        notInterestedCooldownDays: json['not_interested_cooldown_days'] as int,
        deliveredCooldownDays: json['delivered_cooldown_days'] as int,
        noAnswerTries: json['no_answer_tries'] as int,
        ownerDays: json['owner_days'] as int,
        orderWindowDays: json['order_window_days'] as int? ?? 14,
        offDays: [
          for (final day in json['off_days'] as List<dynamic>? ?? const [])
            day as int,
        ],
      );

  final int dailyQuota;
  final int lapsedDays;
  final int deliveredAfterDays;
  final int lapsedCooldownDays;
  final int notInterestedCooldownDays;
  final int deliveredCooldownDays;
  final int noAnswerTries;
  final int ownerDays;

  /// How long after a contact an order still counts as «after contact» (D12).
  final int orderWindowDays;

  /// ISO weekdays (1 = Monday … 7 = Sunday) with no tasks.
  final List<int> offDays;
}

/// An employee who gets a daily list, for the «نقل المهام» pickers.
@immutable
class FollowupWorker {
  const FollowupWorker({
    required this.id,
    required this.name,
    required this.openFollowups,
    this.lateFollowups = 0,
    this.doneToday = 0,
    this.employeeCode,
  });

  factory FollowupWorker.fromJson(Map<String, dynamic> json) => FollowupWorker(
    id: json['id'] as int,
    name: json['name'] as String,
    openFollowups: json['open_followups'] as int? ?? 0,
    lateFollowups: json['late_followups'] as int? ?? 0,
    doneToday: json['done_today'] as int? ?? 0,
    employeeCode: json['employee_code'] as String?,
  );

  final int id;
  final String name;

  /// Open tasks due today or earlier.
  final int openFollowups;

  /// Of those, due before today.
  final int lateFollowups;

  /// Tasks this employee closed with an outcome today.
  final int doneToday;
  final String? employeeCode;
}
