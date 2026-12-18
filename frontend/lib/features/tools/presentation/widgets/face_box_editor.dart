import 'dart:ui' as ui;

import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/tools/models/bag_preview_painter.dart';
import 'package:dayaa/features/tools/models/design_placement.dart';
import 'package:dayaa/features/tools/models/face_box.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:flutter/material.dart';

/// Marks where the product's face sits inside its photo.
///
/// The photo is drawn letterboxed in a square, by the same rule the preview uses
/// ([BagPreviewPainter.imageRectIn]), so what is marked here is what the preview draws. Over it
/// is the face box: drag the body to move it, drag a corner to resize it. The box keeps the
/// product's proportions (see `face_box.dart`), and inside it the print area is drawn live from
/// the size and margins of [draft] with the preview's own guides.
///
/// **Pointer moves are turned into fractions of the drawn photo**, since that is what [face] is
/// in. A drag is applied to the box as it was when the finger went down, not step by step, so
/// pushing against an edge and coming back behaves as expected.
class FaceBoxEditor extends StatefulWidget {
  const FaceBoxEditor({
    super.key,
    required this.image,
    required this.face,
    required this.draft,
    required this.onChanged,
  });

  final ui.Image image;

  /// The box, as fractions of the photo.
  final Rect face;

  /// The size and margins the print area is drawn from.
  final PreviewMockup draft;

  final ValueChanged<Rect> onChanged;

  /// The touch target of a corner handle, in logical pixels.
  static const double handleSize = 44;

  @override
  State<FaceBoxEditor> createState() => _FaceBoxEditorState();
}

class _FaceBoxEditorState extends State<FaceBoxEditor> {
  Rect _start = Rect.zero;
  Offset _total = Offset.zero;

  Size get _imagePx => Size(widget.image.width.toDouble(), widget.image.height.toDouble());

  /// Null while the size is not a usable product: the ratio is undefined, only moving works.
  double? get _ratio => widget.draft.width > 0 && widget.draft.height > 0
      ? widget.draft.width / widget.draft.height
      : null;

  void _begin() {
    _start = widget.face;
    _total = Offset.zero;
  }

  void _update(DragUpdateDetails details, Rect imageRect, FaceCorner? corner) {
    _total += details.delta;
    final delta = Offset(_total.dx / imageRect.width, _total.dy / imageRect.height);

    if (corner == null) {
      widget.onChanged(moveFace(_start, delta));

      return;
    }

    if (_ratio case final ratio?) {
      widget.onChanged(dragCorner(_start, corner, delta, ratioCm: ratio, imagePx: _imagePx));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final imageRect = BagPreviewPainter.imageRectIn(size, widget.image);
          final face = _toPixels(widget.face, imageRect);

          Offset cornerPoint(FaceCorner corner) => switch (corner) {
            FaceCorner.topLeft => face.topLeft,
            FaceCorner.topRight => face.topRight,
            FaceCorner.bottomLeft => face.bottomLeft,
            FaceCorner.bottomRight => face.bottomRight,
          };

          const half = FaceBoxEditor.handleSize / 2;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _EditorPainter(
                    image: widget.image,
                    face: widget.face,
                    draft: widget.draft,
                    faceColor: scheme.primary,
                    marginColor: scheme.onSurface.withValues(alpha: .10),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: face,
                child: GestureDetector(
                  key: const Key('face-box-body'),
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) => _begin(),
                  onPanUpdate: (details) => _update(details, imageRect, null),
                ),
              ),
              for (final corner in FaceCorner.values)
                Positioned(
                  left: cornerPoint(corner).dx - half,
                  top: cornerPoint(corner).dy - half,
                  width: FaceBoxEditor.handleSize,
                  height: FaceBoxEditor.handleSize,
                  child: GestureDetector(
                    key: Key('face-box-${corner.name}'),
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (_) => _begin(),
                    onPanUpdate: (details) => _update(details, imageRect, corner),
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 2),
                        ),
                        child: const SizedBox.square(dimension: 16),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static Rect _toPixels(Rect fraction, Rect imageRect) => Rect.fromLTRB(
    imageRect.left + imageRect.width * fraction.left,
    imageRect.top + imageRect.height * fraction.top,
    imageRect.left + imageRect.width * fraction.right,
    imageRect.top + imageRect.height * fraction.bottom,
  );
}

class _EditorPainter extends CustomPainter {
  const _EditorPainter({
    required this.image,
    required this.face,
    required this.draft,
    required this.faceColor,
    required this.marginColor,
  });

  final ui.Image image;
  final Rect face;
  final PreviewMockup draft;
  final Color faceColor;
  final Color marginColor;

  @override
  void paint(Canvas canvas, Size size) {
    final imageRect = BagPreviewPainter.imageRectIn(size, image);
    final faceRect = Rect.fromLTRB(
      imageRect.left + imageRect.width * face.left,
      imageRect.top + imageRect.height * face.top,
      imageRect.left + imageRect.width * face.right,
      imageRect.top + imageRect.height * face.bottom,
    );

    canvas
      ..drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        imageRect,
        Paint()..filterQuality = FilterQuality.high,
      )
      ..drawRect(
        faceRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = faceColor,
      );

    // Margins bigger than the product cannot be drawn: the form says why under its fields.
    if (draft.width > 0 && draft.height > 0 && draft.isPrintable) {
      BagPreviewPainter.paintGuides(
        canvas,
        faceRect,
        DesignPlacement.printAreaIn(faceRect, draft),
        guideColor: faceColor,
        marginColor: marginColor,
      );
    }
  }

  @override
  bool shouldRepaint(_EditorPainter old) =>
      !identical(old.image, image) ||
      old.face != face ||
      old.draft != draft ||
      old.faceColor != faceColor;
}
