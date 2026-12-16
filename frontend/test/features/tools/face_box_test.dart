import 'dart:math' as math;
import 'dart:ui';

import 'package:dayaa/features/tools/models/face_box.dart';
import 'package:flutter_test/flutter_test.dart';

/// The face box keeps the product's real proportions in image pixels.
///
/// Arrange - Act - Assert throughout.
void main() {
  const square = Size(1200, 1200);
  const ratio = 35 / 45;

  double invariant(Rect face, Size px) => face.width * px.width / (face.height * px.height);

  void expectInside(Rect face) {
    expect(face.left, greaterThanOrEqualTo(0));
    expect(face.top, greaterThanOrEqualTo(0));
    expect(face.right, lessThanOrEqualTo(1));
    expect(face.bottom, lessThanOrEqualTo(1));
  }

  group('initialFace', () {
    test('is centered, 60% on the bigger side, with the ratio', () {
      // Act
      final face = initialFace(ratioCm: ratio, imagePx: square);

      // Assert
      expect(face.height, closeTo(0.6, 1e-9));
      expect(face.center.dx, closeTo(.5, 1e-9));
      expect(face.center.dy, closeTo(.5, 1e-9));
      expect(invariant(face, square), closeTo(ratio, 1e-6));
    });

    test('a wide product is 60% wide', () {
      // Act
      final face = initialFace(ratioCm: 2, imagePx: square);

      // Assert
      expect(face.width, closeTo(0.6, 1e-9));
      expect(invariant(face, square), closeTo(2, 1e-6));
    });

    test('a non-square photo still holds the invariant', () {
      // Arrange
      const wide = Size(1600, 900);

      // Act
      final face = initialFace(ratioCm: ratio, imagePx: wide);

      // Assert
      expect(invariant(face, wide), closeTo(ratio, 1e-6));
      expectInside(face);
    });
  });

  group('refitFace', () {
    test('keeps center and width and takes the new ratio', () {
      // Arrange
      const face = Rect.fromLTRB(.3, .3, .5, .5);

      // Act
      final refit = refitFace(face, ratioCm: 1, imagePx: square);

      // Assert
      expect(refit.center.dx, closeTo(face.center.dx, 1e-9));
      expect(refit.center.dy, closeTo(face.center.dy, 1e-9));
      expect(refit.width, closeTo(face.width, 1e-9));
      expect(invariant(refit, square), closeTo(1, 1e-6));
    });

    test('shrinks about the center when the new height would leave the image', () {
      // Arrange
      const face = Rect.fromLTRB(.1, .4, .5, .6);

      // Act
      final refit = refitFace(face, ratioCm: .5, imagePx: square);

      // Assert
      expectInside(refit);
      expect(refit.center.dx, closeTo(face.center.dx, 1e-9));
      expect(refit.center.dy, closeTo(face.center.dy, 1e-9));
      expect(refit.width, lessThan(face.width));
      expect(invariant(refit, square), closeTo(.5, 1e-6));
    });
  });

  group('moveFace', () {
    test('translates inside the image', () {
      // Act
      final moved = moveFace(const Rect.fromLTRB(.2, .2, .4, .4), const Offset(.1, -.05));

      // Assert
      expect(moved.left, closeTo(.3, 1e-9));
      expect(moved.top, closeTo(.15, 1e-9));
      expect(moved.width, closeTo(.2, 1e-9));
    });

    test('cannot leave [0,1]', () {
      // Act
      final moved = moveFace(const Rect.fromLTRB(.2, .2, .4, .4), const Offset(5, -5));

      // Assert
      expect(moved.right, closeTo(1, 1e-9));
      expect(moved.top, closeTo(0, 1e-9));
      expect(moved.width, closeTo(.2, 1e-9));
    });
  });

  test('hundreds of corner drags stay exactly inside the image and keep the ratio', () {
    // Arrange: tall products on a wide photo make the height the limit.
    final random = math.Random(7);
    const px = Size(1600, 900);
    const tall = 20 / 45;

    var face = initialFace(ratioCm: tall, imagePx: px);

    // Act & Assert
    for (var i = 0; i < 600; i++) {
      final corner = FaceCorner.values[random.nextInt(4)];
      final delta = Offset(random.nextDouble() * 2 - 1, random.nextDouble() * 2 - 1);

      face = dragCorner(face, corner, delta, ratioCm: tall, imagePx: px);
      expectInside(face);

      if (face.width > 0) expect(invariant(face, px), closeTo(tall, 1e-6));
      if (i % 5 == 0) {
        face = moveFace(face, Offset(random.nextDouble() - .5, random.nextDouble() - .5));
      }
      expectInside(face);
    }
  });

  group('dragCorner', () {
    final start = initialFace(ratioCm: ratio, imagePx: square).shift(const Offset(-.1, -.1));

    test('bottom right keeps the top left fixed and the ratio', () {
      // Act
      final face = dragCorner(
        start,
        FaceCorner.bottomRight,
        const Offset(.1, .1),
        ratioCm: ratio,
        imagePx: square,
      );

      // Assert
      expect(face.left, closeTo(start.left, 1e-9));
      expect(face.top, closeTo(start.top, 1e-9));
      expect(face.width, greaterThan(start.width));
      expect(invariant(face, square), closeTo(ratio, 1e-6));
    });

    test('top left keeps the bottom right fixed', () {
      // Act
      final face = dragCorner(
        start,
        FaceCorner.topLeft,
        const Offset(-.05, -.02),
        ratioCm: ratio,
        imagePx: square,
      );

      // Assert
      expect(face.right, closeTo(start.right, 1e-9));
      expect(face.bottom, closeTo(start.bottom, 1e-9));
      expect(invariant(face, square), closeTo(ratio, 1e-6));
    });

    test('the larger pointer move leads: a big vertical move sets the size', () {
      // Act
      final face = dragCorner(
        start,
        FaceCorner.bottomRight,
        const Offset(0, .1),
        ratioCm: ratio,
        imagePx: square,
      );

      // Assert
      expect(face.height, closeTo(start.height + .1, 1e-9));
      expect(invariant(face, square), closeTo(ratio, 1e-6));
    });

    test('dragging past the edge clamps inside the image and keeps the ratio', () {
      // Act
      final face = dragCorner(
        start,
        FaceCorner.bottomRight,
        const Offset(5, 5),
        ratioCm: ratio,
        imagePx: square,
      );

      // Assert
      expectInside(face);
      expect(face.left, closeTo(start.left, 1e-9));
      expect(face.top, closeTo(start.top, 1e-9));
      expect(face.right > .999 || face.bottom > .999, isTrue);
      expect(invariant(face, square), closeTo(ratio, 1e-6));
    });

    test('never narrower than 0.05', () {
      // Act
      final face = dragCorner(
        start,
        FaceCorner.bottomRight,
        const Offset(-5, -5),
        ratioCm: ratio,
        imagePx: square,
      );

      // Assert
      expect(face.width, closeTo(minFaceWidth, 1e-9));
      expect(face.left, closeTo(start.left, 1e-9));
      expect(invariant(face, square), closeTo(ratio, 1e-6));
    });
  });
}
