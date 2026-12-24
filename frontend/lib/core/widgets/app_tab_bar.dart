import 'dart:math' as math;

import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The strip of tabs a shell tab hangs under the shell's app bar — الجهات and المخزون.
///
/// **One widget because the two are one shape.** They are both a shell tab split into sibling
/// lists, and they used to be drawn two different ways — a Material tab bar on one and a pill
/// switch on the other — so moving between them read as moving between two apps. Written once,
/// a change to one is a change to both.
///
/// Reads its controller from the nearest [DefaultTabController], as a bare [TabBar] does,
/// unless one is passed in [controller].
class AppTabBar extends StatelessWidget {
  const AppTabBar({required this.labels, this.controller, super.key});

  final List<String> labels;

  /// For a strip whose selection is kept somewhere else, such as the home board's layout.
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return TabBar(
      controller: controller,
      // Sized to the screen rather than scrolling: short words fit, and a bar that can be
      // scrolled hides the tab at its end from anybody who never drags it.
      isScrollable: false,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: scheme.outlineVariant.withValues(alpha: 0.5),
      // Four tabs on a phone leave a word like «الإلكترونية» no room beside the usual 16 a side,
      // and it would break in the middle.
      labelPadding: labels.length > 3 ? EdgeInsets.symmetric(horizontal: 4.w) : null,
      labelColor: scheme.primary,
      unselectedLabelColor: scheme.onSurfaceVariant,
      labelStyle: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
      unselectedLabelStyle: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      // Never under 44 logical pixels, which a scaled 44 is on a phone smaller than the design,
      // and taller with the reader's text size, so an enlarged label wraps onto a second line
      // instead of fading out at the tab's edge (dashboard.md §8, QA34).
      tabs: [
        for (final label in labels)
          Tab(
            height: math.max(44.h, 44) * MediaQuery.textScalerOf(context).scale(1).clamp(1, 2),
            child: Text(label, textAlign: TextAlign.center, maxLines: 2),
          ),
      ],
    );
  }
}
