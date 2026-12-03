import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/reports/models/profit_and_loss_summary.dart';
import 'package:dayaa/features/reports/presentation/viewmodel/profit_and_loss_cubit.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// الأرباح والخسائر — the shop's period read in one screen.
///
/// **The chain is read downwards and it is one chain: الإيراد ← الربح.** Everything in
/// it belongs to the same arithmetic, in the same column, so a reader can follow it without
/// being told how.
///
/// **The three totals are read first, in [_Totals], and everything under them is a breakdown.**
/// الإيراد، التكلفة، الربح in one row of tiles: the whole period in a phone-width glance, with
/// the parts of each underneath for whoever wants them. الربح is the server's own figure —
/// revenue *minus* cost, never the revenue drawn a second time — and the cost total it was
/// computed against is a cached column on the orders, while المواد, العمالة and المصاريف العامة
/// under it are summed from the order *lines*: two different tables, allowed to disagree, so
/// neither is ever derived from the other here.
///
/// **Nor is anything said above the figures.** The pickers name the period, and the rule about
/// which orders are counted was a paragraph nobody was asking for.
///
/// **[_CashCollected] is deliberately not in it** — it is separated by a divider
/// and its own words, because the money that came in over these days has nothing to do with the
/// orders above: it is every payment in the business whose day fell inside the window, whichever
/// order it was against and whatever stage that order is at. Pairing it with a cost would imply
/// a cash-basis margin this business does not compute — the materials were already paid for
/// through purchase orders — so it is never subtracted from anything and never sits in the same
/// column.
///
/// **Nothing is charted, and no figure is explained in a sentence under it.** A donut of the
/// revenue split was drawn here and taken out again: every figure on this screen is a period
/// total with no series behind it, and a picture of three amounts that are already printed is a
/// picture that only costs a screenful. The small print under the blocks went the same way — a
/// caveat nobody was reading, under numbers that had to be scrolled to.
class ProfitAndLossPage extends StatelessWidget {
  const ProfitAndLossPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfitAndLossCubit>(
      // Screen-scoped and closed with the screen; `..load()` so the first frame is already
      // asking about this month rather than waiting to be told which month.
      create: (_) => sl<ProfitAndLossCubit>()..load(),
      child: const _ProfitAndLossView(),
    );
  }
}

class _ProfitAndLossView extends StatelessWidget {
  const _ProfitAndLossView();

