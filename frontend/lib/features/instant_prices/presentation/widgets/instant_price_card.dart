import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One product in «البيع الفوري» — reference mockup `1334033e` (INSTANT-PRICES-HANDOVER.md §5).
///
/// Right to left: the product and its line on the right, the price on the left with the unit
/// under it, the sizes below in the order the server sends them. A changed price is struck
/// through in grey above the new one, with the yellow alert on top and «تم الاطلاع على السعر
/// الجديد» at the bottom until the employee confirms it.
///
/// Folding is a visual choice of this widget alone ([collapsible]); what is open first is
/// decided by the section.
class InstantPriceCard extends StatefulWidget {
  const InstantPriceCard({
    required this.product,
    required this.onAcknowledge,
    this.initiallyOpen = true,
    this.collapsible = false,
    this.isAcknowledging = false,
    super.key,
  });

  final InstantPriceProduct product;
  final VoidCallback onAcknowledge;
  final bool initiallyOpen;

  /// Whether the header folds the sizes away — only when there is more than one product.
  final bool collapsible;

  final bool isAcknowledging;

  @override
  State<InstantPriceCard> createState() => _InstantPriceCardState();
}

class _InstantPriceCardState extends State<InstantPriceCard> {
  late bool _open = widget.initiallyOpen || !widget.collapsible;

  @override
  void didUpdateWidget(InstantPriceCard old) {
    super.didUpdateWidget(old);

    // A change that arrives while the card is folded opens it: it is waiting to be read.
    if (!old.product.needsAcknowledgement && widget.product.needsAcknowledgement) _open = true;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final scheme = context.colorScheme;
    final isOpen = _open || !widget.collapsible;

    // The app's own card, as every card on the home screen around it is drawn.
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: boardCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (product.alert case final alert?) ...[
            _Alert(text: alert),
            Divider(height: 20.h, color: scheme.outlineVariant.withValues(alpha: 0.8)),
          ],
          InkWell(
            onTap: widget.collapsible ? () => setState(() => _open = !_open) : null,
            borderRadius: BorderRadius.circular(12.r),
            child: _Header(product: product, isOpen: isOpen, collapsible: widget.collapsible),
          ),
          if (isOpen) ...[
            SizedBox(height: 12.h),
            _SizeGrid(product: product),
            if (product.needsAcknowledgement) ...[
              SizedBox(height: 12.h),
              AppButton.outlined(
                label: 'تم الاطلاع على السعر الجديد',
                icon: AppIcons.priceSeen,
                isLoading: widget.isAcknowledging,
                onPressed: widget.onAcknowledge,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  const _Alert({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final warn = context.colorScheme.warn;

    return Row(
      children: [
        Icon(AppIcons.priceChanged, size: 20.sp, color: warn),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: context.textTheme.bodyMedium?.copyWith(color: warn, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.product, required this.isOpen, required this.collapsible});

  final InstantPriceProduct product;
  final bool isOpen;
  final bool collapsible;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final sizes = product.sizes.length;

    return Row(
      children: [
        Icon(AppIcons.instantProduct, size: 30.sp, color: scheme.primary),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              // One size says its price on its own; a line about «all the sizes» would be noise.
              if (sizes > 1) ...[
                SizedBox(height: 2.h),
                Text(
                  product.price.isSingle ? 'سعر موحد لجميع المقاسات' : 'السعر حسب المقاس',
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
              if (product.isNew) ...[SizedBox(height: 6.h), const _Badge(text: 'صنف جديد')],
            ],
          ),
        ),
        SizedBox(width: 8.w),
        _PriceBlock(product: product),
        if (collapsible) ...[
          SizedBox(width: 6.w),
          Icon(isOpen ? AppIcons.collapse : AppIcons.expand, color: scheme.onSurfaceVariant),
        ],
      ],
    );
  }
}

/// The price on the left of the card: the old one struck through when it changed, the current
/// one in the brand colour, and the unit under them.
class _PriceBlock extends StatelessWidget {
  const _PriceBlock({required this.product});

  final InstantPriceProduct product;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      children: [
        if (product.previous case final previous?)
          Text(
            priceText(previous),
            style: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
              decorationColor: scheme.onSurfaceVariant,
            ),
          ),
        // The price as the app draws every number it wants read: in its teal, with no pill.
        Text(
          priceText(product.price),
          style: context.textTheme.headlineSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          product.unitLabel,
          style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// «36 د.ل», or «36–42 د.ل» when the sizes differ.
String priceText(PriceRange range) =>
    range.isSingle ? '${range.min.grouped} د.ل' : '${range.min.grouped}–${range.max.grouped} د.ل';

/// The sizes, four to a row and wrapping after, in the server's order — right to left.
class _SizeGrid extends StatelessWidget {
  const _SizeGrid({required this.product});

  final InstantPriceProduct product;

  @override
  Widget build(BuildContext context) {
    final gap = 8.w;
    // Each size's own price only when they differ, or when it has quantity breaks («يبدأ من»):
    // one price for all is said once, in the header (spec §4.1).
    final showsPrices = !product.price.isSingle || product.sizes.any((s) => s.tiered);

    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = product.sizes.length < 4 ? product.sizes.length : 4;
        final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final size in product.sizes)
              SizedBox(
                width: width,
                child: _SizeTile(size: size, showsPrice: showsPrices),
              ),
          ],
        );
      },
    );
  }
}

class _SizeTile extends StatelessWidget {
  const _SizeTile({required this.size, required this.showsPrice});

  final InstantPriceSize size;
  final bool showsPrice;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final changed = size.previousPrice != null;

    // A card inside a card: the page's tint and no shadow, as the open status sections draw
    // theirs. A changed size keeps the warning border until it is acknowledged.
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: changed ? scheme.warn : scheme.outlineVariant.withValues(alpha: 0.6),
          width: changed ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            size.label,
            textAlign: TextAlign.center,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          if (size.dimensions case final dimensions?)
            Text(
              dimensions,
              // Width × height as written, never mirrored by the right-to-left line.
              textDirection: TextDirection.ltr,
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (showsPrice || changed) ...[
            SizedBox(height: 4.h),
            if (size.previousPrice case final previous?)
              Text(
                '${previous.grouped} د.ل',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: scheme.onSurfaceVariant,
                ),
              ),
            Text(
              size.tiered ? 'يبدأ من ${size.price.grouped}' : '${size.price.grouped} د.ل',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (size.isNew) ...[SizedBox(height: 4.h), const _Badge(text: 'مقاس جديد')],
          if (size.isOutOfStock) ...[
            SizedBox(height: 4.h),
            Text(
              'غير متوفر',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: scheme.warnContainer,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style: context.textTheme.labelSmall?.copyWith(
          color: scheme.onWarnContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
