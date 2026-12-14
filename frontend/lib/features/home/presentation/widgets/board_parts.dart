import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                    SizedBox(width: cell, child: child),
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
          constraints: BoxConstraints(minHeight: 48.r),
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
