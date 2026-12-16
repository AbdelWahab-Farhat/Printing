import 'dart:typed_data';

import 'package:dayaa_client/features/tools/models/ink_filter.dart';
import 'package:dayaa_client/features/tools/models/ink_mode.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// The one-ink recoloring: the matrix and the mode suggestion are pure, so they are checked on
/// plain numbers with no decoder or canvas.
///
/// Arrange - Act - Assert throughout.
void main() {
  const ink = Color(0xFFE4002B);

  /// What Flutter's `ColorFilter.matrix` does to one pixel: the 4x5 matrix times `[r,g,b,a,1]`,
  /// offsets in 0-255, results clamped.
  List<int> apply(List<double> m, int r, int g, int b, int a) {
    final input = [r, g, b, a, 1];

    return [
      for (var row = 0; row < 4; row++)
        [
          for (var col = 0; col < 5; col++) m[row * 5 + col] * input[col],
        ].reduce((x, y) => x + y).round().clamp(0, 255),
    ];
  }

  Uint8List rgba(List<List<int>> pixels) => Uint8List.fromList([for (final p in pixels) ...p]);

  group('inkMatrix', () {
    test('has 20 values', () {
      expect(inkMatrix(ink, InkMode.darkParts), hasLength(20));
      expect(inkMatrix(ink, InkMode.wholeShape), hasLength(20));
    });

    test('darkParts maps black to the ink', () {
      expect(apply(inkMatrix(ink, InkMode.darkParts), 0, 0, 0, 255), [228, 0, 43, 255]);
    });

    test('darkParts keeps white white', () {
      expect(apply(inkMatrix(ink, InkMode.darkParts), 255, 255, 255, 255), [255, 255, 255, 255]);
    });

    test('darkParts maps mid gray halfway between the ink and white', () {
      // 228 + 27 * 128/255, 0 + 255 * 128/255, 43 + 212 * 128/255
      expect(apply(inkMatrix(ink, InkMode.darkParts), 128, 128, 128, 255), [242, 128, 149, 255]);
    });

    test('darkParts keeps the alpha of a half transparent pixel', () {
      expect(apply(inkMatrix(ink, InkMode.darkParts), 0, 0, 0, 128), [228, 0, 43, 128]);
    });

    test('wholeShape turns white into the ink and keeps alpha', () {
      final matrix = inkMatrix(ink, InkMode.wholeShape);

      expect(apply(matrix, 255, 255, 255, 255), [228, 0, 43, 255]);
      expect(apply(matrix, 255, 255, 255, 100), [228, 0, 43, 100]);
    });
  });

  group('suggestInkMode', () {
    const clear = [0, 0, 0, 0];
    const white = [255, 255, 255, 255];
    const black = [0, 0, 0, 255];

    test('a white logo on transparency is wholeShape', () {
      final pixels = rgba([...List.filled(50, clear), ...List.filled(50, white)]);

      expect(suggestInkMode(pixels), InkMode.wholeShape);
    });

    test('a black logo on transparency is darkParts', () {
      final pixels = rgba([...List.filled(50, clear), ...List.filled(50, black)]);

      expect(suggestInkMode(pixels), InkMode.darkParts);
    });

    test('an opaque picture on white is darkParts', () {
      final pixels = rgba([...List.filled(80, white), ...List.filled(20, black)]);

      expect(suggestInkMode(pixels), InkMode.darkParts);
    });

    test('too little transparency stays darkParts', () {
      // 4% transparent, the rest white: under the 5% threshold.
      final pixels = rgba([...List.filled(4, clear), ...List.filled(96, white)]);

      expect(suggestInkMode(pixels), InkMode.darkParts);
    });

    test('no visible pixels → darkParts', () {
      expect(suggestInkMode(rgba(List.filled(100, clear))), InkMode.darkParts);
    });

    test('empty bytes → darkParts', () {
      expect(suggestInkMode(Uint8List(0)), InkMode.darkParts);
    });
  });
}
