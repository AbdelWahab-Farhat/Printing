import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_board_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «لوحة المتابعة» — what was done and what came of it, by period and employee (R7).
///
/// Tasks due, done and late; attempts, real contacts and customers reached; every outcome; and
/// the confirmed orders follow-up earned — **direct** (named by «تم إنشاء طلب») apart from
/// **after contact** (placed within the window after a real contact), each order counted once.
/// Tapping an employee opens her list, where a manager may move a task.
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

class _BoardView extends StatelessWidget {
  const _BoardView();

  Future<void> _pickRange(
    BuildContext context,
    FollowupBoardState state,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: DateTimeRange(start: state.from, end: state.to),
      helpText: 'الفترة',
    );

    if (picked == null || !context.mounted) return;

    await context.read<FollowupBoardCubit>().setPeriod(
      picked.start,
      picked.end,
    );
  }

  /// Opens the attempts behind a number, for the period on screen and the card's employee.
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
      appBar: AppBar(title: const Text('لوحة المتابعة')),
      body: BlocBuilder<FollowupBoardCubit, FollowupBoardState>(
        builder: (context, state) {
          final board = state.board;
          final cubit = context.read<FollowupBoardCubit>();
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
              children: [
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    FilterOptionChip(
                      label: 'هذا الشهر',
                      isSelected:
                          state.from == DateTime(now.year, now.month) &&
                          state.to == today,
                      onTap: () => unawaited(
                        cubit.setPeriod(DateTime(now.year, now.month), today),
                      ),
                    ),
                    FilterOptionChip(
                      label: 'الشهر الماضي',
                      isSelected:
                          state.from == DateTime(now.year, now.month - 1) &&
                          state.to == DateTime(now.year, now.month, 0),
                      onTap: () => unawaited(
                        cubit.setPeriod(
                          DateTime(now.year, now.month - 1),
                          DateTime(now.year, now.month, 0),
                        ),
                      ),
                    ),
                    FilterOptionChip(
                      label: 'آخر 7 أيام',
                      isSelected:
                          state.from ==
                              today.subtract(const Duration(days: 6)) &&
                          state.to == today,
                      onTap: () => unawaited(
                        cubit.setPeriod(
                          today.subtract(const Duration(days: 6)),
                          today,
                        ),
                      ),
                    ),
                    ActionChip(
                      label: Text(AppDates.span(state.from, state.to)),
                      onPressed: () => unawaited(_pickRange(context, state)),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (state.isLoading && board == null)
                  const Center(child: CircularProgressIndicator())
                else if (state.failure != null && board == null)
                  Text(state.failure!.message, textAlign: TextAlign.center)
                else if (board != null) ...[
                  if (state.isLoading) const LinearProgressIndicator(),
                  _FiguresCard(
                    title: 'الكل',
                    figures: board.totals,
                    showOutcomes: true,
                    onOpen: (title, scope, {outcome}) => _openAttempts(
                      context,
                      state,
                      board.totals,
                      title: title,
                      scope: scope,
                      outcome: outcome,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text('الموظفون', style: context.textTheme.titleMedium),
                  SizedBox(height: 8.h),
                  for (final row in board.employees) ...[
                    _FiguresCard(
                      title: row.userName ?? '—',
                      figures: row,
                      onOpen: (title, scope, {outcome}) => _openAttempts(
                        context,
                        state,
                        row,
                        title: title,
                        scope: scope,
                        outcome: outcome,
                      ),
                      onTap: row.userId == null
                          ? null
                          : () => context.push(
                              Routes.followupsOf(row.userId!),
                              extra: row.userName,
                            ),
                    ),
                    SizedBox(height: 8.h),
                  ],
                  SizedBox(height: 8.h),
                  Text(
                    'الطلبيات المؤكدة بعد المتابعة (${board.orders.length})',
                    style: context.textTheme.titleMedium,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '«مباشرة»: ربطها الموظف بنتيجة «تم إنشاء طلب». «بعد التواصل»: أول طلبية خلال '
                    '${board.windowDays} يوماً من تواصل فعلي. كل طلبية تُحسب مرة واحدة.',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final order in board.orders)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${order.code} — ${order.customerName ?? ''}',
                      ),
                      subtitle: Text(
                        [
                          if (order.isDirect) 'مباشرة' else 'بعد التواصل',
                          if (order.userName != null) order.userName!,
                          if (order.placedAt != null)
                            AppDates.day(order.placedAt!),
                        ].join(' · '),
                      ),
                      trailing: Text('${groupedDecimal(order.grandTotal)} د.ل'),
                      onTap: () => context.push(Routes.order(order.id)),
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

/// Opens the attempts behind one number; [outcome] is set for an outcome row.
typedef _OpenAttempts =
    void Function(
      String title,
      FollowupAttemptScope scope, {
      String? outcome,
    });

class _FiguresCard extends StatelessWidget {
  const _FiguresCard({
    required this.title,
    required this.figures,
    required this.onOpen,
    this.showOutcomes = false,
    this.onTap,
  });

  final String title;
  final FollowupBoardFigures figures;
  final bool showOutcomes;
  final VoidCallback? onTap;

  /// «منجزة», «محاولات», «تواصل فعلي» and each outcome row open their attempts. The other
  /// numbers are open tasks, which the employee's own list shows.
  final _OpenAttempts onOpen;

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 16.w,
                runSpacing: 6.h,
                children: [
                  _Figure(label: 'مستحقة', value: '${figures.due}'),
                  _Figure(
                    label: 'منجزة',
                    value: '${figures.done}',
                    onTap: () => onOpen('المنجزة', FollowupAttemptScope.done),
                  ),
                  _Figure(
                    label: 'متأخرة',
                    value: '${figures.late}',
                    isAlert: figures.late > 0,
                  ),
                  _Figure(
                    label: 'محاولات',
                    value: '${figures.attempts}',
                    onTap: () =>
                        onOpen('المحاولات', FollowupAttemptScope.attempts),
                  ),
                  _Figure(
                    label: 'تواصل فعلي',
                    value: '${figures.contacts}',
                    onTap: () =>
                        onOpen('التواصل الفعلي', FollowupAttemptScope.contacts),
                  ),
                  _Figure(
                    label: 'عملاء تم التواصل معهم',
                    value: '${figures.customersContacted}',
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                'طلبيات مباشرة: ${figures.directCount} · ${groupedDecimal(figures.directValue)} د.ل',
                style: context.textTheme.bodyMedium,
              ),
              Text(
                'طلبيات بعد التواصل: ${figures.afterContactCount} · '
                '${groupedDecimal(figures.afterContactValue)} د.ل',
                style: context.textTheme.bodyMedium,
              ),
              if (showOutcomes) ...[
                SizedBox(height: 10.h),
                Text('النتائج', style: context.textTheme.titleSmall),
                SizedBox(height: 4.h),
                for (final outcome in figures.outcomes)
                  InkWell(
                    onTap: outcome.count == 0 || outcome.key.isEmpty
                        ? null
                        : () => onOpen(
                            outcome.label,
                            FollowupAttemptScope.attempts,
                            outcome: outcome.key,
                          ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Row(
                        children: [
                          Expanded(child: Text(outcome.label, style: muted)),
                          Text(
                            '${outcome.count}',
                            style: outcome.count == 0
                                ? null
                                : TextStyle(
                                    color: context.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                          ),
                          if (outcome.count > 0)
                            Icon(
                              AppIcons.forward,
                              size: 18.sp,
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    this.isAlert = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool isAlert;

  /// Set on a number that opens its list; drawn in the primary colour so it reads as a link.
  /// Wins the tap over the card around it.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final figure = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: isAlert
                ? scheme.error
                : (onTap != null ? scheme.primary : null),
          ),
        ),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    if (onTap == null) return figure;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: figure,
      ),
    );
  }
}
