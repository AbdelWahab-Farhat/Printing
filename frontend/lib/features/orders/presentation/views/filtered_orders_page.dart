import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/orders_filter.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/filtered_orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/widgets/open_bundle_of.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_sort_button.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule_access.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart'
    show PickSource;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The orders behind one number.
///
/// **Opened by tapping a card on the home screen**, and it exists so that tap can be honest: the
/// card carries its own title and its own filter, and this screen shows exactly what was
/// counted. A card for a date range — «طلبات اليوم» — has no status at all to hand the orders
/// tab, so the tab could not answer it without growing a second axis nobody asked for.
///
/// No filter control on it: the question was settled by the tap. What it keeps is the search,
/// because narrowing a long answer by a customer's name is a reasonable second thought — and
/// the sort, which is not a filter: it narrows nothing, and the second thing anybody asks a
/// counted queue after «كم» is «أيّها ينتظر منذ أطول وقت؟». «جاهزة للطباعة» opens already
/// turned round, see [OrdersFilter.initialSort].
class FilteredOrdersPage extends StatelessWidget {
  const FilteredOrdersPage({required this.filter, super.key});

  final OrdersFilter filter;

  /// Only the "Ready to print" list is where the schedule is built from, so only it carries the
  /// schedule's actions. A list that also holds other statuses is not that question.
  bool get _isReadyToPrint =>
      filter.statuses.length == 1 && filter.statuses.single == 'ready_to_print';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FilteredOrdersCubit>(
      create: (_) => sl<FilteredOrdersCubit>(param1: filter)..load(),
      child: _FilteredOrdersView(title: filter.title, isReadyToPrint: _isReadyToPrint),
    );
  }
}

class _FilteredOrdersView extends StatelessWidget {
  const _FilteredOrdersView({required this.title, required this.isReadyToPrint});

  final String title;
  final bool isReadyToPrint;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FilteredOrdersCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: isReadyToPrint ? _scheduleActions(context) : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    hint: 'رقم الطلبية · كود العميل · رقم الهاتف',
                    onChanged: cubit.search,
                  ),
                ),
                SizedBox(width: 10.w),
                // Rebuilt with the list, so which way the arrow points cannot disagree with
                // what is on screen — including the first draw, where the arrow is the only
                // thing saying this queue opened at its far end.
                BlocBuilder<FilteredOrdersCubit, FilteredOrdersState>(
                  builder: (context, state) =>
                      OrderSortButton(sort: cubit.sort, onToggled: cubit.showSort),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<FilteredOrdersCubit, FilteredOrdersState>(
              builder: (context, state) => PagedListView<Order>(
                state: state,
                // Named after what was asked for: «لا توجد طلبيات» on a screen titled «نواقص»
                // leaves the reader wondering whether the filter or the shop is empty.
                emptyMessage: 'لا توجد طلبيات في «$title»',
                onLoadMore: cubit.loadMore,
                onRefresh: cubit.refresh,
                skeletonHeight: 380.h,
                itemBuilder: (context, order, index) => OrderCard(
                  key: ValueKey(order.id),
                  order: order,
                  onTap: () async {
                    // The detail screen hands back the order if it moved it, so the row updates
                    // without a round trip — and leaves this screen when the move took it out
                    // of the answer.
                    final moved = await context.pushForResult<Order>(Routes.order(order.id));
                    if (moved != null) await cubit.takeBack(moved);
                  },
                  onBundleTap: () => openBundleOf(context, order, cubit),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "Select" for whoever manages the schedule, and the shortcut to it for anyone who may read
  /// it. Asked of the session synchronously, like the routes' own guards.
  List<Widget> _scheduleActions(BuildContext context) {
    final session = sl<Session>();

    return [
      if (session.can(AppPermission.managePrintSchedule))
        TextButton(
          onPressed: () => context.push(Routes.printSchedulePick, extra: PickSource.readyToPrint),
          child: const Text('تحديد'),
        ),
      if (session.canReadPrintSchedule)
        IconButton(
          tooltip: 'جدول الطباعة',
          icon: Icon(AppIcons.print),
          onPressed: () => context.push(Routes.printSchedule),
        ),
    ];
  }
}
