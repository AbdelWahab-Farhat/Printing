import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart'
    show PickSource;
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_dialogs.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_entry_tile.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_summary_card.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The print schedule ("Print schedule"): the active one when [scheduleId] is null, else a past
/// one by id. Staff who may manage the schedule also get the admin bar, manage mode and the ⋮
/// menu, on the active one only: a closed schedule is a record.
class PrintSchedulePage extends StatelessWidget {
  const PrintSchedulePage({this.scheduleId, super.key});

  final int? scheduleId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PrintScheduleCubit>(
      create: (_) => sl<PrintScheduleCubit>(param1: scheduleId)..load(),
      child: const _PrintScheduleView(),
    );
  }
}

class _PrintScheduleView extends StatelessWidget {
  const _PrintScheduleView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrintScheduleCubit>();

    // The page's own context. A write can unmount the widget that started it (the menu goes
    // when the schedule closes), so dialogs and toasts are anchored here, which outlives them.
    final host = context;

    return BlocBuilder<PrintScheduleCubit, PrintScheduleState>(
      builder: (context, state) => Scaffold(
        appBar: _appBar(context, state, host),
        body: switch (state) {
          PrintScheduleLoaded() => RefreshIndicator(
            onRefresh: cubit.refresh,
            child: _Body(state: state, host: host),
          ),
          PrintScheduleEmpty() => RefreshIndicator(
            onRefresh: cubit.refresh,
            child: const _EmptyBody(),
          ),
          PrintScheduleFailure(:final failure) => Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(failure.message, textAlign: TextAlign.center),
                  SizedBox(height: 16.h),
                  AppButton.outlined(
                    label: 'إعادة المحاولة',
                    expands: false,
                    onPressed: cubit.load,
                  ),
                ],
              ),
            ),
          ),
          PrintScheduleLoading() => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  PreferredSizeWidget _appBar(BuildContext context, PrintScheduleState state, BuildContext host) {
    if (state is! PrintScheduleLoaded) return AppBar(title: const Text('جدول الطباعة'));

    final manageable = _canManage && state.schedule.isActive;

    final schedule = state.schedule;
    final openedAt = schedule.openedAt;

    return AppBar(
      actions: [if (manageable) _Menu(schedule: state.schedule, host: host)],
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('جدول الطباعة #${schedule.displayNumber}'),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (openedAt != null)
                Flexible(
                  child: Text(
                    'بدأ ${openedAt.toLocal().stampLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              SizedBox(width: 8.w),
              _StatusChip(active: schedule.isActive),
            ],
          ),
        ],
      ),
    );
  }
}

bool get _canManage => sl<Session>().can(AppPermission.managePrintSchedule);

/// Runs a write and reports it: the server's refusal as a toast, success as [success] when
/// given. A write that was not attempted (null) says nothing.
Future<void> _report(
  BuildContext context,
  Future<Either<Failure, PrintSchedule>?> write, {
  String? success,
}) async {
  final result = await write;
  if (!context.mounted || result == null) return;

  result.fold(context.showFailure, (_) {
    if (success != null) context.showSuccess(success);
  });
}

enum _MenuAction { rollOver, close, history }

class _Menu extends StatelessWidget {
  const _Menu({required this.schedule, required this.host});

  final PrintSchedule schedule;

  /// The page's context, which survives this menu being removed by the write it started.
  final BuildContext host;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_MenuAction>(
      key: const ValueKey('schedule-menu'),
      icon: Icon(AppIcons.more),
      onSelected: (action) => _select(context, action),
      itemBuilder: (_) => const [
        PopupMenuItem(value: _MenuAction.rollOver, child: Text('جدول جديد وترحيل المتبقي')),
        PopupMenuItem(value: _MenuAction.close, child: Text('إغلاق الجدول')),
        PopupMenuItem(value: _MenuAction.history, child: Text('الجداول السابقة')),
      ],
    );
  }

  Future<void> _select(BuildContext context, _MenuAction action) async {
    final cubit = context.read<PrintScheduleCubit>();
    final host = this.host;

    switch (action) {
      case _MenuAction.history:
        await context.push(Routes.printScheduleHistory);
      case _MenuAction.rollOver:
        final confirmed = await confirmRollOver(
          host,
          carried: schedule.carriedCount,
          leftBehind: schedule.leftBehindEntries,
        );
        if (!confirmed || !host.mounted) return;
        await _report(host, cubit.rollOver(), success: 'تم إنشاء جدول جديد وترحيل المتبقي');
      case _MenuAction.close:
        final confirmed = await confirmClose(
          host,
          displayNumber: schedule.displayNumber,
          incomplete: schedule.incompleteEntries.length,
        );
        if (!confirmed || !host.mounted) return;
        await _report(host, cubit.closeSchedule(), success: 'تم إغلاق الجدول');
    }
  }
}

