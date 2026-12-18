import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/orders/models/order_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The colour an order wears on the new-order screen once it holds several: the primary for
/// ours, the tertiary for a vendor's, the outline for an empty one. The tab, the badge and the
/// heading of the open order share it, so the clerk can tell at a glance which order is open.
Color benchColor(ColorScheme scheme, Bench? bench) => switch (bench) {
  Bench.ours => scheme.primary,
  Bench.outside => scheme.tertiary,
  null => scheme.outline,
};

Color _onBenchColor(ColorScheme scheme, Bench? bench) => switch (bench) {
  Bench.ours => scheme.onPrimary,
  Bench.outside => scheme.onTertiary,
  null => scheme.surface,
};

String benchLabel(Bench? bench) => switch (bench) {
  Bench.ours => 'إنتاج لدينا',
  Bench.outside => 'مورد خارجي',
  null => 'فارغة',
};

/// What one tab says about its order.
class OrderTabData {
  const OrderTabData({
    required this.bench,
    required this.linesCount,
    required this.missing,
    this.hasErrors = false,
  });

  final Bench? bench;
  final int linesCount;

  /// See `OrderCardDraft.missing`.
  final List<String> missing;

  /// Whether the last save was refused for anything on this order.
  final bool hasErrors;
}

/// One tab per order, and a «+» for another — drawn only once the screen holds two orders, so a
/// plain order looks exactly as it always has.
///
/// Only the open order's fields are on screen under it. The tabs say what the others still
/// lack, so nothing is hidden by being on a tab that is not open.
class OrderTabs extends StatelessWidget {
  const OrderTabs({
    required this.tabs,
    required this.active,
    required this.onSelect,
    required this.onAdd,
    super.key,
  });

  final List<OrderTabData> tabs;
  final int active;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    final add = Tooltip(
      message: 'إضافة طلبية',
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(color: scheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onAdd,
          child: SizedBox(
            width: 48.w,
            child: Icon(AppIcons.add, size: 22.sp, color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );

    Widget tab(int index) => _OrderTab(
      number: index + 1,
      data: tabs[index],
      isActive: index == active,
      onTap: () => onSelect(index),
    );

    // Two share the width; past that the strip scrolls rather than squeezing each tab below
    // what its words need on a phone.
    if (tabs.length <= 2) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final index in tabs.indexed.map((entry) => entry.$1)) ...[
              Expanded(child: tab(index)),
              SizedBox(width: 8.w),
            ],
            add,
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final index in tabs.indexed.map((entry) => entry.$1)) ...[
              SizedBox(width: 132.w, child: tab(index)),
              SizedBox(width: 8.w),
            ],
            add,
          ],
        ),
      ),
    );
  }
}

class _OrderTab extends StatelessWidget {
  const _OrderTab({
    required this.number,
    required this.data,
    required this.isActive,
    required this.onTap,
  });

  final int number;
  final OrderTabData data;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final color = benchColor(scheme, data.bench);
    final text = context.textTheme;

    final (String status, Color statusColor) = switch (data) {
      OrderTabData(hasErrors: true) => ('فيها خطأ', scheme.error),
      OrderTabData(linesCount: 0) => ('أضف منتجاً', scheme.onSurfaceVariant),
      OrderTabData(:final missing) when missing.isNotEmpty => (
        'ينقصها: ${missing.join('، ')}',
        scheme.error,
      ),
      _ => ('مكتملة', scheme.paid),
    };

    final lines = arabicCount(
      data.linesCount,
      one: 'بند واحد',
      two: 'بندان',
      few: 'بنود',
      many: 'بنداً',
    );

    return Semantics(
      selected: isActive,
      button: true,
      child: Material(
        color: isActive ? color.withValues(alpha: 0.08) : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(
            color: data.hasErrors ? scheme.error : (isActive ? color : scheme.outlineVariant),
            width: isActive || data.hasErrors ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _NumberBadge(number: number, bench: data.bench),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        'الطلبية $number',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  data.linesCount == 0
                      ? benchLabel(data.bench)
                      : '${benchLabel(data.bench)} · $lines',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                Text(
                  status,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(color: statusColor, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number, required this.bench});

  final int number;
  final Bench? bench;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      width: 22.r,
      height: 22.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: benchColor(scheme, bench), shape: BoxShape.circle),
      child: Text(
        '$number',
        style: context.textTheme.labelMedium?.copyWith(
          color: _onBenchColor(scheme, bench),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Why the screen holds more than one order, said once above the tabs.
class OrderSplitNotice extends StatelessWidget {
  const OrderSplitNotice({required this.count, required this.hasVendorOrder, super.key});

  /// The orders that will be sent — an empty one is not counted.
  final int count;

  /// Whether one of them is a vendor's, which is the usual reason for the split.
  final bool hasVendorOrder;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final text = context.textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: scheme.warnContainer,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.bundle, size: 20.sp, color: scheme.onWarnContainer),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ستُحفظ ${ordersCount(count)} في مجموعة واحدة',
                  style: text.titleSmall?.copyWith(
                    color: scheme.onWarnContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (hasVendorOrder)
                  Text(
                    'منتجات المورد الخارجي تُطلب في طلبية مستقلة.',
                    style: text.bodySmall?.copyWith(color: scheme.onWarnContainer),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The heading of the open order, above its fields: its number and bench in the order's colour,
/// so the clerk always knows which order they are filling.
///
/// **A heading, not a frame.** The order's fields sit under it straight in the screen's list,
/// as a plain order's do: a frame around them would put the line boxes inside a box of its own.
class OpenOrderHeading extends StatelessWidget {
  const OpenOrderHeading({
    required this.number,
    required this.bench,
    this.hasErrors = false,
    this.onRemove,
    super.key,
  });

  final int number;
  final Bench? bench;

  /// Whether the last save was refused for anything on this order. The heading turns red.
  final bool hasErrors;

  /// Offered on an empty order only: one with lines empties itself by moving them.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final background = hasErrors ? scheme.error : benchColor(scheme, bench);
    final foreground = hasErrors ? scheme.onError : _onBenchColor(scheme, bench);

    return Container(
      constraints: BoxConstraints(minHeight: 44.h),
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 6.h, 4.w, 6.h),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12.r)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'الطلبية $number · ${benchLabel(bench)}',
              style: context.textTheme.titleSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (onRemove case final remove?)
            IconButton(
              onPressed: remove,
              icon: Icon(AppIcons.close, size: 20.sp),
              color: foreground,
              tooltip: 'إزالة الطلبية',
            ),
        ],
      ),
    );
  }
}
