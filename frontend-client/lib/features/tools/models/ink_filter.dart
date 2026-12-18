import 'dart:typed_data';

import 'package:dayaa_client/features/tools/models/ink_mode.dart';
import 'package:flutter/painting.dart' show Color;

/// Rec. 709 luminance weights, the same ones the ink mode suggestion uses.
const double _wr = 0.2126;
const double _wg = 0.7152;
const double _wb = 0.0722;

/// The 4x5 color matrix (20 values, offsets in 0-255) that recolors a design in [ink].
///
/// [InkMode.darkParts]: `out_c = ink_c + (255 - ink_c) * L` with `L` the pixel's luminance in
/// 0-1, so black becomes the ink and white stays white. The channel multipliers carry the `/ 255`
/// that turns the 0-255 channels into `L`; without it any pixel lighter than black overflows to
/// white, which vanishes on the bag's multiply blend. [InkMode.wholeShape]: every pixel becomes the
/// ink. The alpha row is the identity in both, so the design's own transparency is kept.
List<double> inkMatrix(Color ink, InkMode mode) {
  final argb = ink.toARGB32();
  final channels = [(argb >> 16) & 0xFF, (argb >> 8) & 0xFF, argb & 0xFF];

  return [
    for (final c in channels)
      ...switch (mode) {
        InkMode.darkParts => [
          (255 - c) / 255 * _wr,
          (255 - c) / 255 * _wg,
          (255 - c) / 255 * _wb,
          0,
          c.toDouble(),
        ],
        InkMode.wholeShape => [0, 0, 0, 0, c.toDouble()],
      },
    0, 0, 0, 1, 0, //
  ];
}

/// The mode a freshly loaded design most likely wants, from its raw RGBA bytes.
///
/// [InkMode.wholeShape] iff at least 5% of the pixels are transparent (alpha < 128) **and** the
/// visible pixels (alpha >= 128) are light on average (luminance above 0.75): a white logo on
/// transparency, made for a dark bag. Anything else, including a design with no visible pixel at
/// all, is [InkMode.darkParts].
InkMode suggestInkMode(Uint8List rgba) {
  final total = rgba.length ~/ 4;
  if (total == 0) return InkMode.darkParts;

  var transparent = 0;
  var visible = 0;
  var luminance = 0.0;

  for (var i = 0; i < total * 4; i += 4) {
    if (rgba[i + 3] < 128) {
      transparent++;
      continue;
    }

    visible++;
    luminance += (_wr * rgba[i] + _wg * rgba[i + 1] + _wb * rgba[i + 2]) / 255;
  }

  if (visible == 0) return InkMode.darkParts;

  final isLight = luminance / visible > 0.75;

  return transparent / total >= 0.05 && isLight ? InkMode.wholeShape : InkMode.darkParts;
}
