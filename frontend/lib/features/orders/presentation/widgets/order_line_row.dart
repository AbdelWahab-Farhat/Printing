import 'dart:async';

import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/line_quote_cubit.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One line of an order being taken, as the form holds it.
///
/// The two text controllers and the Cubit are widget-lifecycle resources — they belong to the
/// screen's `State`, which is what disposes them. Held together in one object so a line is
/// added and removed as a unit rather than as three parallel lists that can fall out of step.
///
/// **Nothing here says what comes off the shelf.** A product sold by the piece and stocked by
/// the kilo has no conversion between the two, so the figure is asked for on the way into
/// «جاهزة» — by the foreman with the parcel and the scale in front of them, not by a clerk on
/// the phone agreeing a piece count before anything has been printed.
class OrderLineDraft {
  OrderLineDraft({required this.product, required this.variant, required this.quote}) {
    // A bag the catalogue prices «حسب الطلب» has no answer to fetch — asking would only ever
    // produce `ProductRequiresManualQuote`. The line says so from the moment it is added.
    if (isPricedByHand) quote.priceByHand();

    // Opens on the catalogue's figure where there is one, so the clerk corrects a number rather
    // than retyping it. Absent for anybody without `products.view_cost` — the key never arrives.
    unitCost.text = variant.costPrice ?? '';
  }

  final Product product;
  final ProductVariant variant;

  /// This line's own price, re-asked as the quantity is typed. One per line, not one per screen.
  final LineQuoteCubit quote;

  final TextEditingController quantity = TextEditingController();

  /// Only ever filled for [isPricedByHand]. For everything else the catalogue's rate wins and
  /// a number typed here would be ignored by the server anyway.
  final TextEditingController unitPrice = TextEditingController();

  /// Whether a person names the price on this line.
  ///
  /// `has_listed_prices` is the server's own answer about the product, not a rule re-derived
  /// here from the pricing mode.
  bool get isPricedByHand => !product.hasListedPrices;

  /// What the vendor charges for one unit of this job. Only ever drawn for [takesVendorCost],
  /// and only for a holder of `products.view_cost`. See OUTSOURCED-PRODUCTS.md §6.1.
  final TextEditingController unitCost = TextEditingController();

  /// Whether this line is a vendor's work — the one kind whose cost is a typed number rather
  /// than what the shelf and the rate table say.
  bool get takesVendorCost => product.productCategory?.productionMode.hasCostPrice ?? false;

  void dispose() {
    quantity.dispose();
    unitPrice.dispose();
    unitCost.dispose();
    unawaited(quote.close());
  }
}

/// One line on the form: what it is, how many, and what that costs.
///
/// **The price under the box is the server's.** Every change of quantity asks the catalogue
/// again — after a pause, so a three-digit number is one request rather than three — and what
/// comes back is shown as sent, including a refusal: «أقل كمية لهذا المنتج هي ١٠٠ قطعة» is a
/// useful thing to read while typing, and far better than a blank.
class OrderLineRow extends StatefulWidget {
  const OrderLineRow({
    required this.line,
    required this.onChanged,
    required this.onRemove,
    this.quantityError,
    this.unitPriceError,
    this.unitCostError,
    this.showVendorCost = false,
    this.action,
    super.key,
  });

  final OrderLineDraft line;

  /// A control beside the delete button — «نقل إلى…» on the new-order screen. Absent, the row
  /// is exactly what it always was.
  final Widget? action;

  /// Fired on every keystroke, so the screen above can re-evaluate whether the form is complete
  /// and clear a stale refusal from the last submit.
  final VoidCallback onChanged;

  final VoidCallback onRemove;

  /// The server's complaint about this line, if the last submit produced one.
  final String? quantityError;
  final String? unitPriceError;
  final String? unitCostError;

  /// Whether the reader holds `products.view_cost` — decided by the screen from the session.
  /// The server refuses a cost from anybody else, so the box is never drawn for them.
  final bool showVendorCost;

  @override
  State<OrderLineRow> createState() => _OrderLineRowState();
}