  /// Moves one end of the window and re-reads.
  ///
  /// The same `showDatePicker` the purchase-order form uses, and the day is formatted the same
  /// way: a plain `YYYY-MM-DD`, which is the only thing the API filters on.
  Future<void> _pick(BuildContext context, {required bool isFrom}) async {
    final cubit = context.read<ProfitAndLossCubit>();
    final initial = DateTime.tryParse(isFrom ? cubit.from : cubit.to);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      // A report is asked for within a working lifetime, not within a century.
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 1),
    );

    if (picked == null) return;

    final value =
        '${picked.year.toString().padLeft(4, '0')}-'
        '${picked.month.toString().padLeft(2, '0')}-'
        '${picked.day.toString().padLeft(2, '0')}';

    await cubit.setRange(from: isFrom ? value : null, to: isFrom ? null : value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AppFrame.menuButtonFor(context),
        title: const Text('الأرباح والخسائر'),
      ),
      body: SafeArea(
        child: BlocBuilder<ProfitAndLossCubit, ProfitAndLossState>(
          builder: (context, state) {
            final cubit = context.read<ProfitAndLossCubit>();

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PickerTile(
                          icon: AppIcons.today,
                          label: 'من',
                          value: cubit.from,
                          // The server's own sentence, under the box it is about — which is the
                          // whole reason a 422 keys its messages by field.
                          error: state.fromError,
                          onTap: () => _pick(context, isFrom: true),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _PickerTile(
                          icon: AppIcons.month,
                          label: 'إلى',
                          value: cubit.to,
                          error: state.toError,
                          onTap: () => _pick(context, isFrom: false),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (state) {
                    ProfitAndLossInitial() || ProfitAndLossLoading() => const _ReportSkeleton(),
                    // A refused date is already painted under the picker it belongs to; a page
                    // of «البيانات المدخلة غير صحيحة» over it would say the same thing twice
                    // and less usefully.
                    ProfitAndLossFailure() when !state.hasUnrenderedErrors =>
                      const _CorrectThePeriod(),
                    ProfitAndLossFailure(:final failure) => _FailureView(
                      message: failure.message,
                      onRetry: cubit.load,
                    ),
                    ProfitAndLossLoaded(:final summary) => RefreshIndicator(
                      onRefresh: cubit.refresh,
                      child: _Report(summary: summary),
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The figures, in the order they are read.
class _Report extends StatelessWidget {
  const _Report({required this.summary});

  final ProfitAndLossSummary summary;

  @override
  Widget build(BuildContext context) {
    final revenue = summary.revenue;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
      children: [
        _Totals(summary: summary),
        SizedBox(height: 24.h),

        _Section(
          title: 'تفاصيل الإيراد',
          child: Column(
            children: [
              _MoneyRow(label: 'المنتجات', value: revenue.product),
              SizedBox(height: 10.h),
              _MoneyRow(label: 'التصميم', value: revenue.service),
              if (revenue.additional case final additional?) ...[
                SizedBox(height: 10.h),
                _MoneyRow(label: 'التكلفة الإضافية', value: additional),
              ],
              // Gross sales, less what was given away, is the «الإيراد» tile above. Only from a
              // server that sends the breakdown; an older one's total leaves the discount in.
              if (revenue.hasNetBreakdown) ...[
                SizedBox(height: 12.h),
                const Divider(height: 1),
                SizedBox(height: 12.h),
                _MoneyRow(label: 'إجمالي المبيعات', value: revenue.gross!),
                SizedBox(height: 10.h),
                // Opens the orders the discounts went to — the period the report is showing.
                _MoneyRow(
                  label: 'الخصومات',
                  value: _negated(revenue.discount!),
                  note: switch (summary.ratios?.discountShare) {
                    final share? => '$share٪ من المبيعات',
                    null => null,
                  },
                  onTap: () => unawaited(
                    context.push(
                      Routes.profitAndLossDiscountsFor(
                        from: summary.period.from,
                        to: summary.period.to,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                _MoneyRow(label: 'صافي الإيراد', value: revenue.total),
              ],
            ],
          ),
        ),
        SizedBox(height: 20.h),

        _CostOfGoodsSold(cost: summary.costOfGoodsSold),

        // **The fee on orders whose courier we paid** — a cost of those sales, already off the
        // profit above, and kept out of «تفاصيل التكلفة» because it is not goods.
        if (summary.hasDeliveryCosts) ...[
          SizedBox(height: 20.h),
          _Section(
            title: 'التوصيل علينا',
            child: _MoneyRow(label: 'أجرة التوصيل على الطلبيات المجانية', value: summary.deliveryCosts!),
          ),
        ],

        // Gross profit less the running costs — absent against a server from before net profit.
        if (summary.operatingExpenses case final expenses?) ...[
          SizedBox(height: 20.h),
          _NetProfit(summary: summary, expenses: expenses),
        ],

        // Above the break, because it belongs to the arithmetic above it — it is a part of the
        // cost, named. Absent entirely against a server from before the feature.
        if (summary.losses case final losses?) ...[
          SizedBox(height: 20.h),
          _Losses(losses: losses),
        ],

        // The break in the page. Everything above is one arithmetic; what follows is not part
        // of it, and the gap plus the rule are what say so before a word is read.
        SizedBox(height: 32.h),
        const Divider(height: 1),
        SizedBox(height: 24.h),

        _CashCollected(summary: summary),
      ],
    );
  }
}

/// [amount] with a leading `-`, so a deduction reads as one, but a zero stays `0.00`, never `-0`.
String _negated(String amount) => (num.tryParse(amount) ?? 0) == 0 ? amount : '-$amount';

/// The period in one row: الإيراد، التكلفة، الربح.
///
/// **Three tiles rather than three cards down a page.** They are the same three figures the
/// blocks underneath break down, and they were each taking a block of their own — one of them a
/// card the height of a hand — for a number that is read in a second. Side by side they are also
/// *compared* rather than merely listed, which is the one thing a reader wants from them and the
/// reason they are in the order of the arithmetic: earned, spent, left.
///
/// **الربح is coloured only when it is a loss.** The payment board learned this: a mark that
/// appears in every state is a mark nobody reads, so a profit is drawn in the same ink as the two
/// beside it and the error tone is kept for the period that has to be acted on — never alone, a
/// losing period says so in a sentence under the row.
class _Totals extends StatelessWidget {
  const _Totals({required this.summary});

  final ProfitAndLossSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // `IntrinsicHeight` so the three are one band rather than three boxes of whatever height
        // their own number happened to need: a figure long enough to be scaled down would
        // otherwise leave its tile shorter than the two beside it. `stretch` alone cannot do it
        // inside a `ListView`, where the height is unbounded.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _TotalTile(
                  label: 'الإيراد',
                  value: summary.revenue.total,
                  change: summary.changes?.revenue,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _TotalTile(
                  label: 'التكلفة',
                  value: summary.costOfGoodsSold.total,
                  change: summary.changes?.cost,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _TotalTile(
                  label: 'الربح',
                  // Already carries its own `-`; the tile prints the server's string as it came.
                  value: summary.grossProfit,
                  tone: summary.isLoss ? scheme.error : null,
                  change: summary.changes?.grossProfit,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        // How many orders the three are about, and the one ratio that says whether they were
        // healthy. The count is the honest denominator: a small profit on two orders is not a
        // small profit on two hundred.
        Text(
          [
            '${summary.ordersRecognized} طلبية',
            if (summary.ratios?.grossMargin case final margin?) 'هامش الربح $margin٪',
          ].join(' · '),
          style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        // Which period the arrows under the tiles are measured against.
        if (summary.previous case final previous?) ...[
          SizedBox(height: 4.h),
          Text(
            'التغيّر مقارنةً بـ ${previous.period.label}',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        // The three tiles stop adding up once delivery on us is in the profit, so say why.
        if (summary.hasDeliveryCosts) ...[
          SizedBox(height: 8.h),
          Text(
            'الربح بعد خصم التوصيل علينا (${summary.deliveryCosts!.grouped}).',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        if (summary.isLoss) ...[
          SizedBox(height: 8.h),
          Text(
            'الفترة خاسرة — التكلفة أكبر من الإيراد.',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
      ],
    );
  }
}

/// One of the three: what it is, and what it came to.
///
/// The currency is inside each tile rather than once above the row — three tiles side by side
/// have no heading between them to hang a single «د.ل» off, and a bare `1,615` at the top of a
/// money screen is the one number a reader should never have to assume the unit of.
class _TotalTile extends StatelessWidget {
  const _TotalTile({required this.label, required this.value, this.tone, this.change});

  final String label;
  final String value;

  /// Overrides the ink of the amount — the loss tone, and nothing else.
  final Color? tone;

  /// How far this figure moved since the previous period, as the server sent it («12.5»,
  /// «-3.0»). Null when there is nothing to compare with.
  final String? change;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          SizedBox(height: 6.h),
          // A third of a phone is not much room for `12,450`, and a figure that overflows its
          // tile is worse than a figure drawn a point smaller.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  groupedDecimal(value),
                  // A Latin run: `12,450` renders as `450,12` without this, which is a different
                  // number rather than a rendering glitch.
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: tone ?? scheme.onSurface,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  'د.ل',
                  style: context.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (change case final moved?) ...[
            SizedBox(height: 4.h),
            Text(
              _changeLabel(moved),
              textDirection: TextDirection.ltr,
              style: context.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// «12.5» → «▲ 12.5٪», «-3.0» → «▼ 3.0٪», «0.0» → «0٪».
///
/// **Arrows, not colours.** Whether a rise is good depends on the tile — more revenue is, more
/// cost is not — and the page keeps colour for a loss alone, so the direction is drawn and the
/// judgement left to the reader.
String _changeLabel(String change) {
  final value = num.tryParse(change) ?? 0;

  if (value == 0) return '0٪';

  return value > 0 ? '▲ $change٪' : '▼ ${change.substring(1)}٪';
}

/// «صافي الربح» — the profit above, less the running costs spent in the same days.
///
/// **Its own block, after everything that is part of gross profit.** Rent and salaries are not a
/// cost of any one order; they are what it cost to keep the shop open while the orders were
/// made. So they come off the period's profit as a whole, by category, largest first.
///
/// The one line of small print says where the figures come from and where to change which
/// categories count, because a number nobody can trace back is a number nobody trusts.
class _NetProfit extends StatelessWidget {
  const _NetProfit({required this.summary, required this.expenses});

  final ProfitAndLossSummary summary;
  final PnlOperatingExpenses expenses;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final netProfit = summary.netProfit ?? summary.grossProfit;
    final margin = summary.ratios?.netMargin;
    final change = summary.changes?.netProfit;

    return _Section(
      title: 'صافي الربح',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MoneyRow(label: 'الربح الإجمالي', value: summary.grossProfit),
          SizedBox(height: 12.h),
          if (expenses.lines.isEmpty)
            Text(
              'لا مصاريف تشغيلية مسجّلة في هذه الفترة',
              style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            for (final (index, line) in expenses.lines.indexed) ...[
              if (index > 0) SizedBox(height: 10.h),
              _MoneyRow(label: line.name, value: _negated(line.amount)),
            ],
          SizedBox(height: 10.h),
          _MoneyRow(label: 'إجمالي المصاريف', value: _negated(expenses.total)),
          SizedBox(height: 12.h),
          const Divider(height: 1),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                'صافي الربح',
                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                groupedDecimal(netProfit),
                textDirection: TextDirection.ltr,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: summary.isNetLoss ? scheme.error : scheme.onSurface,
                ),
              ),
            ],
          ),
          if (margin != null || change != null) ...[
            SizedBox(height: 4.h),
            Text(
              [
                if (margin != null) 'هامش صافي الربح $margin٪',
                if (change != null) '${_changeLabel(change)} عن الفترة السابقة',
              ].join(' · '),
              style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          SizedBox(height: 10.h),
          Text(
            'من مصاريف الخزينة في هذه الأيام. التصنيفات المحسوبة تُضبط من «تصنيفات المصروفات».',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// تفاصيل التكلفة — what the period's cost was made of.
///
/// **The three parts as they arrived, and no fourth number computed from them.** إجمالي التكلفة
/// is a tile above, and it is a cached column on the orders while these three are summed from the
/// order *lines* — two tables with two scopes, allowed to disagree. Adding the three up here to
/// check the tile would be the screen inventing a figure the server never gave it.
class _CostOfGoodsSold extends StatelessWidget {
  const _CostOfGoodsSold({required this.cost});

  final PnlCostOfGoodsSold cost;

  @override
  Widget build(BuildContext context) {
    final tones = _costTones(context.colorScheme);

    return _Section(
      title: 'تفاصيل التكلفة',
      child: Column(
        children: [
          _MoneyRow(label: 'المواد', value: cost.material, dot: tones[0]),
          SizedBox(height: 10.h),
          _MoneyRow(label: 'العمالة', value: cost.labor, dot: tones[1]),
          SizedBox(height: 10.h),
          _MoneyRow(label: 'المصاريف العامة', value: cost.overhead, dot: tones[2]),
          SizedBox(height: 12.h),
          _CostMix(cost: cost),
        ],
      ),
    );
  }
}

/// The mix of the three parts, as one strip the width of the block.
///
/// **Proportions of their own sum, never of the total above them** — those two figures come from
/// different tables and need not agree, so a strip measured against إجمالي التكلفة could end
/// short of its own container and read as a fourth, missing part.
///
/// Drawn by hand rather than by the chart library: a one-dimensional strip is three boxes in a
/// row, and there is no axis, scale or touch layer here for `fl_chart` to be carrying. The colours
/// are the same three the rows above wear, which is what ties a segment to its figure — the strip
/// is never asked to carry a label of its own.
class _CostMix extends StatelessWidget {
  const _CostMix({required this.cost});

  final PnlCostOfGoodsSold cost;

  @override
  Widget build(BuildContext context) {
    final tones = _costTones(context.colorScheme);
    final parts = [
      cost.material,
      cost.labor,
      cost.overhead,
    ].map((value) => num.tryParse(value)?.toDouble() ?? 0).toList();

    // A period whose cost was never recorded is a row of zeros, and a strip of nothing is worse
    // than no strip: an empty bar reads as a bar that failed to draw.
    if (parts.every((part) => part <= 0)) return const SizedBox.shrink();

    return SizedBox(
      height: 8.h,
      child: Row(
        // A `DecoratedBox` with no child has no height of its own, and a `Row` centres its
        // children by default — which lays every segment out at zero and leaves a strip that is
        // silently not there while every figure around it still reads correctly.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < parts.length; index++)
            if (parts[index] > 0) ...[
              // The gap between two segments is what keeps a pale one from bleeding into the
              // segment beside it; it is surface, not a colour of its own.
              if (index > 0) SizedBox(width: 2.w),
              Expanded(
                key: ValueKey('cost-mix-$index'),
                flex: (parts[index] * 1000).round(),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tones[index],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}

/// The mark itself, at the size it is legible at rather than the size it is decorative at.
class _Dot extends StatelessWidget {
  const _Dot({required this.tone});

  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10.w,
      height: 10.w,
      decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
    );
  }
}

/// The three steps المواد, العمالة and المصاريف العامة are drawn in, in that order.
///
/// **One hue at three strengths, not three accents.** The parts of a cost are one measure split
/// three ways, which is what a sequential ramp is for; and the generated palette has no three
/// accents that separate anyway — `tertiary` and `secondary` in it are a blue-grey and a
/// teal-grey a deuteranope cannot tell apart, and neither can most people. Stepping one hue
/// instead separates by lightness, which survives every kind of colour vision and a photocopier.
///
/// Alpha over the card's own surface rather than three literal colours: `theme.dart` is generated
/// and replaced wholesale, so a hex written here would quietly stop matching the app around it.
/// The three steps are `1.0 / 0.62 / 0.40`, and the last one is not lower than that on purpose:
/// a fainter third step separates from the second by less than the eye reliably resolves, and on
/// the dark surface it stops being visible at all. Measured in both brightnesses, not judged.
List<Color> _costTones(ColorScheme scheme) => [
  scheme.tertiary,
  scheme.tertiary.withValues(alpha: 0.62),
  scheme.tertiary.withValues(alpha: 0.40),
];

/// Money that came in, reported beside the report and never inside it.
///
/// **Not netted against anything, and said so in words.** It is every payment whose day fell in
/// the window, whichever order it was against — a deposit on a job still in printing counts here
/// and appears nowhere above. It is also gross: a refund is not taken off it, so «صافي» is a
/// word this card must never use.
class _CashCollected extends StatelessWidget {
  const _CashCollected({required this.summary});

  final ProfitAndLossSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final writeOffs = summary.writeOffs;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.payment, size: 18.sp, color: scheme.onSurfaceVariant),
              SizedBox(width: 8.w),
              Text(
                'النقد المحصَّل',
                style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const Spacer(),
              // A year's takings is a long number, and `titleLarge` beside a label and an icon
              // runs out of phone before it runs out of digits — scaled down rather than
              // overflowed, because a clipped amount is a wrong amount.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    groupedDecimal(summary.cashCollected),
                    textDirection: TextDirection.ltr,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'د.ل',
                style: context.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'كل ما دخل الصندوق في هذه الفترة، أياً كانت الطلبية التي دُفع عليها. '
            'لا يُطرح من التكلفة ولا يدخل في الربح أعلاه، والمبالغ المستردة لا تُخصم منه.',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          // **على الرفّ نفسه، لا في «الخسائر».** الشطب يُسقط ديناً على عميل: لا بضاعة صُنعت ولا
          // تلفت، وهذا الكشف يعترف بالإيراد يوم التسليم ولا يحمل جانب مصاريف أصلاً — فلا موضع
          // في الحساب أعلاه يُعلَّق عليه ديْنٌ مشكوك فيه. الخادم يرسله بجانب النقد لهذا السبب،
          // ويقوله في تعليقه؛ وهنا يُقرأ حيث يُقرأ النقد: تسويةً، لا طرحاً.
          //
          // بحجم `titleMedium` لا `titleLarge` فوقه: هو الرقم الأصغر شأناً في البطاقة، ورقمان
          // بالحجم نفسه يتنازعان أيّهما عنوانها.
          if (writeOffs case final writtenOff?) ...[
            SizedBox(height: 16.h),
            Row(
              children: [
                Icon(AppIcons.writeOff, size: 18.sp, color: scheme.onSurfaceVariant),
                SizedBox(width: 8.w),
                Text(
                  'المبالغ المشطوبة',
                  style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const Spacer(),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      groupedDecimal(writtenOff),
                      textDirection: TextDirection.ltr,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  'د.ل',
                  style: context.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'ما قرّرت المطبعة أنها لن تُحصّله — فرقٌ أُقفل على طلبيةٍ عادت ناقصة. '
              'لا يُطرح من الربح أعلاه، والشطب الذي أُلغي لا يُحتسب.',
              style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// ما صُنع ولم يُبَع: التلف، وما تركه العميل على الطاولة.
///
/// **يُذكر ولا يُطرح.** الرقمان داخل «الربح الإجمالي» أصلاً — خرجت المواد من الرف واحتُسبت
/// تكلفتها — فبطاقةٌ تبدو طرحاً تحكي الحكاية مرتين، ومن يطرح ٥٢٠ من ٧٬٥٠٠ يخطئ بخمسمئةٍ
/// وعشرين بالضبط. السطر تحت العنوان يقولها قبل أن تُقرأ الأرقام، لا بعدها.
///
/// **والخسارتان مفصولتان.** التلف خطؤنا في الطباعة، وما لم يستلمه العميل بضاعةٌ صُنعت كما
/// طُلبت تماماً ولا يشتريها غيره — إصلاحان مختلفان، ورقمٌ واحد يجمعهما يخفي أيّهما ساء.
///
/// **والصفر يُرسم.** بطاقةٌ تختفي في الشهر الجيّد لا تُعلّم أحداً أين يجد الرقم في الشهر السيّئ.
class _Losses extends StatelessWidget {
  const _Losses({required this.losses});

  final PnlLosses losses;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return _Section(
      title: 'الخسائر',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'محتسبة ضمن الربح أعلاه',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          SizedBox(height: 12.h),
          _MoneyRow(label: 'خسارة تلف', value: losses.scrap),
          SizedBox(height: 10.h),
          _MoneyRow(label: 'خسارة تسليم جزئي', value: losses.partialDelivery),
          // Only from a server that reports it — an older one has no such line.
          if (losses.compensation case final compensation?) ...[
            SizedBox(height: 10.h),
            _MoneyRow(label: 'خسائر التعويض', value: compensation),
          ],
          SizedBox(height: 10.h),
          _MoneyRow(label: 'الإجمالي', value: losses.total),
        ],
      ),
    );
  }
}

/// A block of figures under one heading.
///
/// The currency is stated once, in the heading, so every row underneath is a bare number —
/// the same trick the price grid on a product uses, and for the same reason: «د.ل» repeated
/// down a column is four words competing with the four numbers they qualify.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
            const Spacer(),
            Text('د.ل', style: context.textTheme.bodySmall?.copyWith(color: scheme.outline)),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: child,
        ),
      ],
    );
  }
}

/// One figure: what it is on one side, what it is on the other.
///
/// [value] arrives as the server's decimal string and is grouped by string surgery — never
/// parsed. `'0.00'` is a real answer here, so a zero row is drawn like any other rather than
/// hidden: a cost of nothing is a fact about the period.
class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value, this.dot, this.note, this.onTap});

  final String label;
  final String value;

  /// The colour this row wears in [_CostMix], if it is drawn there.
  ///
  /// The mark is what ties a segment of the strip to the figure it is, which is why the strip
  /// itself carries no labels of its own.
  final Color? dot;

  /// A short qualifier beside the label — the discount's share of sales.
  final String? note;

  /// Opens what the figure is made of. A tappable row carries a chevron, so it says so.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    final row = Row(
      children: [
        if (dot case final tone?) ...[_Dot(tone: tone), SizedBox(width: 8.w)],
        // The words give way, never the figure: a long category name or the note beside it is
        // cut short before the amount is pushed off the edge.
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              if (note case final text?) ...[
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(color: scheme.outline),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          groupedDecimal(value),
          textDirection: TextDirection.ltr,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        if (onTap != null) ...[
          SizedBox(width: 4.w),
          Icon(AppIcons.forward, size: 18.sp, color: scheme.onSurfaceVariant),
        ],
      ],
    );

    if (onTap == null) return row;

    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8.r), child: row);
  }
}

/// A row that opens a date picker and shows what came back.
class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.error,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: error == null
                      ? scheme.outlineVariant.withValues(alpha: 0.7)
                      : scheme.error,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20.sp, color: scheme.onSurfaceVariant),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          value,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (error case final message?) ...[
          SizedBox(height: 4.h),
          Text(message, style: context.textTheme.bodySmall?.copyWith(color: scheme.error)),
        ],
      ],
    );
  }
}

/// The shape of the report, drawn before its figures arrive.
///
/// A skeleton rather than a spinner: the layout does not jump when the numbers land, and the
/// wait is spent looking at where they will be.
class _ReportSkeleton extends StatelessWidget {
  const _ReportSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
      children: [
        Row(
          children: [
            Expanded(
              child: _SkeletonBox(height: 68.h, radius: 16.r),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _SkeletonBox(height: 68.h, radius: 16.r),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _SkeletonBox(height: 68.h, radius: 16.r),
            ),
          ],
        ),
        SizedBox(height: 24.h),
        _SkeletonBox(height: 96.h, radius: 16.r),
        SizedBox(height: 20.h),
        _SkeletonBox(height: 140.h, radius: 16.r),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// What is left on the page once the server's complaint is already under a picker.
class _CorrectThePeriod extends StatelessWidget {
  const _CorrectThePeriod();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Text(
          'صحّح الفترة أعلاه لعرض التقرير',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 48.sp, color: context.colorScheme.error),
            SizedBox(height: 16.h),
            Text(
              // The server's own Arabic, not a generic apology: it usually says what to do.
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 20.h),
            FilledButton.icon(
              onPressed: onRetry,
              icon: Icon(AppIcons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
