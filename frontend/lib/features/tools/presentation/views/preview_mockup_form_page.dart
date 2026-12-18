import 'dart:async';
import 'dart:ui' as ui;

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/attachment_sheet.dart';
import 'package:dayaa/core/widgets/web_frame.dart';
import 'package:dayaa/features/tools/models/face_box.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/save_preview_mockup_cubit.dart';
import 'package:dayaa/features/tools/presentation/widgets/face_box_editor.dart';
import 'package:dayaa/features/tools/usecases/load_design_image.dart';
import 'package:dayaa/features/tools/usecases/load_mockup_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Adds a preview mockup or edits one.
///
/// A full page and not a sheet, because it holds an image editor: the photo with a box over it
/// that marks the product's face (see [FaceBoxEditor]). Pops with `true` when something changed
/// (saved or deleted), so the list reloads.
class PreviewMockupFormPage extends StatelessWidget {
  const PreviewMockupFormPage({super.key, this.mockup});

  /// The item being edited, or null for a new one.
  final PreviewMockup? mockup;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SavePreviewMockupCubit>(
      create: (_) => sl<SavePreviewMockupCubit>(),
      child: _PreviewMockupForm(mockup: mockup),
    );
  }
}

class _PreviewMockupForm extends StatefulWidget {
  const _PreviewMockupForm({required this.mockup});

  final PreviewMockup? mockup;

  @override
  State<_PreviewMockupForm> createState() => _PreviewMockupFormState();
}

class _PreviewMockupFormState extends State<_PreviewMockupForm> {
  late final TextEditingController _name;
  late final TextEditingController _width;
  late final TextEditingController _height;
  late final TextEditingController _marginTop;
  late final TextEditingController _marginBottom;
  late final TextEditingController _marginStart;
  late final TextEditingController _marginEnd;

  late bool _isActive;

  /// The photo being edited: the stored one (shared, cached, never disposed here) or a freshly
  /// picked one ([_ownsImage]).
  ui.Image? _image;
  bool _ownsImage = false;

  /// A photo picked in this form, sent on save.
  PickedFile? _picked;

  /// The face box, as fractions of the photo.
  Rect? _face;

  /// The box as it was when the current size edit began. Every size change re-fits from this,
  /// never from the previous re-fit, or an in-between value ("3" on the way to "30") would
  /// shrink the box for good. Cleared when the box is dragged or a new photo is chosen.
  Rect? _baseFace;

  /// The stored photo could not be loaded.
  bool _imageFailed = false;

  /// Something was saved (even if the photo was not), so leaving must tell the list.
  bool _changed = false;

  /// Required-field complaints appear after the first save attempt, not while typing.
  bool _attempted = false;

  PreviewMockup? get _editing => widget.mockup;

  @override
  void initState() {
    super.initState();

    final mockup = _editing;
    _name = TextEditingController(text: mockup?.name ?? '');
    _width = TextEditingController(text: _text(mockup?.width));
    _height = TextEditingController(text: _text(mockup?.height));
    _marginTop = TextEditingController(text: _text(mockup?.marginTop));
    _marginBottom = TextEditingController(text: _text(mockup?.marginBottom));
    _marginStart = TextEditingController(text: _text(mockup?.marginStart));
    _marginEnd = TextEditingController(text: _text(mockup?.marginEnd));
    _isActive = mockup?.isActive ?? true;
    _face = mockup?.face;

    if (mockup != null) unawaited(_loadStoredImage(mockup));
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _width,
      _height,
      _marginTop,
      _marginBottom,
      _marginStart,
      _marginEnd,
    ]) {
      controller.dispose();
    }
    if (_ownsImage) _image?.dispose();
    super.dispose();
  }

  /// Centimetres without a pointless decimal: «35», not «35.0».
  static String _text(double? value) {
    if (value == null) return '';

    return value == value.roundToDouble() ? value.round().toString() : value.toString();
  }

  static double? _number(TextEditingController controller) =>
      double.tryParse(Validators.toWesternDigits(controller.text.trim()).replaceAll(',', '.'));

  Future<void> _loadStoredImage(PreviewMockup mockup) async {
    final result = await sl<LoadMockupImage>()(mockup);

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _imageFailed = true);
        context.showFailure(failure);
      },
      (image) => setState(() {
        _image = image;
        _ownsImage = false;
        _imageFailed = false;
        if (_refitPending) _refitPending = !_refit();
      }),
    );
  }

  Future<void> _pickImage() async {
    final source = await showAttachmentSheet(context: context, title: 'اختيار الصورة');
    if (source == null || !mounted) return;

    final files = await sl<AttachmentPicker>().pick(
      source,
      extensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (files.isEmpty) return;

    final result = await sl<LoadDesignImage>()(files.first);
    if (!mounted) {
      result.fold((_) {}, (design) => design.dispose());

      return;
    }

    result.fold(context.showFailure, (design) {
      final previous = _ownsImage ? _image : null;
      final image = design.image;

      setState(() {
        _image = image;
        _ownsImage = true;
        _picked = files.first;
        _baseFace = null;
        _refitPending = false;
        _face = initialFace(
          ratioCm: _ratio ?? 1,
          imagePx: Size(image.width.toDouble(), image.height.toDouble()),
        );
      });

      // After the next frame: the frame being shown still draws the old picture.
      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
    });
  }

  double? get _ratio {
    final width = _number(_width);
    final height = _number(_height);

    return width != null && height != null && width > 0 && height > 0 ? width / height : null;
  }

  /// The photo's size in pixels: the loaded one, else the size the server stored with the item.
  Size? get _imagePx {
    if (_image case final image?) return Size(image.width.toDouble(), image.height.toDouble());

    final stored = _editing;
    final width = stored?.imageWidth;
    final height = stored?.imageHeight;

    return width != null && height != null ? Size(width.toDouble(), height.toDouble()) : null;
  }

  /// A size edit made before the photo's size was known; the box re-fits when the photo arrives.
  bool _refitPending = false;

  /// Re-fits the box to the current size, from the box as it was before the size edits began.
  /// Returns false when it cannot yet (no usable size, no box, or the photo's size unknown).
  bool _refit() {
    final ratio = _ratio;
    final imagePx = _imagePx;

    if (ratio == null || imagePx == null || _face == null) return false;

    final base = _baseFace ??= _face!;
    _face = refitFace(base, ratioCm: ratio, imagePx: imagePx);

    return true;
  }

  /// A new size re-fits the box around its center, keeping the product's proportions.
  void _onSizeChanged(String _) {
    setState(() {
      // Not a usable size yet (empty, 0, letters): leave the box alone.
      if (_ratio == null || _face == null) return;

      _refitPending = !_refit();
    });
  }

  /// What the editor draws the print area from. Unreadable numbers count as 0.
  PreviewMockup _draft() => PreviewMockup(
    id: _editing?.id ?? 0,
    name: _name.text,
    imageUrl: _editing?.imageUrl ?? '',
    width: _number(_width) ?? 0,
    height: _number(_height) ?? 0,
    marginTop: _number(_marginTop) ?? 0,
    marginBottom: _number(_marginBottom) ?? 0,
    marginStart: _number(_marginStart) ?? 0,
    marginEnd: _number(_marginEnd) ?? 0,
    faceLeft: (_face ?? Rect.zero).left,
    faceTop: (_face ?? Rect.zero).top,
    faceRight: (_face ?? Rect.zero).right,
    faceBottom: (_face ?? Rect.zero).bottom,
  );

  String? _required(TextEditingController controller) {
    if (!_attempted) return null;
    if (controller.text.trim().isEmpty) return ValidationMessages.required;

    return _number(controller) == null ? ValidationMessages.invalidNumber : null;
  }

  /// The same complaints the server makes, found before the request.
  ///
  /// The margins are checked as they are typed; a missing field only after a save attempt.
  String? _widthMarginsError() {
    final width = _number(_width);
    final start = _number(_marginStart) ?? 0;
    final end = _number(_marginEnd) ?? 0;

    return width != null && width > 0 && start + end >= width ? 'الهوامش أكبر من عرض المنتج' : null;
  }

  String? _heightMarginsError() {
    final height = _number(_height);
    final top = _number(_marginTop) ?? 0;
    final bottom = _number(_marginBottom) ?? 0;

    return height != null && height > 0 && top + bottom >= height
        ? 'الهوامش أكبر من ارتفاع المنتج'
        : null;
  }

  bool get _faceIsValid {
    final face = _face;

    return face != null &&
        face.left >= 0 &&
        face.top >= 0 &&
        face.right <= 1 &&
        face.bottom <= 1 &&
        face.width > 0 &&
        face.height > 0;
  }

  void _save() {
    setState(() => _attempted = true);

    final fields = [_width, _height, _marginTop, _marginBottom, _marginStart, _marginEnd];
    final complete =
        _name.text.trim().isNotEmpty &&
        fields.every((field) => _number(field) != null) &&
        (_number(_width)! > 0 && _number(_height)! > 0);

    if (!complete || _widthMarginsError() != null || _heightMarginsError() != null) return;
    if (_editing == null && _picked == null) return;
    // Shown under the face section by the build, so this is never a silent no-op.
    if (!_faceIsValid) return;

    final face = _face!;

    unawaited(
      context.read<SavePreviewMockupCubit>().submit(
        id: _editing?.id,
        image: _picked,
        data: NewPreviewMockup(
          name: _name.text.trim(),
          width: _number(_width),
          height: _number(_height),
          marginTop: _number(_marginTop),
          marginBottom: _number(_marginBottom),
          marginStart: _number(_marginStart),
          marginEnd: _number(_marginEnd),
          faceLeft: face.left,
          faceTop: face.top,
          faceRight: face.right,
          faceBottom: face.bottom,
          isActive: _isActive,
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final mockup = _editing;
    if (mockup == null) return;

    final confirmed = await showDestructiveDialog(
      context: context,
      title: 'حذف «${mockup.name}»؟',
      description: 'لن يظهر في المعاينة بعد الآن.',
    );

    if (confirmed != true || !mounted) return;

    await context.read<SavePreviewMockupCubit>().remove(mockup.id);
  }

  void _onState(BuildContext context, SavePreviewMockupState state) {
    switch (state) {
      case SavePreviewMockupSuccess():
        context.pop(true);
      case SavePreviewMockupImageFailed():
        // The list must refresh when the form is left, whichever way.
        setState(() => _changed = true);
        context.showError('حُفظت البيانات ولم تُرفع الصورة');
      case SavePreviewMockupDeleted():
        context.pop(true);
      case SavePreviewMockupFailure(:final failure):
        // A server complaint about a field is shown under that field; anything else is a toast.
        final hasFieldErrors =
            failure is ServerFailure && (failure.fieldErrors?.isNotEmpty ?? false);
        if (!hasFieldErrors) context.showFailure(failure);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = _editing;

    return BlocConsumer<SavePreviewMockupCubit, SavePreviewMockupState>(
      listener: _onState,
      builder: (context, state) {
        final busy = state.isSubmitting;
        final cubit = context.read<SavePreviewMockupCubit>();

        Widget number(
          TextEditingController controller,
          String label, {
          required String field,
          String? clientError,
          ValueChanged<String>? onChanged,
        }) => Expanded(
          child: AppTextField(
            controller: controller,
            label: label,
            enabled: !busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: clientError ?? _required(controller) ?? state.fieldError(field),
            onChanged: (value) {
              cubit.clearFailure();
              if (onChanged != null) {
                onChanged(value);
              } else {
                setState(() {});
              }
            },
          ),
        );

        return PopScope(
          // Once something was saved, leaving hands `true` back so the list reloads.
          canPop: !_changed,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.pop(true);
          },
          child: Scaffold(
            appBar: AppBar(title: Text(editing == null ? 'إضافة صنف' : 'تعديل الصنف')),
            body: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
              children: [
                _Section(
                  title: 'الصورة',
                  children: [
                    Text(
                      'صورة مربعة من الأمام، ١٠٠٠ بكسل أو أكثر',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    AppButton(
                      label: _image == null ? 'اختيار صورة' : 'تغيير الصورة',
                      icon: AppIcons.photos,
                      variant: AppButtonVariant.tonal,
                      onPressed: busy ? null : _pickImage,
                    ),
                    if (_attempted && editing == null && _picked == null)
                      const _ErrorText(ValidationMessages.required)
                    else if (state.fieldError('image') case final error?)
                      _ErrorText(error),
                  ],
                ),
                _Section(
                  title: 'الاسم',
                  children: [
                    AppTextField(
                      controller: _name,
                      label: 'الاسم',
                      enabled: !busy,
                      maxLength: 120,
                      errorText:
                          (_attempted && _name.text.trim().isEmpty
                              ? ValidationMessages.required
                              : null) ??
                          state.fieldError('name'),
                      onChanged: (_) {
                        cubit.clearFailure();
                        setState(() {});
                      },
                    ),
                  ],
                ),
                _Section(
                  title: 'المقاس (سم)',
                  children: [
                    Row(
                      spacing: 12.w,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        number(_width, 'العرض', field: 'width_cm', onChanged: _onSizeChanged),
                        number(_height, 'الارتفاع', field: 'height_cm', onChanged: _onSizeChanged),
                      ],
                    ),
                  ],
                ),
                _Section(
                  title: 'الهوامش (سم)',
                  children: [
                    Row(
                      spacing: 12.w,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        number(
                          _marginTop,
                          'أعلى',
                          field: 'margin_top_cm',
                          clientError: _heightMarginsError(),
                        ),
                        number(_marginBottom, 'أسفل', field: 'margin_bottom_cm'),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      spacing: 12.w,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        number(
                          _marginStart,
                          'يمين',
                          field: 'margin_start_cm',
                          clientError: _widthMarginsError(),
                        ),
                        number(_marginEnd, 'يسار', field: 'margin_end_cm'),
                      ],
                    ),
                  ],
                ),
                _Section(
                  title: 'وجه المنتج على الصورة',
                  children: [
                    if (_image case final image? when _face != null)
                      WebFrame.media(
                        FaceBoxEditor(
                          image: image,
                          face: _face!,
                          draft: _draft(),
                          onChanged: (face) => setState(() {
                            _face = face;
                            _baseFace = null;
                          }),
                        ),
                      )
                    else if (_imageFailed)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('تعذّر تحميل صورة الصنف'),
                          SizedBox(height: 8.h),
                          AppButton(
                            label: 'إعادة المحاولة',
                            expands: false,
                            variant: AppButtonVariant.tonal,
                            onPressed: () => unawaited(_loadStoredImage(_editing!)),
                          ),
                        ],
                      )
                    else
                      Text(
                        'اختر الصورة أولاً',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (_attempted && !_faceIsValid) const _ErrorText('إطار وجه المنتج غير صالح'),
                    for (final key in const ['face_left', 'face_top', 'face_right', 'face_bottom'])
                      if (state.fieldError(key) case final error?) _ErrorText(error),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('مفعّل'),
                  value: _isActive,
                  onChanged: busy ? null : (value) => setState(() => _isActive = value),
                ),
                SizedBox(height: 16.h),
                AppButton(label: 'حفظ', isLoading: busy, onPressed: busy ? null : _save),
                if (editing != null) ...[
                  SizedBox(height: 12.h),
                  AppButton(
                    label: 'حذف',
                    icon: AppIcons.delete,
                    variant: AppButtonVariant.outlined,
                    onPressed: busy ? null : _delete,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.textTheme.titleSmall),
          SizedBox(height: 8.h),
          ...children,
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Text(
        message,
        style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
      ),
    );
  }
}
