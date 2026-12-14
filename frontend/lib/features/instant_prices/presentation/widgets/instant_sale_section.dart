import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
import 'package:dayaa/features/instant_prices/presentation/widgets/instant_price_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «البيع الفوري» — the counter employee's home section (spec §3; INSTANT-PRICES-HANDOVER.md §5):
/// the prices, one «إنشاء طلب فوري» for every product, and the «جديدة» and «تم الاستلام»
/// counters under it (owner's decision 1).
///
/// Creating an order waits for prices the server confirmed: never while they are loading, out of
/// date or absent (spec §8). The rest of the home works whatever happens here.
///
/// [pricesOnly] draws the prices alone, for whoever also runs the workshop: their «طلب فوري»
/// button and instant counters stay where they were (owner's call, 2026-12-02).
///
/// [showCounters] keeps the prices and the button and leaves out the two counters, for the
/// redesigned home, where whoever runs the workshop reads them in the board's «الطلبات الفورية»
/// tab, and the button still waits for confirmed prices.
class InstantSaleSection extends StatefulWidget {
  const InstantSaleSection({
    required this.board,
    required this.onNewOrder,
    required this.onOpenStatus,
    this.pricesOnly = false,
    this.showCounters = true,
    super.key,
  });

  final bool pricesOnly;
  final bool showCounters;

  /// The counters and whether this employee has a branch to sell from.
  final InstantBoard board;
  final VoidCallback onNewOrder;
  final ValueChanged<OrderStatusCount> onOpenStatus;

  @override
  State<InstantSaleSection> createState() => _InstantSaleSectionState();
}

class _InstantSaleSectionState extends State<InstantSaleSection> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back to the front: the prices may have changed while the phone was in a pocket (spec §8).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<InstantPricesCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: BlocBuilder<InstantPricesCubit, InstantPricesState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(AppIcons.instantSale, color: scheme.primary, size: 26.sp),
                SizedBox(width: 8.w),
                // Expanded, so a large text size wraps the title instead of running past the
                // section's edge on a small phone.
                Expanded(
                  child: Text(
                    'البيع الفوري',
                    style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ..._prices(context, state),
            if (!widget.pricesOnly) ...[
              SizedBox(height: 14.h),
              ..._createButton(context, state),
              if (widget.showCounters) ...[
                SizedBox(height: 14.h),
                _Counters(board: widget.board, onOpenStatus: widget.onOpenStatus),
              ],
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _prices(BuildContext context, InstantPricesState state) {
    final cubit = context.read<InstantPricesCubit>();

    return switch (state) {
      InstantPricesLoading() => const [_PricesSkeleton()],
      InstantPricesFailure(:final failure) => [
        _Notice(
          icon: failure.isNetwork ? AppIcons.offline : AppIcons.error,
          text: failure.isNetwork ? 'تعذّر جلب الأسعار — تحقّق من الاتصال' : failure.message,
          onRetry: cubit.load,
        ),
      ],
      InstantPricesLoaded(:final board, :final isStale, :final acknowledging) => [
        if (isStale) ...[
          _Notice(icon: AppIcons.offline, text: 'الأسعار قد لا تكون محدثة', onRetry: cubit.refresh),
          SizedBox(height: 10.h),
        ],
        if (board.products.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Text(
              'لا توجد أصناف متاحة للبيع الفوري حالياً',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final (index, product) in board.products.indexed) ...[
          if (index > 0) SizedBox(height: 10.h),
          InstantPriceCard(
            key: ValueKey(product.id),
            product: product,
            collapsible: board.products.length > 1,
            // The first card is open; any other opens itself when it has something to read or
            // prices that differ by size (spec §4.2).
            initiallyOpen: index == 0 || product.opensByItself,
            isAcknowledging: acknowledging.contains(product.id),
            onAcknowledge: () => _acknowledge(context, product),
          ),
        ],
      ],
    };
  }

  Future<void> _acknowledge(BuildContext context, InstantPriceProduct product) async {
    final failure = await context.read<InstantPricesCubit>().acknowledge(product);
    if (failure != null && context.mounted) context.showFailure(failure);
  }

  List<Widget> _createButton(BuildContext context, InstantPricesState state) {
    final confirmed = state is InstantPricesLoaded && !state.isStale;
    final hasProducts = state is InstantPricesLoaded && state.board.products.isNotEmpty;
    final canPress = widget.board.canSell && confirmed && hasProducts;

    final reason = switch (state) {
      _ when !widget.board.canSell => 'لا يوجد فرع نشط مُسنَد لك — راجع الإدارة',
      InstantPricesLoaded(isStale: true) ||
      InstantPricesFailure() => 'إنشاء الطلب متوقف حتى يتم التحقق من الأسعار',
      _ => null,
    };

    return [
      AppButton(
        label: 'إنشاء طلب فوري',
        icon: AppIcons.add,
        onPressed: canPress ? widget.onNewOrder : null,
      ),
      if (reason != null)
        Padding(
          padding: EdgeInsets.only(top: 6.h),
          child: Text(
            reason,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
          ),
        ),
    ];
  }
}

/// A line that says the prices could not be confirmed, with a retry.
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, required this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 6.h, 4.w, 6.h),
      decoration: BoxDecoration(
        color: scheme.warnContainer,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.sp, color: scheme.onWarnContainer),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onWarnContainer),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ],
      ),
    );
  }
}

/// Where the cards will be — never a price that was not sent.
class _PricesSkeleton extends StatelessWidget {
  const _PricesSkeleton();

  @override
  Widget build(BuildContext context) {
    final fill = context.colorScheme.surfaceContainerHigh.withValues(alpha: 0.6);

    return Column(
      children: [
        Container(
          height: 96.h,
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(18.r)),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) SizedBox(width: 8.w),
              Expanded(
                child: Container(
                  height: 64.h,
                  decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(14.r)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// «جديدة» on the right and «تم الاستلام» on the left, the count centred under the title.
/// Each opens the orders it counts.
class _Counters extends StatelessWidget {
  const _Counters({required this.board, required this.onOpenStatus});

  final InstantBoard board;
  final ValueChanged<OrderStatusCount> onOpenStatus;

  static const _shown = {'new', 'delivered'};

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final key in _shown) ?board.statuses.where((s) => s.status == key).firstOrNull,
    ];

    return Row(
      children: [
        for (final (index, status) in cards.indexed) ...[
          if (index > 0) SizedBox(width: 12.w),
          Expanded(
            child: _CounterCard(
              status: status,
              icon: status.status == 'new' ? AppIcons.freshOrders : AppIcons.handedOver,
              onTap: () => onOpenStatus(status),
            ),
          ),
        ],
      ],
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({required this.status, required this.icon, required this.onTap});

  final OrderStatusCount status;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(18.r);

    return Material(
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20.sp, color: scheme.primary),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      status.label,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                '${status.count}',
                style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
