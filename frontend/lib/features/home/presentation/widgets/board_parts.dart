import 'dart:math' as math;

import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The smallest tap target the board draws, in logical pixels.
///
/// The app scales every size from a 430-wide design, so on a smaller phone a scaled «44» shrinks
/// under it; a target is never smaller than this, whatever the phone.
const double kBoardMinTouch = 44;

/// The smallest status label the board draws, for the same reason.
const double kBoardMinLabel = 13;

/// [scaled], but never under [floor].
double atLeast(double scaled, double floor) => math.max(scaled, floor);

/// The corner of every card on the home boards: the one the status, payment and summary cards
/// have always had.
double get boardRadius => 18.r;

/// The app's own card: white, a faint border and a soft shadow — the shape «حالات الطلبات» and
/// «حالات الدفع» were drawn with before the sections, so the boards still read as this app.
///
/// [inset] is for a card drawn *inside* another one: the page's tint instead of white, and no
/// shadow, so the two surfaces read apart without a second shadow stacked on the first.
BoxDecoration boardCardDecoration(BuildContext context, {bool inset = false}) {
  final scheme = context.colorScheme;

  return BoxDecoration(
    color: inset ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
    borderRadius: BorderRadius.circular(boardRadius),
    border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
    boxShadow: inset
        ? null
        : [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
  );
}

/// A board's heading — «حالات الطلبات», «حالات الدفع», «تحتاج إلى متابعة» — in the weight and
/// size the home screen has always used for them.
class BoardTitle extends StatelessWidget {
  const BoardTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 4.w),
      child: Text(
        text,
        style: context.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: context.colorScheme.onSurface,
        ),
      ),
    );
  }
}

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

/// A label that wraps between words and never inside one.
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
/// two keeps the ordinary cell width and sits in the middle.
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

/// The glyph on its tinted tile, as every status and queue on the home boards draws it.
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

/// A section heading that folds: the section's icon, its name, and the round fold button at the
/// end, all one tap target.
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
        borderRadius: BorderRadius.circular(12.r),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: atLeast(44.h, kBoardMinTouch)),
          child: Row(
            children: [
              Icon(icon, size: 22.sp, color: scheme.primary),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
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
