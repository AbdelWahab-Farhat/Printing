import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_board_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «لوحة المتابعة» — what was done and what came of it, by period and employee (R7).
///
/// Read in the order a manager asks: what did follow-up earn (the confirmed orders, **direct** —
/// named by «تم إنشاء طلب» — apart from **after contact** — placed within the window after a
/// real contact — each order counted once), then the six figures behind it, then every answer as
/// a bar, then each employee, then the orders themselves.
///
/// «منجزة», «محاولات», «تواصل فعلي» and each answer open the attempts behind them, for the
/// whole team or for one employee. An employee's name opens her list, where a manager may move a
/// task.
class FollowupBoardPage extends StatelessWidget {
  const FollowupBoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupBoardCubit>()..load(),
      child: const _BoardView(),
    );
  }
}

/// Opens the attempts behind one number; [outcome] is set for an answer's row.
typedef _OpenAttempts =
    void Function(String title, FollowupAttemptScope scope, {String? outcome});

class _BoardView extends StatelessWidget {
  const _BoardView();

  /// Opens the attempts behind a number, for the period on screen and [figures]' employee.
  void _openAttempts(
    BuildContext context,
    FollowupBoardState state,
    FollowupBoardFigures figures, {
    required String title,
    required FollowupAttemptScope scope,
    String? outcome,
  }) {
    unawaited(
      context.push<void>(
        Routes.followupBoardAttempts,
        extra: FollowupAttemptsFilter(
          from: state.from,
          to: state.to,
          title: title,
          scope: scope,
          userId: figures.userId,
          userName: figures.userName,
          outcome: outcome,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AppFrame.menuButtonFor(context),
        title: const Text('لوحة المتابعة'),
      ),
      // A refresh that fails keeps the figures it had (they are still this period's), so say so
      // rather than let them pass for fresh ones.
      body: BlocConsumer<FollowupBoardCubit, FollowupBoardState>(
        listenWhen: (previous, current) =>
            current.failure != null &&
            previous.failure == null &&
            current.board != null,
        listener: (context, state) => context.showError(state.failure!.message),
        builder: (context, state) {
          final board = state.board;
          final cubit = context.read<FollowupBoardCubit>();

          _OpenAttempts openFor(FollowupBoardFigures figures) =>
              (title, scope, {outcome}) => _openAttempts(
                context,
                state,
                figures,
                title: title,
                scope: scope,
                outcome: outcome,
              );

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
              children: [
                _PeriodBar(state: state),
                SizedBox(height: 12.h),
                if (state.isLoading && board == null)
                  Padding(
                    padding: EdgeInsets.only(top: 48.h),
                    child: const Center(child: CircularProgressIndicator()),
                  )
                else if (state.failure != null && board == null)
                  FollowupRetry(
                    message: state.failure!.message,
                    onRetry: () => unawaited(cubit.load()),
                  )
                else if (board != null) ...[
                  if (state.isLoading)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: const LinearProgressIndicator(),
                    ),
                  _EarnedCard(figures: board.totals),
                  SizedBox(height: 12.h),
                  _FiguresGrid(
                    figures: board.totals,
                    onOpen: openFor(board.totals),
                  ),
                  SizedBox(height: 12.h),
                  _OutcomesCard(
                    figures: board.totals,
                    onOpen: openFor(board.totals),
                  ),
                  SizedBox(height: 20.h),
                  FollowupSectionHeader(
                    title: 'الموظفون',
                    count: board.employees.length,
                  ),
                  SizedBox(height: 8.h),
                  if (board.employees.isEmpty)
                    const FollowupEmpty(
                      title: 'لا أحد تابع في هذه الفترة',
                      icon: Icons.groups_outlined,
                    )
                  else
                    FollowupPanel(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final (index, row)
                              in board.employees.indexed) ...[
                            if (index > 0)
                              Divider(
                                height: 1,
                                color: context.colorScheme.followupEdge,
                              ),
                            _EmployeeRow(
                              figures: row,
                              onOpen: openFor(row),
                              onOpenList: row.userId == null
                                  ? null
                                  : () => context.push(
                                      Routes.followupsOf(row.userId!),
                                      extra: row.userName,
                                    ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  SizedBox(height: 20.h),
                  _OrdersSection(
                    orders: board.orders,
                    windowDays: board.windowDays,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The three usual periods and «فترة أخرى», with the period on screen spelled out under them.
class _PeriodBar extends StatelessWidget {
  const _PeriodBar({required this.state});

  /// The longest period the board answers for (`FollowupController::boardPeriod`).
  static const int _maxPeriodDays = 366;

  final FollowupBoardState state;

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: DateTimeRange(start: state.from, end: state.to),
      helpText: 'الفترة',
    );

    if (picked == null || !context.mounted) return;

    // The server reads a year at most; refuse a longer one here, before it costs a request.
    if (picked.end.difference(picked.start).inDays > _maxPeriodDays) {
      context.showError('الفترة لا تتجاوز سنة');

      return;
    }

    await context.read<FollowupBoardCubit>().setPeriod(
      picked.start,
      picked.end,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FollowupBoardCubit>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final presets = [
      ('هذا الشهر', DateTime(now.year, now.month), today),
      (
        'الشهر الماضي',
        DateTime(now.year, now.month - 1),
        DateTime(now.year, now.month, 0),
      ),
      ('آخر 7 أيام', today.subtract(const Duration(days: 6)), today),
    ];
    final isPreset = presets.any(
      (preset) => preset.$2 == state.from && preset.$3 == state.to,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final (label, from, to) in presets)
              FilterOptionChip(
                label: label,
                isSelected: state.from == from && state.to == to,
                onTap: () => unawaited(cubit.setPeriod(from, to)),
              ),
            FilterOptionChip(
              label: 'فترة أخرى',
              isSelected: !isPreset,
              onTap: () => unawaited(_pickRange(context)),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsetsDirectional.only(start: 4.w),
          child: Text(
            '${AppDates.span(state.from, state.to)} · كل الموظفين',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// What follow-up earned: the confirmed orders' total, split direct and after contact.
class _EarnedCard extends StatelessWidget {
  const _EarnedCard({required this.figures});

  final FollowupBoardFigures figures;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final count = figures.directCount + figures.afterContactCount;
    final total = addDecimals(figures.directValue, figures.afterContactValue);
    final direct = thousandths(figures.directValue).toDouble();
    final all = thousandths(total).toDouble();
    // By value when there is one; by count when every order was free; empty when neither.
    final directShare = all > 0
        ? direct / all
        : (count > 0 ? figures.directCount / count : 0.0);
    final afterColor = scheme.tertiary;

    return FollowupPanel(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'طلبيات مؤكدة جاءت من المتابعة',
            style: muted?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4.h),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10.w,
            children: [
              Text(
                '${groupedDecimal(total)} د.ل',
                style: context.textTheme.headlineMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  ordersCount(count),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10.h,
              width: double.infinity,
              child: count == 0
                  ? ColoredBox(color: scheme.surfaceContainerHigh)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: (directShare * 1000).round(),
                          child: ColoredBox(color: scheme.primary),
                        ),
                        if (directShare > 0 && directShare < 1)
                          const SizedBox(width: 2),
                        Expanded(
                          flex: ((1 - directShare) * 1000).round(),
                          child: ColoredBox(color: afterColor),
                        ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Legend(
                  color: scheme.primary,
                  title: 'مباشرة · ${figures.directCount}',
                  value: '${groupedDecimal(figures.directValue)} د.ل',
                ),
              ),
              Expanded(
                child: _Legend(
                  color: afterColor,
                  title: 'بعد التواصل · ${figures.afterContactCount}',
                  value: '${groupedDecimal(figures.afterContactValue)} د.ل',
                ),
              ),
            ],
          ),
          if (figures.contacts > 0) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(height: 1, color: scheme.followupEdge),
            ),
            Text(
              'نسبة الطلبيات إلى التواصل الفعلي: '
              '${(count / figures.contacts * 100).round()}%',
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.title,
    required this.value,
  });

  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10.r,
          height: 10.r,
          margin: EdgeInsets.only(top: 6.h),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                value,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The six figures, three to a row. The ones with attempts behind them open them.
class _FiguresGrid extends StatelessWidget {
  const _FiguresGrid({required this.figures, required this.onOpen});

  final FollowupBoardFigures figures;
  final _OpenAttempts onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tiles = [
      _FigureTile(label: 'مستحقة', value: figures.due),
      _FigureTile(
        label: 'منجزة',
        value: figures.done,
        onTap: () => onOpen('المنجزة', FollowupAttemptScope.done),
      ),
      _FigureTile(
        label: 'متأخرة',
        value: figures.late,
        alert: figures.late > 0 ? scheme.lateTone : null,
      ),
      _FigureTile(
        label: 'محاولات',
        value: figures.attempts,
        onTap: () => onOpen('المحاولات', FollowupAttemptScope.attempts),
      ),
      _FigureTile(
        label: 'تواصل فعلي',
        value: figures.contacts,
        onTap: () => onOpen('التواصل الفعلي', FollowupAttemptScope.contacts),
      ),
      _FigureTile(
        label: 'عملاء تواصلنا معهم',
        value: figures.customersContacted,
      ),
    ];

    return Column(
      children: [
        for (var row = 0; row < tiles.length; row += 3) ...[
          if (row > 0) SizedBox(height: 8.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, tile)
                    in tiles.skip(row).take(3).indexed) ...[
                  if (index > 0) SizedBox(width: 8.w),
                  Expanded(child: tile),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FigureTile extends StatelessWidget {
  const _FigureTile({
    required this.label,
    required this.value,
    this.onTap,
    this.alert,
  });

  final String label;
  final int value;

  /// Set on a figure that opens its attempts; it is drawn in the primary colour with a chevron.
  final VoidCallback? onTap;

  /// Set on a figure that is bad news; it takes the tone's fill.
  final FollowupTone? alert;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final alert = this.alert;

    return FollowupPanel(
      onTap: onTap,
      fill: alert?.fill.withValues(alpha: 0.45),
      edge: alert?.fill,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  value.grouped,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color:
                        alert?.solid ?? (onTap != null ? scheme.primary : null),
                  ),
                ),
              ),
              if (onTap != null)
                Icon(AppIcons.forward, size: 16.sp, color: scheme.primary),
            ],
          ),
          Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Every answer as a bar in its colour, scaled to the most common one. A row with attempts
/// behind it opens them.
class _OutcomesCard extends StatelessWidget {
  const _OutcomesCard({required this.figures, required this.onOpen});

  final FollowupBoardFigures figures;
  final _OpenAttempts onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final most = figures.outcomes.fold<int>(
      0,
      (most, outcome) => outcome.count > most ? outcome.count : most,
    );

    return FollowupPanel(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'النتائج',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'من ${followupAttemptsCount(figures.attempts)}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          for (final outcome in figures.outcomes)
            InkWell(
              onTap: outcome.count == 0 || outcome.key.isEmpty
                  ? null
                  : () => onOpen(
                      outcome.label,
                      FollowupAttemptScope.attempts,
                      outcome: outcome.key,
                    ),
              borderRadius: BorderRadius.circular(8.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Row(
                  children: [
                    SizedBox(
                      width: 104.w,
                      child: Text(
                        outcome.label,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: outcome.count == 0
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: most == 0 ? 0 : outcome.count / most,
                          minHeight: 8.h,
                          backgroundColor: scheme.surfaceContainerHigh,
                          color: scheme.outcomeTone(outcome.key).solid,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 40.w,
                      child: Text(
                        outcome.count.grouped,
                        textAlign: TextAlign.end,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: outcome.count == 0
                              ? scheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One employee: her name opens her list; her done share as a bar; and «منجزة», «محاولات» and
/// «تواصل فعلي» each open their attempts.
class _EmployeeRow extends StatelessWidget {
  const _EmployeeRow({
    required this.figures,
    required this.onOpen,
    this.onOpenList,
  });

  final FollowupBoardFigures figures;
  final _OpenAttempts onOpen;
  final VoidCallback? onOpenList;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final name = figures.userName ?? '—';
    final orders = figures.directCount + figures.afterContactCount;
    final value = addDecimals(figures.directValue, figures.afterContactValue);
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onOpenList,
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  FollowupAvatar(
                    name: name,
                    size: 36,
                    tone: (
                      fill: scheme.secondaryContainer,
                      ink: scheme.onSecondaryContainer,
                      solid: scheme.secondary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      name,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (figures.late > 0) ...[
                    FollowupChip(
                      label: '${figures.late} متأخرة',
                      tone: scheme.lateTone,
                      dense: true,
                    ),
                    SizedBox(width: 4.w),
                  ],
                  if (onOpenList != null)
                    Icon(
                      AppIcons.forward,
                      size: 18.sp,
                      color: scheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: figures.due == 0
                        ? 0
                        : (figures.done / figures.due).clamp(0.0, 1.0),
                    minHeight: 8.h,
                    backgroundColor: scheme.secondaryContainer,
                    color: scheme.primary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '${figures.done} من ${figures.due}',
                style: muted?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              _StatLink(
                label: 'منجزة',
                value: figures.done,
                onTap: () => onOpen('المنجزة', FollowupAttemptScope.done),
              ),
              _StatLink(
                label: 'محاولات',
                value: figures.attempts,
                onTap: () => onOpen('المحاولات', FollowupAttemptScope.attempts),
              ),
              _StatLink(
                label: 'تواصل فعلي',
                value: figures.contacts,
                onTap: () =>
                    onOpen('التواصل الفعلي', FollowupAttemptScope.contacts),
              ),
            ],
          ),
          if (orders > 0) ...[
            SizedBox(height: 8.h),
            Text(
              '${ordersCount(orders)} · ${groupedDecimal(value)} د.ل',
              style: muted?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small outlined pill: a number and what it counts, opening the attempts behind it.
class _StatLink extends StatelessWidget {
  const _StatLink({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(999);

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value.grouped,
                style: context.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                label,
                style: context.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The orders the board credits, five at first and the rest on request.
class _OrdersSection extends StatefulWidget {
  const _OrdersSection({required this.orders, required this.windowDays});

  final List<FollowupCreditedOrder> orders;
  final int windowDays;

  @override
  State<_OrdersSection> createState() => _OrdersSectionState();
}

class _OrdersSectionState extends State<_OrdersSection> {
  static const int _preview = 5;

  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final orders = widget.orders;
    final shown = _all ? orders : orders.take(_preview).toList();
    final canOpenOrders = sl<Session>().can(AppPermission.viewOrders);
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FollowupSectionHeader(
          title: 'الطلبيات المؤكدة بعد المتابعة',
          count: orders.length,
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            '«مباشرة»: ربطها الموظف بنتيجة «تم إنشاء طلب». «بعد التواصل»: أول طلبية خلال '
            '${widget.windowDays} يوماً من تواصل فعلي. كل طلبية تُحسب مرة واحدة.',
            style: muted,
          ),
        ),
        SizedBox(height: 8.h),
        if (orders.isEmpty)
          const FollowupEmpty(
            title: 'لا طلبيات مؤكدة في هذه الفترة',
            icon: Icons.receipt_long_outlined,
          )
        else
          FollowupPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (index, order) in shown.indexed) ...[
                  if (index > 0) Divider(height: 1, color: scheme.followupEdge),
                  InkWell(
                    // The order opens only for those who may read orders, as everywhere else
                    // a follow-up screen names one (FollowupOrderLink).
                    onTap: canOpenOrders
                        ? () => context.push(Routes.order(order.id))
                        : null,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  [
                                    order.code,
                                    if (order.customerName != null)
                                      order.customerName!,
                                  ].metaLine,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: order.isDirect
                                            ? 'مباشرة'
                                            : 'بعد التواصل',
                                        style: TextStyle(
                                          color: order.isDirect
                                              ? scheme.primary
                                              : scheme.tertiary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: [
                                          '',
                                          if (order.userName != null)
                                            order.userName!,
                                          if (order.placedAt != null)
                                            AppDates.shortDay(order.placedAt!),
                                        ].metaLine,
                                      ),
                                    ],
                                  ),
                                  style: muted,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '${groupedDecimal(order.grandTotal)} د.ل',
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (orders.length > _preview) ...[
                  Divider(height: 1, color: scheme.followupEdge),
                  TextButton(
                    onPressed: () => setState(() => _all = !_all),
                    child: Text(
                      _all ? 'عرض أقل' : 'عرض الكل (${orders.length})',
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