/// "Add orders" and the manage-mode switch, under the summary card.
class _AdminBar extends StatelessWidget {
  const _AdminBar({required this.managing});

  final bool managing;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrintScheduleCubit>();

    return Row(
      children: [
        Expanded(
          child: AppButton.tonal(
            label: 'إضافة طلبات',
            onPressed: () async {
              await context.push(Routes.printSchedulePick, extra: PickSource.schedule);
              await cubit.refresh();
            },
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: AppButton.outlined(
            label: managing ? 'تم' : 'إدارة الجدول',
            onPressed: cubit.toggleManaging,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: active ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        active ? 'نشط' : 'مغلق',
        style: context.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: active ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.host});

  final PrintScheduleLoaded state;

  /// The page's context: the body itself is replaced when a close empties the screen.
  final BuildContext host;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrintScheduleCubit>();
    final schedule = state.schedule;
    final manageable = _canManage && schedule.isActive;
    final padding = EdgeInsets.all(16.w);
    final entries = schedule.entriesOf(state.tab);

    final header = Column(
      children: [
        PrintScheduleSummaryCard(figures: schedule.figures),
        if (manageable) ...[SizedBox(height: 12.h), _AdminBar(managing: state.managing)],
        SizedBox(height: 12.h),
        PrintScheduleTabs(schedule: schedule, selected: state.tab, onSelected: cubit.selectTab),
        SizedBox(height: 12.h),
      ],
    );

    PrintScheduleEntryTile tile(PrintScheduleEntry entry, {int? index}) {
      final editable = index != null && !entry.completed;

      return PrintScheduleEntryTile(
        entry: entry,
        unfolded: state.unfolded.contains(entry.id),
        onToggle: () => cubit.toggle(entry.id),
        onOpenOrder: () => _openOrder(context, cubit, entry),
        dragIndex: editable ? index : null,
        onRemove: editable ? () => _remove(cubit, entry) : null,
      );
    }

    // The last entry can leave while managing: the plain list then says why it is empty.
    if (manageable && state.managing && entries.isNotEmpty) {
      return ReorderableListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        header: header,
        buildDefaultDragHandles: false,
        itemCount: entries.length,
        // Drops are reported in final-index terms, which is what `move` takes.
        onReorderItem: (from, to) => _report(host, cubit.move(from, to)),
        itemBuilder: (context, index) {
          final entry = entries[index];

          return Padding(
            key: ValueKey(entry.id),
            padding: EdgeInsets.only(bottom: 8.h),
            child: tile(entry, index: index),
          );
        },
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        header,
        if (entries.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 32.h),
            child: Text(
              _emptyMessage(schedule, state.tab),
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final entry in entries) ...[tile(entry), SizedBox(height: 8.h)],
      ],
    );
  }

  static String _emptyMessage(PrintSchedule schedule, PrintScheduleTab tab) => switch (tab) {
    PrintScheduleTab.done => 'لا توجد طلبات منفذة حتى الآن.',
    PrintScheduleTab.inProgress when schedule.entries.isEmpty => 'لا توجد طلبات في الجدول.',
    PrintScheduleTab.inProgress => 'تم تنفيذ جميع طلبات الجدول.',
  };

  Future<void> _remove(PrintScheduleCubit cubit, PrintScheduleEntry entry) async {
    final confirmed = await confirmRemove(host, orderCode: entry.orderCode ?? '#${entry.orderId}');
    if (!confirmed || !host.mounted) return;

    await _report(host, cubit.remove(entry.id), success: 'تمت إزالة الطلبية من الجدول');
  }

  /// The order screen is where its status changes, so the schedule is read again on the way
  /// back: the figures may have moved.
  Future<void> _openOrder(
    BuildContext context,
    PrintScheduleCubit cubit,
    PrintScheduleEntry entry,
  ) async {
    await context.push(Routes.order(entry.orderId));
    await cubit.refresh();
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody();

  @override
  Widget build(BuildContext context) {
    final canManage = sl<Session>().can(AppPermission.managePrintSchedule);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(24.w),
      children: [
        SizedBox(height: 80.h),
        Text('لا يوجد جدول نشط', textAlign: TextAlign.center, style: context.textTheme.titleMedium),
        if (canManage) ...[
          SizedBox(height: 20.h),
          Center(
            child: AppButton(
              label: 'إنشاء جدول الطباعة',
              expands: false,
              onPressed: () async {
                final cubit = context.read<PrintScheduleCubit>();
                await context.push(Routes.printSchedulePick, extra: PickSource.schedule);
                await cubit.refresh();
              },
            ),
          ),
          // The ⋮ menu belongs to a loaded active schedule, so with none active this is the
          // managers' only way to the closed ones.
          SizedBox(height: 12.h),
          Center(
            child: AppButton.outlined(
              label: 'الجداول السابقة',
              expands: false,
              onPressed: () => context.push(Routes.printScheduleHistory),
            ),
          ),
        ],
      ],
    );
  }
}
