import 'dart:math' as math;

import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How far along a bundle is, before a word is read: a segment for each order that counts, filled
/// for each ready one, in the colour of the bundle's state.
///
/// The icon in the middle turns into a tick once nothing is left to make. The words beside the
/// ring carry the same answer, so it says nothing of its own to a screen reader.
class BundleReadinessRing extends StatelessWidget {
  const BundleReadinessRing({required this.readiness, super.key});

  /// Null from a server older than the field: a plain grey ring.
  final BundleReadiness? readiness;

  @override
  Widget build(BuildContext context) {
    final state = readiness?.state;
    final tone = bundleTone(state, context.colorScheme);
    final isMade = state == BundleState.ready || state == BundleState.delivered;

    return SizedBox.square(
      dimension: 46.w,
      child: CustomPaint(
        painter: BundleRingPainter(
          segments: readiness?.activeCount ?? 0,
          filled: readiness?.readyCount ?? 0,
          color: tone.text,
          track: tone.fill,
        ),
        child: Icon(isMade ? AppIcons.sentMark : AppIcons.bundle, size: 18.w, color: tone.text),
      ),
    );
  }
}

/// Draws the ring of [BundleReadinessRing], from the top and clockwise.
class BundleRingPainter extends CustomPainter {
  const BundleRingPainter({
    required this.segments,
    required this.filled,
    required this.color,
    required this.track,
  });

  final int segments;
  final int filled;
  final Color color;
  final Color track;

  /// Beyond this the gaps would take more of the ring than the segments do.
  static const int _maxSegments = 12;

  /// The space between two segments, in radians.
  static const double _gap = 0.25;

  static const double _top = -math.pi / 2;
  static const double _fullTurn = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.076;
    final bounds = (Offset.zero & size).deflate(stroke / 2 + size.shortestSide * 0.03);
    final done = filled.clamp(0, math.max(segments, 0));

    void arc(double start, double sweep, Color color) => canvas.drawArc(
      bounds,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color,
    );

    if (segments < 1 || segments > _maxSegments) {
      arc(_top, _fullTurn, track);
      if (done > 0) arc(_top, _fullTurn * done / segments, color);

      return;
    }

    final gap = segments == 1 ? 0.0 : _gap;
    final step = _fullTurn / segments;
    for (var i = 0; i < segments; i++) {
      arc(_top + step * i + gap / 2, step - gap, i < done ? color : track);
    }
  }

  @override
  bool shouldRepaint(BundleRingPainter old) =>
      old.segments != segments || old.filled != filled || old.color != color || old.track != track;
}
