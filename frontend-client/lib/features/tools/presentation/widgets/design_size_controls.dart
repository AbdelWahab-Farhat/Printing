import 'package:dayaa_client/core/utils/app_icons.dart';
import 'package:dayaa_client/core/utils/validators.dart';
import 'package:dayaa_client/core/widgets/app_button.dart';
import 'package:dayaa_client/core/widgets/app_text_field.dart';
import 'package:dayaa_client/features/tools/models/design_placement.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Size controls for the design on the product, in real centimetres.
///
/// Every change goes through [DesignPlacement.clampedFor] before [onChanged], so a size that
/// would push the design over the margin pulls it back instead.
class DesignSizeControls extends StatefulWidget {
  const DesignSizeControls({
    required this.placement,
    required this.designSize,
    required this.bag,
    required this.onChanged,
    super.key,
  });

  final DesignPlacement placement;
  final Size designSize;
  final PreviewMockup bag;
  final ValueChanged<DesignPlacement> onChanged;

  @override
  State<DesignSizeControls> createState() => _DesignSizeControlsState();
}

class _DesignSizeControlsState extends State<DesignSizeControls> {
  late final TextEditingController _width = TextEditingController(text: _widthText());
  final FocusNode _focus = FocusNode();

  /// The user typed in the field since it was last synced; only then does blur or submit apply it.
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(DesignSizeControls oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Live from the placement, except while the user has uncommitted typing in the field.
    if (!_edited) _syncField();
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _width.dispose();
    super.dispose();
  }

  String _widthText() => widget.placement.widthCm(widget.designSize, widget.bag).toStringAsFixed(1);

  void _syncField() => _width.text = _widthText();

  void _onFocusChanged() {
    if (!_focus.hasFocus && _edited) _apply(_width.text);
  }

  /// Applies a typed width; an unparseable one is ignored and the field shows the live value.
  void _apply(String input) {
    final cm = double.tryParse(Validators.toWesternDigits(input.trim()).replaceAll(',', '.'));

    if (!_edited) return;
    _edited = false;

    if (cm != null) {
      _emit(
        widget.placement.withScale(
          DesignPlacement.scaleForWidthCm(cm, widget.designSize, widget.bag),
        ),
      );
    }

    // A no-op apply (ignored or already at a limit) must not leave the typed text behind.
    _syncField();
  }

  void _emit(DesignPlacement next) {
    // Any other control wins over half-typed text.
    _edited = false;
    _syncField();

    final clamped = next.clampedFor(widget.bag, widget.designSize);

    // Submit and focus loss both apply the field; the second must not report a non-change.
    if (clamped == widget.placement) return;

    widget.onChanged(clamped);
  }

  static String _cm(double value) =>
      value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final placement = widget.placement;
    final bag = widget.bag;
    final height = placement.heightCm(widget.designSize, bag).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('حجم التصميم', style: Theme.of(context).textTheme.titleSmall),
        SizedBox(height: 8.h),
        Row(
          children: [
            IconButton(onPressed: () => _emit(placement.scaledBy(.9)), icon: Icon(AppIcons.remove)),
            Expanded(
              child: Slider(
                value: DesignPlacement.sliderOf(placement.scale).clamp(0, 1),
                onChanged: (value) =>
                    _emit(placement.withScale(DesignPlacement.scaleOfSlider(value))),
              ),
            ),
            IconButton(onPressed: () => _emit(placement.scaledBy(1.1)), icon: Icon(AppIcons.add)),
          ],
        ),
        Row(
          children: [
            SizedBox(
              width: 120.w,
              child: AppTextField(
                controller: _width,
                focusNode: _focus,
                label: 'العرض',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                textDirection: TextDirection.ltr,
                onChanged: (_) => _edited = true,
                onSubmitted: _apply,
              ),
            ),
            SizedBox(width: 8.w),
            const Text('سم'),
            SizedBox(width: 16.w),
            Text('الارتفاع $height سم'),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          '(من ${_cm(bag.printableWidth)} × ${_cm(bag.printableHeight)} سم متاحة)',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            AppButton(
              label: 'ملء المساحة',
              expands: false,
              variant: AppButtonVariant.tonal,
              onPressed: () => _emit(
                placement.withScale(DesignPlacement.fillScale(widget.designSize, bag)).centered(),
              ),
            ),
            AppButton(
              label: 'احتواء',
              expands: false,
              variant: AppButtonVariant.tonal,
              onPressed: () => _emit(placement.withScale(1).centered()),
            ),
            AppButton(
              label: 'توسيط',
              expands: false,
              variant: AppButtonVariant.tonal,
              onPressed: () => _emit(placement.centered()),
            ),
          ],
        ),
      ],
    );
  }
}
