import 'dart:async';

import 'package:dayaa_client/core/utils/app_icons.dart';
import 'package:dayaa_client/core/utils/context_extensions.dart';
import 'package:dayaa_client/core/utils/hex_color.dart';
import 'package:dayaa_client/core/widgets/app_button.dart';
import 'package:dayaa_client/core/widgets/app_color_picker.dart';
import 'package:dayaa_client/core/widgets/app_text_field.dart';
import 'package:dayaa_client/core/widgets/filter_option_chip.dart';
import 'package:dayaa_client/features/tools/models/qr_ink.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One ink to pick: quick colors in a single row, and the last disc opens any color.
///
/// Shared by the QR tool and the design preview, so the two look and behave the same. What
/// differs is switched on by the caller: [allowOriginal] adds a first «الألوان الأصلية» chip
/// (`selected == null`, the design as uploaded) and [showCodeField] a field to type or paste a
/// code into.
///
/// **The row does not wrap.** It was a `Wrap`, and the last color dropped to a line of its own on
/// a phone: one disc alone on a line reads as a layout bug, not a row of colors. It scrolls
/// sideways not because the colors do not fit (six and a picker fit in 430 logical pixels) but
/// because a 320-wide phone or a magnified system font must scroll rather than overflow.
class InkPicker extends StatefulWidget {
  const InkPicker({
    required this.selected,
    required this.onSelected,
    required this.label,
    this.allowOriginal = false,
    this.showCodeField = false,
    this.warnLowContrast = false,
    super.key,
  });

  /// The chosen ink; `null` is «الألوان الأصلية» and only occurs with [allowOriginal].
  final Color? selected;
  final ValueChanged<Color?> onSelected;
  final String label;
  final bool allowOriginal;
  final bool showCodeField;

  /// Whether the color sheet warns about an ink too light to scan on white — a QR concern.
  final bool warnLowContrast;

  /// The shared picker's own keys, for tests only.
  static const Key saturationKey = AppColorPicker.saturationKey;
  static const Key hueKey = AppColorPicker.hueKey;

  /// The code field, for tests on screens that hold other text fields too.
  static const Key codeFieldKey = Key('ink-code-field');

  @override
  State<InkPicker> createState() => _InkPickerState();
}

class _InkPickerState extends State<InkPicker> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// Whether the field has lost focus since it was last edited: the error waits for that.
  bool _showError = false;

  @override
  void initState() {
    super.initState();

    _focus.addListener(_onFocus);
    _syncCode();
  }

  @override
  void didUpdateWidget(InkPicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selected != widget.selected) _syncCode();
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _code.dispose();
    super.dispose();
  }

  /// Writes the chosen ink into the field, unless the field already names it — rewriting what
  /// is being typed would fight the person typing.
  void _syncCode() {
    final ink = widget.selected;
    if (ink == null) {
      _code.clear();
      _showError = false;

      return;
    }

    if (HexColor.parse(HexColor.normalize(_code.text)) == ink) return;

    _code.text = HexColor.of(ink);
    _showError = false;
  }

  void _onFocus() {
    if (_focus.hasFocus) return;

    setState(
      () => _showError = _code.text.trim().isNotEmpty && HexColor.normalize(_code.text) == null,
    );
  }

  void _type(String text) {
    final code = HexColor.normalize(text);
    final color = HexColor.parse(code);

    setState(() => _showError = false);
    if (color != null) widget.onSelected(color);
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    // An ink outside the quick list is shown on the picker's own disc, so the row never has no
    // mark of what is chosen now.
    final isCustom = selected != null && !QrInk.palette.contains(selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (selected != null) _InkCode(ink: selected),
          ],
        ),
        SizedBox(height: 6.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (widget.allowOriginal) ...[
                FilterOptionChip(
                  label: 'الألوان الأصلية',
                  isSelected: selected == null,
                  onTap: () => widget.onSelected(null),
                ),
                SizedBox(width: 12.w),
              ],
              for (final ink in QrInk.palette) ...[
                _Swatch(ink: ink, isSelected: ink == selected, onTap: () => widget.onSelected(ink)),
                SizedBox(width: 12.w),
              ],
              _CustomSwatch(
                ink: isCustom ? selected : null,
                onTap: () async {
                  final picked = await showInkSheet(
                    context,
                    initial: selected ?? QrInk.black,
                    warnLowContrast: widget.warnLowContrast,
                  );
                  if (picked != null) widget.onSelected(picked);
                },
              ),
            ],
          ),
        ),
        if (widget.showCodeField) ...[
          SizedBox(height: 12.h),
          AppTextField(
            key: InkPicker.codeFieldKey,
            controller: _code,
            focusNode: _focus,
            hint: '#E4002B',
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[#0-9a-fA-F\s]')),
              LengthLimitingTextInputFormatter(9),
            ],
            errorText: _showError ? 'كود اللون غير صحيح — مثال: ‎#E4002B' : null,
            onChanged: _type,
          ),
        ],
      ],
    );
  }
}

/// The applied ink's code, copied on a tap.
///
/// The code is what travels on: the same ink typed into the bag design, or sent to the press.
/// Read off this line, it never has to be guessed from a swatch.
class _InkCode extends StatelessWidget {
  const _InkCode({required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context) {
    final code = HexColor.of(ink);

    return InkWell(
      onTap: () {
        unawaited(Clipboard.setData(ClipboardData(text: code)));
        context.showSuccess('تم نسخ كود اللون');
      },
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              // A code reads left to right even inside this RTL row.
              textDirection: TextDirection.ltr,
              style: context.textTheme.bodyMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            SizedBox(width: 6.w),
            Icon(AppIcons.copy, size: 14.sp, color: context.colorScheme.outline),
          ],
        ),
      ),
    );
  }
}

/// One color, and the mark that it is the chosen one.
///
/// The mark is a ring around the disc, not a bigger disc: the item's size never changes, so the
/// whole row does not shift on every choice (§7, motion).
class _Swatch extends StatelessWidget {
  const _Swatch({required this.ink, required this.isSelected, required this.onTap});

  final Color ink;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ink,
          border: Border.all(
            color: isSelected ? context.colorScheme.primary : context.colorScheme.outlineVariant,
            width: isSelected ? 3.w : 1.w,
          ),
        ),
      ),
    );
  }
}

/// The last item of the row: opens any color.
///
/// It carries the spectrum arc while the chosen ink is one of the quick list — saying «the rest
/// are picked from here» — and the ink itself when chosen, so it marks what is applied now.
class _CustomSwatch extends StatelessWidget {
  const _CustomSwatch({required this.ink, required this.onTap});

  /// The chosen ink when it is outside the quick list, else `null`.
  final Color? ink;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ink,
          gradient: ink != null ? null : const SweepGradient(colors: _wheel),
          border: Border.all(
            color: ink != null ? scheme.primary : scheme.outlineVariant,
            width: ink != null ? 3.w : 1.w,
          ),
        ),
        child: ink != null
            ? null
            : Center(
                child: Container(
                  width: 18.w,
                  height: 18.w,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.surface),
                ),
              ),
      ),
    );
  }

  /// The full hue cycle. Its last color is the first again, or a hard edge shows where the arc
  /// ends meet.
  static const List<Color> _wheel = [
    Color(0xFFFF0000),
    Color(0xFFFFFF00),
    Color(0xFF00FF00),
    Color(0xFF00FFFF),
    Color(0xFF0000FF),
    Color(0xFFFF00FF),
    Color(0xFFFF0000),
  ];
}

/// Opens the color picker and returns what was chosen, or `null` if closed without a choice.
Future<Color?> showInkSheet(
  BuildContext context, {
  required Color initial,
  bool warnLowContrast = false,
}) {
  return showModalBottomSheet<Color>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colorScheme.surface,
    builder: (_) => _InkSheet(initial: initial, warnLowContrast: warnLowContrast),
  );
}

/// The sheet: the shared [AppColorPicker], a «كود اللون» field under it, then «اختيار هذا اللون».
///
/// **The picker and the field drive each other.** A drag writes the code; a full code typed or
/// pasted moves the picker. A half-typed code moves nothing and stays as typed until it is
/// complete — rewriting it under the cursor would fight the person typing.
///
/// [_color] and [_hsv] are kept apart on purpose. [_color] is what the sheet returns: exactly
/// the typed code, so `#1E3A8A` comes back as the quick swatch it is rather than an HSV round
/// trip of it. [_hsv] is only where the picker's cursors sit — grey has no hue, and deriving it
/// from the colour would snap the hue bar to red whenever someone dragged down to grey.
class _InkSheet extends StatefulWidget {
  const _InkSheet({required this.initial, required this.warnLowContrast});

  final Color initial;
  final bool warnLowContrast;

  @override
  State<_InkSheet> createState() => _InkSheetState();
}

class _InkSheetState extends State<_InkSheet> {
  late Color _color = widget.initial;
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  late final TextEditingController _code = TextEditingController(text: HexColor.of(widget.initial));

  /// Whether the field holds a full code. When it does not, there is nothing to choose.
  bool get _codeIsValid => HexColor.normalize(_code.text) != null;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _pick(HSVColor hsv) {
    setState(() {
      _hsv = hsv;
      _color = hsv.toColor();
      _code.text = HexColor.of(_color);
    });
  }

  void _type(String text) {
    setState(() {
      final color = HexColor.parse(HexColor.normalize(text));
      if (color == null) return;

      _color = color;
      _hsv = HSVColor.fromColor(color);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return SafeArea(
      child: Padding(
        // The field opens the keyboard; the sheet climbs above it so the field and the button
        // stay in sight.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'لون مخصّص',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 16.h),
              AppColorPicker(color: _hsv, areaHeight: 200.h, onChanged: _pick),
              SizedBox(height: 20.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _code,
                      label: 'كود اللون',
                      hint: '#E4002B',
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
                        LengthLimitingTextInputFormatter(7),
                      ],
                      errorText: _codeIsValid ? null : 'بصيغة ‎#RRGGBB',
                      onChanged: _type,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // What will be chosen, beside the code that names it.
                  Container(
                    width: 52.w,
                    height: 52.w,
                    decoration: BoxDecoration(
                      color: _color,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                  ),
                ],
              ),
              if (widget.warnLowContrast && _codeIsValid && QrInk.isLowContrast(_color)) ...[
                SizedBox(height: 10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.error, size: 18.sp, color: scheme.error),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'لون فاتح — قد لا يقرأه الماسح على خلفية بيضاء',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 20.h),
              AppButton(
                label: 'اختيار هذا اللون',
                onPressed: _codeIsValid ? () => Navigator.of(context).pop(_color) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
