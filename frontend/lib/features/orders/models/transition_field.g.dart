// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transition_field.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransitionField _$TransitionFieldFromJson(Map<String, dynamic> json) =>
    _TransitionField(
      key: json['key'] as String,
      type: $enumDecode(
        _$TransitionFieldTypeEnumMap,
        json['type'],
        unknownValue: TransitionFieldType.unknown,
      ),
      label: json['label'] as String,
      isRequired: json['required'] as bool? ?? false,
      multiple: json['multiple'] as bool? ?? false,
      multiline: json['multiline'] as bool? ?? false,
      hint: json['hint'] as String?,
      min: json['min'] as num?,
      max: json['max'] as num?,
      whole: json['whole'] as bool? ?? false,
      options:
          (json['options'] as List<dynamic>?)
              ?.map(
                (e) =>
                    TransitionFieldOption.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <TransitionFieldOption>[],
      requiredIf: json['required_if'] == null
          ? null
          : TransitionFieldCondition.fromJson(
              json['required_if'] as Map<String, dynamic>,
            ),
      extensions:
          (json['extensions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      maxKilobytes: (json['max_kilobytes'] as num?)?.toInt(),
      requiredWith: json['required_with'] as String?,
      value: json['value'] as String?,
      valueLabel: json['value_label'] as String?,
      confirmWhen: json['confirm_when'] == null
          ? null
          : TransitionFieldThreshold.fromJson(
              json['confirm_when'] as Map<String, dynamic>,
            ),
      colors: json['colors'] == null
          ? const <PrintColor>[]
          : PrintColor.listFromJson(json['colors']),
      unit: json['unit'] as String?,
      locked: json['locked'] as bool? ?? false,
      lockReason: json['lock_reason'] as String?,
      follows: json['follows'] as String?,
      resetWith: json['reset_with'] as String?,
    );

Map<String, dynamic> _$TransitionFieldToJson(_TransitionField instance) =>
    <String, dynamic>{
      'key': instance.key,
      'type': _$TransitionFieldTypeEnumMap[instance.type]!,
      'label': instance.label,
      'required': instance.isRequired,
      'multiple': instance.multiple,
      'multiline': instance.multiline,
      'hint': instance.hint,
      'min': instance.min,
      'max': instance.max,
      'whole': instance.whole,
      'options': instance.options.map((e) => e.toJson()).toList(),
      'required_if': instance.requiredIf?.toJson(),
      'extensions': instance.extensions,
      'max_kilobytes': instance.maxKilobytes,
      'required_with': instance.requiredWith,
      'value': instance.value,
      'value_label': instance.valueLabel,
      'confirm_when': instance.confirmWhen?.toJson(),
      'colors': PrintColor.listToJson(instance.colors),
      'unit': instance.unit,
      'locked': instance.locked,
      'lock_reason': instance.lockReason,
      'follows': instance.follows,
      'reset_with': instance.resetWith,
    };

const _$TransitionFieldTypeEnumMap = {
  TransitionFieldType.text: 'text',
  TransitionFieldType.number: 'number',
  TransitionFieldType.customerDesigns: 'customer_designs',
  TransitionFieldType.notice: 'notice',
  TransitionFieldType.printColors: 'print_colors',
  TransitionFieldType.printColorsInput: 'print_colors_input',
  TransitionFieldType.shippingCompany: 'shipping_company',
  TransitionFieldType.warehouse: 'warehouse',
  TransitionFieldType.paymentMethod: 'payment_method',
  TransitionFieldType.file: 'file',
  TransitionFieldType.vendor: 'vendor',
  TransitionFieldType.treasuryAccount: 'treasury_account',
  TransitionFieldType.confirmation: 'confirmation',
  TransitionFieldType.destination: 'destination',
  TransitionFieldType.checkbox: 'checkbox',
  TransitionFieldType.unknown: 'unknown',
};

_TransitionFieldCondition _$TransitionFieldConditionFromJson(
  Map<String, dynamic> json,
) => _TransitionFieldCondition(
  key: json['key'] as String,
  value: json['value'] as String,
);

Map<String, dynamic> _$TransitionFieldConditionToJson(
  _TransitionFieldCondition instance,
) => <String, dynamic>{'key': instance.key, 'value': instance.value};

_TransitionFieldThreshold _$TransitionFieldThresholdFromJson(
  Map<String, dynamic> json,
) => _TransitionFieldThreshold(
  key: json['key'] as String,
  above: json['above'] as String,
);

Map<String, dynamic> _$TransitionFieldThresholdToJson(
  _TransitionFieldThreshold instance,
) => <String, dynamic>{'key': instance.key, 'above': instance.above};

_TransitionFieldOption _$TransitionFieldOptionFromJson(
  Map<String, dynamic> json,
) => _TransitionFieldOption(
  value: json['value'] as String,
  label: json['label'] as String,
);

Map<String, dynamic> _$TransitionFieldOptionToJson(
  _TransitionFieldOption instance,
) => <String, dynamic>{'value': instance.value, 'label': instance.label};
