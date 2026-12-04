// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'status_undo_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UndoQuestionOption _$UndoQuestionOptionFromJson(Map<String, dynamic> json) =>
    _UndoQuestionOption(
      value: json['value'] as String,
      label: json['label'] as String,
    );

Map<String, dynamic> _$UndoQuestionOptionToJson(_UndoQuestionOption instance) =>
    <String, dynamic>{'value': instance.value, 'label': instance.label};

_UndoQuestion _$UndoQuestionFromJson(Map<String, dynamic> json) =>
    _UndoQuestion(
      key: json['key'] as String,
      kind: $enumDecode(
        _$UndoQuestionKindEnumMap,
        json['kind'],
        unknownValue: UndoQuestionKind.unknown,
      ),
      label: json['label'] as String,
      hint: json['hint'] as String?,
      options:
          (json['options'] as List<dynamic>?)
              ?.map(
                (e) => UndoQuestionOption.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <UndoQuestionOption>[],
      unit: json['unit'] as String?,
      max: json['max'] as String?,
    );

Map<String, dynamic> _$UndoQuestionToJson(_UndoQuestion instance) =>
    <String, dynamic>{
      'key': instance.key,
      'kind': _$UndoQuestionKindEnumMap[instance.kind]!,
      'label': instance.label,
      'hint': instance.hint,
      'options': instance.options.map((e) => e.toJson()).toList(),
      'unit': instance.unit,
      'max': instance.max,
    };

const _$UndoQuestionKindEnumMap = {
  UndoQuestionKind.number: 'number',
  UndoQuestionKind.choice: 'choice',
  UndoQuestionKind.yesNo: 'yes_no',
  UndoQuestionKind.unknown: 'unknown',
};

_StatusUndoPlan _$StatusUndoPlanFromJson(
  Map<String, dynamic> json,
) => _StatusUndoPlan(
  from: json['from'] as String,
  fromLabel: json['from_label'] as String,
  to: json['to'] as String?,
  toLabel: json['to_label'] as String?,
  effects:
      (json['effects'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  warnings:
      (json['warnings'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  questions:
      (json['questions'] as List<dynamic>?)
          ?.map((e) => UndoQuestion.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <UndoQuestion>[],
  refusal: json['refusal'] as String?,
);

Map<String, dynamic> _$StatusUndoPlanToJson(_StatusUndoPlan instance) =>
    <String, dynamic>{
      'from': instance.from,
      'from_label': instance.fromLabel,
      'to': instance.to,
      'to_label': instance.toLabel,
      'effects': instance.effects,
      'warnings': instance.warnings,
      'questions': instance.questions.map((e) => e.toJson()).toList(),
      'refusal': instance.refusal,
    };
