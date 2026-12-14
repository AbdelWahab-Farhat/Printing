import 'dart:math' as math;

import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The smallest tap target the board draws, in logical pixels (dashboard.md §8).
///
/// The app scales every size from a 430-wide design, so on a smaller phone a scaled «44» shrinks
/// under it; a target is never smaller than this, whatever the phone.
const double kBoardMinTouch = 44;

/// The smallest status label the board draws (dashboard.md §8: 13–15sp), for the same reason.
const double kBoardMinLabel = 13;

/// [scaled], but never under [floor].
double atLeast(double scaled, double floor) => math.max(scaled, floor);

/// The width of the cell a board card is drawn in, handed down by [CenteredGrid] and the
/// payment row: they measure it above their `IntrinsicHeight`, under which a `LayoutBuilder`
/// may not run.
class BoardCellWidth extends InheritedWidget {
  const BoardCellWidth({required this.width, required super.child, super.key});

  final double width;

  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BoardCellWidth>()?.width;

  @override
  bool updateShouldNotify(BoardCellWidth oldWidget) => oldWidget.width != width;
}

/// A label that wraps between words and never inside one (dashboard.md §8, QA34).
///
/// Flutter breaks a word that is wider than its line, which in a narrow card on a small phone
/// with large text turned «مدفوعة» into «مدفو» over «عة». When the longest word does not fit the
/// cell, less [inset] (the card's own padding and border), the label is set just small enough
/// for it to, and wraps from there as usual. Outside a [BoardCellWidth] it is a plain label.
class WordSafeLabel extends StatelessWidget {
  const WordSafeLabel(this.text, {required this.style, required this.inset, super.key});

  final String text;
  final TextStyle? style;

  /// How much of the cell's width the label does not get.
  final double inset;

  @override
  Widget build(BuildContext context) {
    var style = DefaultTextStyle.of(context).style.merge(this.style);
    final cell = BoardCellWidth.maybeOf(context);

    if (cell != null) {
      final room = cell - inset;
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      final widest = text
          .split(RegExp(r'\s+'))
          .map((word) {
            final painter = TextPainter(
              text: TextSpan(text: word, style: style),
              textDirection: direction,
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            final width = painter.width;
            painter.dispose();

            return width;
          })
          .fold<double>(0, math.max);

      if (room > 0 && widest > room) {
        // A hair under the exact fit, so rounding cannot leave the word a pixel too wide.
        style = style.copyWith(fontSize: (style.fontSize ?? 14) * room / widest * 0.97);
      }
    }

    return Text(text, textAlign: TextAlign.center, style: style);
  }
}

/// Rows of [columns] equal cells, with a short last row centred.
///
/// **Not a `GridView`.** A grid has no way to centre a lone last card, and it fixes every cell's
/// height from an aspect ratio, which cuts a label that wraps once the reader enlarges the
/// font. Here every cell of a row is as tall as the tallest one in it, and a last row of one or
/// two keeps the ordinary cell width and sits in the middle (dashboard.md §6, QA12, QA13).
class CenteredGrid extends StatelessWidget {
  const CenteredGrid({
    required this.columns,
    required this.children,
    this.spacing = 0,
    this.runSpacing = 0,
    super.key,
  }) : assert(columns > 0, 'a grid needs at least one column');

  final int columns;
  final double spacing;
  final double runSpacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final rows = <Widget>[];

        for (var start = 0; start < children.length; start += columns) {
          final end = (start + columns).clamp(0, children.length);
          final run = children.sublist(start, end);

          if (rows.isNotEmpty) rows.add(SizedBox(height: runSpacing));
          rows.add(
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, child) in run.indexed) ...[
                    if (index > 0) SizedBox(width: spacing),
                    SizedBox(
                      width: cell,
                      child: BoardCellWidth(width: cell, child: child),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(mainAxisSize: MainAxisSize.min, children: rows);
      },
    );
  }
}

/// The glyph on its tinted tile, as every card on the home boards draws it.
class ToneIconTile extends StatelessWidget {
  const ToneIconTile({required this.tone, this.size, super.key});

  final BoardTone tone;

  /// The tile's side. Defaults to the card size.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final side = size ?? 44.r;

    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tone.wash, borderRadius: BorderRadius.circular(side * 0.3)),
      child: Icon(tone.icon, size: side * 0.5, color: tone.color),
    );
  }
}

/// The round fold button at the end of a section header: down while folded, up while open.
///
/// Decoration only: the whole header takes the tap, and it carries the semantics.
class RoundChevron extends StatelessWidget {
  const RoundChevron({required this.expanded, super.key});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return ExcludeSemantics(
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: AnimatedRotation(
          turns: expanded ? 0.5 : 0,
          duration: const Duration(milliseconds: 200),
          child: Icon(LucideIcons.chevronDown, size: 20.r, color: scheme.primary),
        ),
      ),
    );
  }
}

/// A board heading: icon, title and the fold button, all one tap target.
class FoldHeader extends StatelessWidget {
  const FoldHeader({
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Semantics(
      button: true,
      expanded: expanded,
      label: title,
      excludeSemantics: true,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(16.r),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: atLeast(48.r, kBoardMinTouch)),
          child: Row(
            children: [
              Icon(icon, size: 24.r, color: scheme.primary),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              RoundChevron(expanded: expanded),
            ],
          ),
        ),
      ),
    );
  }
}

/// The surface every home board sits on: one border, no shadow, no gradient.
class BoardSurface extends StatelessWidget {
  const BoardSurface({required this.child, this.padding, this.radius, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: boardCardColor(context),
        borderRadius: BorderRadius.circular(radius ?? 24.r),
        border: Border.all(color: context.colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

/// The card fill: the raised surface at night, white by day.
Color boardCardColor(BuildContext context) {
  final scheme = context.colorScheme;

  return scheme.brightness == Brightness.dark
      ? scheme.surfaceContainerLow
      : scheme.surfaceContainerLowest;
}

/// The fill of a card *inside* a board: a step darker than the board at night, so the two
/// surfaces read apart; the page's own tint by day.
Color boardInsetColor(BuildContext context) {
  final scheme = context.colorScheme;

  return scheme.brightness == Brightness.dark ? scheme.surface : scheme.surfaceContainerLow;
}
