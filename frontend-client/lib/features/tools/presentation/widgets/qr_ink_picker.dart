import 'package:dayaa_client/core/widgets/app_color_picker.dart';
import 'package:dayaa_client/features/tools/presentation/widgets/ink_picker.dart';
import 'package:flutter/material.dart';

/// The QR ink picker: [InkPicker] without the «original» chip and the code field, with the
/// light-color warning.
class QrInkPicker extends StatelessWidget {
  const QrInkPicker({required this.selected, required this.onSelected, super.key});

  final Color selected;
  final ValueChanged<Color> onSelected;

  /// The shared picker's own keys, for tests only.
  static const Key saturationKey = AppColorPicker.saturationKey;
  static const Key hueKey = AppColorPicker.hueKey;

  @override
  Widget build(BuildContext context) {
    return InkPicker(
      selected: selected,
      label: 'لون الرمز',
      warnLowContrast: true,
      // Without [InkPicker.allowOriginal] a choice is never null.
      onSelected: (ink) => onSelected(ink!),
    );
  }
}
