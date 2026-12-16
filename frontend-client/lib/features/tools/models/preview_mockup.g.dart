// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preview_mockup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PreviewMockup _$PreviewMockupFromJson(Map<String, dynamic> json) =>
    _PreviewMockup(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      imageUrl: json['image_url'] as String,
      width: (json['width_cm'] as num).toDouble(),
      height: (json['height_cm'] as num).toDouble(),
      marginTop: (json['margin_top_cm'] as num).toDouble(),
      marginBottom: (json['margin_bottom_cm'] as num).toDouble(),
      marginStart: (json['margin_start_cm'] as num).toDouble(),
      marginEnd: (json['margin_end_cm'] as num).toDouble(),
      faceLeft: (_faceLeft(json, 'face_left') as num).toDouble(),
      faceTop: (_faceTop(json, 'face_top') as num).toDouble(),
      faceRight: (_faceRight(json, 'face_right') as num).toDouble(),
      faceBottom: (_faceBottom(json, 'face_bottom') as num).toDouble(),
      imageWidth: (json['image_width'] as num?)?.toInt(),
      imageHeight: (json['image_height'] as num?)?.toInt(),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$PreviewMockupToJson(_PreviewMockup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'image_url': instance.imageUrl,
      'width_cm': instance.width,
      'height_cm': instance.height,
      'margin_top_cm': instance.marginTop,
      'margin_bottom_cm': instance.marginBottom,
      'margin_start_cm': instance.marginStart,
      'margin_end_cm': instance.marginEnd,
      'face_left': instance.faceLeft,
      'face_top': instance.faceTop,
      'face_right': instance.faceRight,
      'face_bottom': instance.faceBottom,
      'image_width': instance.imageWidth,
      'image_height': instance.imageHeight,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };
