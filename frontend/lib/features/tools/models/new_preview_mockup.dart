import 'package:freezed_annotation/freezed_annotation.dart';

part 'new_preview_mockup.freezed.dart';

/// What staff send when they add a preview mockup or change one.
///
/// **Every field is nullable and [toJson] leaves out the null ones**, because one type serves
/// both calls: creating fills everything in, while a partial update (the active switch) carries
/// only what changed. The photo travels separately, as a file.
///
/// `sort_order` is not here: the server puts a new item last, and reordering has its own call.
@freezed
abstract class NewPreviewMockup with _$NewPreviewMockup {
  const factory NewPreviewMockup({
    String? name,
    double? width,
    double? height,
    double? marginTop,
    double? marginBottom,
    double? marginStart,
    double? marginEnd,
    double? faceLeft,
    double? faceTop,
    double? faceRight,
    double? faceBottom,
    bool? isActive,
  }) = _NewPreviewMockup;

  const NewPreviewMockup._();

  /// The request body, snake_case, nulls left out.
  ///
  /// `is_active` goes as `1`/`0`: a multipart body has no booleans, and the same value is
  /// accepted by the server's `boolean` rule in a JSON body.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': ?name,
    'width_cm': ?width,
    'height_cm': ?height,
    'margin_top_cm': ?marginTop,
    'margin_bottom_cm': ?marginBottom,
    'margin_start_cm': ?marginStart,
    'margin_end_cm': ?marginEnd,
    'face_left': ?faceLeft,
    'face_top': ?faceTop,
    'face_right': ?faceRight,
    'face_bottom': ?faceBottom,
    if (isActive != null) 'is_active': isActive! ? 1 : 0,
  };
}
