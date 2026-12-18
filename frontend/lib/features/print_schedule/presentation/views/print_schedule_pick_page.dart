import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/pick_bar.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Select mode: tick orders from the candidates list, then create, extend or roll over.
///
/// A page of its own rather than a mode of the shared filtered list, and the candidates
/// endpoint already leaves out scheduled orders, so every card here can be ticked.
class PrintSchedulePickPage extends StatelessWidget {
  const PrintSchedulePickPage({required this.source, super.key});

  final PickSource source;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PrintSchedulePickCubit>(
      create: (_) => sl<PrintSchedulePickCubit>(param1: source)..start(),
      child: _PickView(source: source),
    );
  }
}

class _PickView extends StatelessWidget {
  const _PickView({required this.source});

  final PickSource source;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrintSchedulePickCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(source == PickSource.schedule ? 'إضافة طلبات' : 'تحديد الطلبيات')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: SearchField(
              hint: 'رقم الطلبية · كود العميل · رقم الهاتف',
              onChanged: cubit.search,
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<PickSelection>(
              valueListenable: cubit.selection,
              builder: (context, selection, _) =>
                  BlocBuilder<PrintSchedulePickCubit, PagedState<Order>>(
                    builder: (context, state) => PagedListView<Order>(
                      state: state,
                      emptyMessage: 'لا توجد طلبيات متاحة للجدول',
                      onLoadMore: cubit.loadMore,
                      onRefresh: cubit.reload,
                      skeletonHeight: 380.h,
                      itemBuilder: (context, order, index) => _PickableCard(
                        key: ValueKey(order.id),
                        order: order,
                        selected: selection.selected.contains(order.id),
                        onTap: () => cubit.toggle(order),
                      ),
                    ),
                  ),
            ),
          ),
          ValueListenableBuilder<PickSelection>(
            valueListenable: cubit.selection,
            builder: (context, selection, _) => PickBar(
              source: source,
              selection: selection,
              onAction: (action) => _submit(context, cubit, action),
              onRetry: cubit.loadActive,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    PrintSchedulePickCubit cubit,
    PickAction action,
  ) async {
    if (action == PickAction.rollOver) {
      final selection = cubit.selection.value;
      final confirmed = await confirmRollOver(
        context,
        carried: selection.carriedCount,
        leftBehind: selection.leftBehindCount,
      );
      if (!confirmed || !context.mounted) return;
    }

    final result = await cubit.submit(action);
    if (!context.mounted) return;

    result.fold(context.showFailure, (_) {
      context.showSuccess(switch (action) {
        PickAction.create => 'تم إنشاء جدول الطباعة',
        PickAction.add => 'تمت إضافة الطلبيات إلى الجدول',
        PickAction.rollOver => 'تم إنشاء جدول جديد وترحيل المتبقي',
      });
      // Opened from the schedule screen, which is awaiting this page and refreshes itself, so go
      // back to it: replacing the route would leave a second, stale schedule page beneath. Only
      // the orders list has no schedule screen to return to.
      if (source == PickSource.schedule) {
        context.pop();
      } else {
        context.pushReplacement(Routes.printSchedule);
      }
    });
  }
}

/// A card with a tick on it. Tapping always toggles: the schedule chip is off, because a chip
/// that navigates would fight the tap.
class _PickableCard extends StatelessWidget {
  const _PickableCard({
    required this.order,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Order order;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Stack(
      children: [
        OrderCard(order: order, onTap: onTap, showScheduleTag: false),
        if (selected)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: scheme.primary, width: 2.5),
                  color: scheme.primary.withValues(alpha: 0.06),
                ),
              ),
            ),
          ),
        PositionedDirectional(
          top: 10.h,
          start: 10.w,
          child: IgnorePointer(
            child: Icon(
              selected ? AppIcons.picked : AppIcons.unpicked,
              color: selected ? scheme.primary : scheme.outline,
            ),
          ),
        ),
      ],
    );
  }
}
