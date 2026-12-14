import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_layout.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// «البيع الفوري»: what the counter sells, at what price, and the button that starts a sale.
///
/// **Folding hides the sizes and nothing else** (dashboard.md §3): the product, its price, how
/// many sizes it has and «طلب فوري» stay on screen either way. Open on a new session; the
/// choice lives in [HomeLayout].
///
/// **Any number of products, and prices that differ by size.** A product whose sizes share a
/// price shows that one price; one whose sizes differ shows the range when folded and each
/// size's own price when open, never one price that is wrong for some of them.
class InstantSaleCard extends StatelessWidget {
  const InstantSaleCard({required this.board, required this.onNewOrder, this.layout, super.key});

  final InstantBoard board;
  final VoidCallback onNewOrder;

  /// The session's layout. Injected in tests; the app's singleton otherwise.
  final HomeLayout? layout;

  @override
  Widget build(BuildContext context) {
    final state = layout ?? sl<HomeLayout>();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final expanded = state.instantExpanded;

        return BoardSurface(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FoldHeader(
                icon: LucideIcons.zap,
                title: 'البيع الفوري',
                expanded: expanded,
                onToggle: state.toggleInstant,
              ),
              SizedBox(height: 12.h),
              if (board.products.isEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Text(
                    'لا توجد أصناف مفعّلة للبيع الفوري',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Column(
                    key: ValueKey(expanded),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, product) in board.products.indexed) ...[
                        if (index > 0) SizedBox(height: expanded ? 12.h : 14.h),
                        if (expanded)
                          _ProductDetail(product: product)
                        else
                          _ProductSummary(product: product),
                      ],
                    ],
                  ),
                ),
              SizedBox(height: 16.h),
              AppButton(
                label: 'طلب فوري',
                icon: LucideIcons.plus,
                // Taller with the reader's text size: the button's own 54 fits its label at the
                // ordinary size only, and cut it at the bottom on a small phone (QA34).
                height: 54.h * MediaQuery.textScalerOf(context).scale(1).clamp(1, 2),
                // Drawn disabled rather than hidden, with the reason under it: an employee with
                // the grant and no branch should learn why, not wonder where the button went.
                onPressed: board.canSell ? onNewOrder : null,
              ),
              if (!board.canSell)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    'لا يوجد فرع نشط مُسنَد لك — راجع الإدارة',
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The folded line: the name and how many sizes on the right, the price on the left.
class _ProductSummary extends StatelessWidget {
  const _ProductSummary({required this.product});

  final InstantProduct product;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final price = ProductPrice.of(product);

    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  sizeCount(product.variants.length),
                  style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          _PriceBox(
            rowWidth: constraints.maxWidth,
            child: Text(
              price.withUnit(product.unitLabel),
              maxLines: 1,
              softWrap: false,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The open product: name and price, then every size with its measurements.
class _ProductDetail extends StatelessWidget {
  const _ProductDetail({required this.product});

  final InstantProduct product;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final price = ProductPrice.of(product);
    final columns = product.variants.length.clamp(1, 4);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: boardInsetColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: Icon(LucideIcons.shoppingBag, size: 22.r, color: scheme.onSurfaceVariant),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        price.isUniform ? 'سعر موحد لجميع المقاسات' : 'السعر حسب المقاس',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                // Partly priced: the caption already says the price goes by size and each tile
                // states its own, so a big «السعر حسب المقاس» would only repeat it.
                if (price.isFigure || price.isUniform) ...[
                  SizedBox(width: 12.w),
                  _PriceBox(
                    rowWidth: constraints.maxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          price.amount,
                          maxLines: 1,
                          softWrap: false,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                        if (product.unitLabel.isNotEmpty)
                          Text(
                            'لكل ${product.unitLabel}',
                            maxLines: 1,
                            softWrap: false,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (product.variants.isNotEmpty) ...[
            SizedBox(height: 14.h),
            CenteredGrid(
              columns: columns,
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final variant in product.variants)
                  _SizeTile(variant: variant, showPrice: !price.isUniform),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One size: its name and its measurements, and its own price when the sizes differ.
class _SizeTile extends StatelessWidget {
  const _SizeTile({required this.variant, required this.showPrice});

  final InstantProductVariant variant;
  final bool showPrice;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final dimensions = variant.widthCm != null && variant.heightCm != null
        ? '${variant.widthCm} × ${variant.heightCm}'
        : null;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: boardCardColor(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _OneLine(
            variant.label,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          if (dimensions != null) ...[
            SizedBox(height: 4.h),
            // Measurements read left to right whatever the page's direction: «25 × 35», width
            // first. Drawn in the page's RTL they would print reversed.
            _OneLine(
              dimensions,
              textDirection: TextDirection.ltr,
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          if (showPrice) ...[
            SizedBox(height: 4.h),
            _OneLine(
              variant.unitPrice == null ? 'غير مسعّر' : '${variant.unitPrice!.grouped} د.ل',
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The price beside a product's name: at most half the row, shrunk rather than wrapped when the
/// text is large or the range long, so neither the price nor the name is pushed off the card.
class _PriceBox extends StatelessWidget {
  const _PriceBox({required this.rowWidth, required this.child});

  /// The width of the row the price shares with the name.
  final double rowWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: rowWidth / 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: child,
      ),
    );
  }
}

/// A short value that must never break across lines: shrunk to fit instead.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {this.style, this.textDirection});

  final String text;
  final TextStyle? style;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false, textDirection: textDirection, style: style),
    );
  }
}

/// A product's price as the card states it: one figure when every size shares it, the range
/// when they differ.
@immutable
class ProductPrice {
  const ProductPrice._({required this.amount, required this.isUniform, this.isFigure = true});

  factory ProductPrice.of(InstantProduct product) {
    final priced = [for (final variant in product.variants) ?variant.unitPrice];
    if (priced.isEmpty) {
      return const ProductPrice._(amount: 'غير مسعّر', isUniform: true, isFigure: false);
    }

    // Some sizes priced and some not: no figure is true of the product, so the folded line
    // says the price goes by size and the open card lists each one (dashboard.md §3, QA31).
    if (priced.length != product.variants.length) {
      return const ProductPrice._(amount: 'السعر حسب المقاس', isUniform: false, isFigure: false);
    }

    // Compared as numbers, drawn as the server's own strings: «36.000» and «36» are one price.
    priced.sort((a, b) => (double.tryParse(a) ?? 0).compareTo(double.tryParse(b) ?? 0));
    final low = priced.first.grouped;
    final high = priced.last.grouped;

    // The range sits in an LTR isolate so «30 – 36» keeps its order inside the Arabic line.
    return ProductPrice._(
      amount: low == high ? '$low د.ل' : '\u2066$low – $high\u2069 د.ل',
      isUniform: low == high,
    );
  }

  /// «36 د.ل», «30 – 36 د.ل», or words when no figure is true of every size.
  final String amount;

  /// Whether one price is true of every size.
  final bool isUniform;

  /// Whether [amount] is a figure at all, and so takes a unit.
  final bool isFigure;

  /// «36 د.ل / كجم».
  String withUnit(String unit) => unit.isEmpty || !isFigure ? amount : '$amount / $unit';
}

/// «مقاس واحد»، «مقاسان»، «3 مقاسات»، «11 مقاساً» — the count read the way Arabic counts.
String sizeCount(int count) => switch (count) {
  0 => 'بلا مقاسات',
  1 => 'مقاس واحد',
  2 => 'مقاسان',
  <= 10 => '$count مقاسات',
  _ => '$count مقاساً',
};
