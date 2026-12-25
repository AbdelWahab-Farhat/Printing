import 'dart:math' as math;

import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/bundle_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The bundles list's filters as one bar, with a highlight that slides under the chosen one.
///
/// All four are always in sight, in equal shares of the width, so nothing has to be scrolled to
/// be found. Only the highlight moves, and only by offset; the words stay where they are.
class BundleFilterBar extends StatelessWidget {
  const BundleFilterBar({required this.selected, required this.onSelected, super.key});

  final BundleFilter selected;
  final ValueChanged<BundleFilter> onSelected;

  @visibleForTesting
  static const Key highlightKey = ValueKey('bundle-filter-highlight');

  static const Duration _slide = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final inset = EdgeInsets.all(4.w);
    const filters = BundleFilter.values;

    // Counted in widths of the highlight itself, away from the side reading starts on.
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final offset = Offset((isRtl ? -1.0 : 1.0) * filters.indexOf(selected), 0);
    final highlight = DecoratedBox(
      key: highlightKey,
      decoration: BoxDecoration(
        color: isDark ? scheme.primaryContainer : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: const SizedBox.expand(),
    );

    return Container(
      // A thumb's height on a phone smaller than the design too, and taller with the text.
      height: math.max(44.h, 44) * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: inset,
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1 / filters.length,
              child: MediaQuery.disableAnimationsOf(context)
                  ? FractionalTranslation(translation: offset, child: highlight)
                  : AnimatedSlide(
                      offset: offset,
                      duration: _slide,
                      curve: Curves.easeOutCubic,
                      child: highlight,
                    ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset.left),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final filter in filters)
                    Expanded(
                      child: _Segment(
                        label: filter.label,
                        isSelected: filter == selected,
                        onTap: () => onSelected(filter),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11.r),
          child: Center(
            // Shrunk rather than cut: a filter whose word is missing its end is a guess.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Text(
                  label,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
