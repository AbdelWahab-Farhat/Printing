import 'dart:ui' show Rect;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'preview_mockup.freezed.dart';
part 'preview_mockup.g.dart';

Object? _face(Map<dynamic, dynamic> json, String key) =>
    (json['face'] as Map<dynamic, dynamic>?)?[key];

/// A product the design preview can draw a design on: its photo, its real size, its margins and
/// where its face sits inside the photo.
///
/// Served by the server (`GET /preview-mockups`), so the list can change without a new build.
///
/// ## Why the six numbers are not enough on their own
///
/// The printable area is the size minus the margins (35 - 2 - 2 = 31 cm). But the product here
/// is a **photograph**, not a drawn rectangle: it fills part of the frame, with a shadow and a
/// background around it. So we first need to know where the product's face sits inside the
/// image — [face] — and the margins are then cut from that face by their ratio.
@freezed
abstract class PreviewMockup with _$PreviewMockup {
  const factory PreviewMockup({
    required int id,
    required String name,
    @JsonKey(name: 'image_url') required String imageUrl,

    /// Whole product width and height in centimetres.
    @JsonKey(name: 'width_cm') required double width,
    @JsonKey(name: 'height_cm') required double height,

    /// What is not printed, in centimetres, per side.
    ///
    /// `start`/`end` and not `left`/`right`: the app reads right to left, and the spec sheet's
    /// "right" is the start of the product, not its left on screen.
    @JsonKey(name: 'margin_top_cm') required double marginTop,
    @JsonKey(name: 'margin_bottom_cm') required double marginBottom,
    @JsonKey(name: 'margin_start_cm') required double marginStart,
    @JsonKey(name: 'margin_end_cm') required double marginEnd,

    /// The product's face inside the image, as fractions of the image width and height. The API
    /// nests the four numbers under `face`.
    @JsonKey(name: 'face_left', readValue: _faceLeft) required double faceLeft,
    @JsonKey(name: 'face_top', readValue: _faceTop) required double faceTop,
    @JsonKey(name: 'face_right', readValue: _faceRight) required double faceRight,
    @JsonKey(name: 'face_bottom', readValue: _faceBottom) required double faceBottom,
    @JsonKey(name: 'image_width') int? imageWidth,
    @JsonKey(name: 'image_height') int? imageHeight,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _PreviewMockup;

  const PreviewMockup._();

  factory PreviewMockup.fromJson(Map<String, dynamic> json) => _$PreviewMockupFromJson(json);

  /// Where the product's face sits inside the image, as fractions of the image.
  Rect get face => Rect.fromLTRB(faceLeft, faceTop, faceRight, faceBottom);

  /// Printable width in centimetres: 35 - 2 - 2 = 31.
  double get printableWidth => width - marginStart - marginEnd;

  double get printableHeight => height - marginTop - marginBottom;

  /// Whether the numbers describe a product that can be printed on at all.
  ///
  /// Margins bigger than the product give a negative area, which cannot be drawn or clipped.
  bool get isPrintable => printableWidth > 0 && printableHeight > 0;
}

Object? _faceLeft(Map<dynamic, dynamic> json, String _) => _face(json, 'left');
Object? _faceTop(Map<dynamic, dynamic> json, String _) => _face(json, 'top');
Object? _faceRight(Map<dynamic, dynamic> json, String _) => _face(json, 'right');
Object? _faceBottom(Map<dynamic, dynamic> json, String _) => _face(json, 'bottom');