class _OrderLineRowState extends State<OrderLineRow> {
  Timer? _debounce;

  /// Long enough that typing «300» is one request, short enough that the price appears while
  /// the clerk is still looking at the box.
  static const Duration _pause = Duration(milliseconds: 400);

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQuantity(String value) {
    widget.onChanged();

    if (widget.line.isPricedByHand) return;

    _debounce?.cancel();
    _debounce = Timer(_pause, () {
      if (!mounted) return;

      widget.line.quote.quote(
        productId: widget.line.product.id,
        variantId: widget.line.variant.id,
        quantity: value,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final line = widget.line;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 8.w, 12.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.product.name,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      line.variant.label,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              ?widget.action,
              IconButton(
                onPressed: widget.onRemove,
                icon: Icon(AppIcons.delete, size: 20.r),
                tooltip: 'حذف البند',
                color: scheme.error,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          AppTextField(
            controller: line.quantity,
            label: 'الكمية',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp('[-+ ]'))],
            errorText: widget.quantityError,
            onChanged: _onQuantity,
          ),
          if (line.isPricedByHand) ...[
            SizedBox(height: 8.h),
            AppTextField(
              controller: line.unitPrice,
              label: 'سعر الوحدة',
              // Said here rather than in a note under the section: this box exists for this
              // product and no other, and the reason belongs beside it.
              helperText: 'هذا المنتج يُسعَّر حسب الطلب',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp('[-+ ]'))],
              errorText: widget.unitPriceError,
              onChanged: (_) => widget.onChanged(),
            ),
          ],
          // Optional: left empty, the order is asked for it on the way into «جاهزة», when the
          // vendor's bill is in somebody's hand.
          if (widget.showVendorCost && line.takesVendorCost) ...[
            SizedBox(height: 8.h),
            AppTextField(
              controller: line.unitCost,
              label: 'تكلفة المورد لل${line.product.pricingUnitLabel}',
              helperText: 'ما يتقاضاه المورد عن هذه الطلبية — يُطلب عند «جاهزة» إن تُرك فارغاً',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp('[-+ ]'))],
              errorText: widget.unitCostError,
              onChanged: (_) => widget.onChanged(),
            ),
          ],
          SizedBox(height: 8.h),
          BlocBuilder<LineQuoteCubit, LineQuoteState>(
            bloc: line.quote,
            builder: (context, state) => LineQuotePrice(state: state),
          ),
        ],
      ),
    );
  }
}

/// What the catalogue said about this line — or why it said nothing.
///
/// Public because the edit screen shows the same sentence under a line whose quantity changed.
class LineQuotePrice extends StatelessWidget {
  const LineQuotePrice({required this.state, super.key});

  final LineQuoteState state;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final small = context.textTheme.bodySmall;

    return switch (state) {
      LineQuoteIdle() => Text(
        'أدخل الكمية ليُحسب السعر',
        style: small?.copyWith(color: scheme.onSurfaceVariant),
      ),
      LineQuoteByHand() => Text(
        'السعر من عندك — الكتالوج لا يسعّر هذا المنتج',
        style: small?.copyWith(color: scheme.onSurfaceVariant),
      ),
      LineQuoteLoading() => Row(
        children: [
          SizedBox(
            width: 12.r,
            height: 12.r,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8.w),
          Text('جارٍ التسعير…', style: small?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
      // The server's sentence, shown as sent: «أقل كمية…», «لا يوجد سعر لهذه الكمية».
      LineQuoteFailure(:final failure) => Text(
        failure.message,
        style: small?.copyWith(color: scheme.error),
      ),
      LineQuotePriced(:final quote) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${quote.unitPriceLabel} د.ل × ${quote.quantityLabel} '
            '${quote.unitLabel} = ${quote.totalLabel} د.ل',
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
          if (quote.nextTier case final next?)
            Text(
              // The saving still on the table, which is the one thing a clerk can act on while
              // the customer is still on the phone.
              'أضف ${next.quantityToReachLabel} ليصبح السعر ${next.unitPriceLabel} د.ل',
              style: small?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    };
  }
}
