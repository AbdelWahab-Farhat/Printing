import 'dart:math' as math;
import 'dart:ui';

/// The four corners of the face box a handle can drag.
enum FaceCorner { topLeft, topRight, bottomLeft, bottomRight }

/// The smallest width (a fraction of the image) a dragged box can shrink to.
const double minFaceWidth = 0.05;

/// How tall the box is per unit of width, in image fractions.
///
/// The locked ratio is `width_cm : height_cm` **in image pixels**:
/// `face.width * W / (face.height * H) == ratioCm`, so `height = width * W / (ratioCm * H)`.
double _heightPerWidth(double ratioCm, Size imagePx) => imagePx.width / (ratioCm * imagePx.height);

/// [rect] with every edge held inside the image, so rounding can never leave one an ulp out.
Rect _inside(Rect rect) => Rect.fromLTRB(
  rect.left.clamp(0.0, 1.0),
  rect.top.clamp(0.0, 1.0),
  rect.right.clamp(0.0, 1.0),
  rect.bottom.clamp(0.0, 1.0),
);

/// A centered box with the product's ratio whose bigger side covers 60% of the image.
Rect initialFace({required double ratioCm, required Size imagePx}) {
  const cover = 0.6;
  final k = _heightPerWidth(ratioCm, imagePx);

  final width = k <= 1 ? cover : cover / k;
  final height = width * k;

  return _inside(Rect.fromCenter(center: const Offset(.5, .5), width: width, height: height));
}

/// The same center and width with the height of the new ratio; shrunk about the center, ratio
/// kept, when that would leave the image.
Rect refitFace(Rect face, {required double ratioCm, required Size imagePx}) {
  final k = _heightPerWidth(ratioCm, imagePx);
  final center = face.center;
  final halfWidth = face.width / 2;
  final halfHeight = face.width * k / 2;

  final fit = math.min(
    1.0,
    math.min(
      math.min(center.dx, 1 - center.dx) / halfWidth,
      math.min(center.dy, 1 - center.dy) / halfHeight,
    ),
  );

  return _inside(
    Rect.fromCenter(center: center, width: face.width * fit, height: face.width * k * fit),
  );
}

/// [face] moved by [delta], held inside the image.
Rect moveFace(Rect face, Offset delta) {
  final dx = delta.dx.clamp(-face.left, 1 - face.right);
  final dy = delta.dy.clamp(-face.top, 1 - face.bottom);

  return _inside(face.shift(Offset(dx, dy)));
}

/// [face] resized by dragging [corner] by [delta]: the opposite corner stays, the ratio stays.
///
/// The width follows whichever pointer move is bigger: the one asked for by the horizontal move
/// or the one the vertical move implies through the ratio. The result is held inside the image
/// and no narrower than [minFaceWidth].
Rect dragCorner(
  Rect face,
  FaceCorner corner,
  Offset delta, {
  required double ratioCm,
  required Size imagePx,
}) {
  final k = _heightPerWidth(ratioCm, imagePx);

  final isRight = corner == FaceCorner.topRight || corner == FaceCorner.bottomRight;
  final isBottom = corner == FaceCorner.bottomLeft || corner == FaceCorner.bottomRight;

  final widthFromX = face.width + (isRight ? delta.dx : -delta.dx);
  final widthFromY = (face.height + (isBottom ? delta.dy : -delta.dy)) / k;

  var width = (widthFromX - face.width).abs() >= (widthFromY - face.width).abs()
      ? widthFromX
      : widthFromY;

  final anchor = Offset(isRight ? face.left : face.right, isBottom ? face.top : face.bottom);

  // Room between the fixed corner and the image edge the dragged corner heads for.
  final roomX = isRight ? 1 - anchor.dx : anchor.dx;
  final roomY = isBottom ? 1 - anchor.dy : anchor.dy;
  final maxWidth = math.min(roomX, roomY / k);

  if (maxWidth <= 0) return face;

  width = math.min(math.max(width, minFaceWidth), maxWidth);
  final height = width * k;

  return _inside(
    Rect.fromLTRB(
      isRight ? anchor.dx : anchor.dx - width,
      isBottom ? anchor.dy : anchor.dy - height,
      isRight ? anchor.dx + width : anchor.dx,
      isBottom ? anchor.dy + height : anchor.dy,
    ),
  );
}
