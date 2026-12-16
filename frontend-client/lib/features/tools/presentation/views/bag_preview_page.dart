import 'dart:async';
import 'dart:ui' as ui;

import 'package:dayaa_client/core/di/injector.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/core/files/attachment_picker.dart';
import 'package:dayaa_client/core/files/picked_file.dart';
import 'package:dayaa_client/core/router/app_router.dart';
import 'package:dayaa_client/core/utils/app_icons.dart';
import 'package:dayaa_client/core/utils/context_extensions.dart';
import 'package:dayaa_client/core/widgets/app_button.dart';
import 'package:dayaa_client/core/widgets/app_dropdown.dart';
import 'package:dayaa_client/core/widgets/attachment_sheet.dart';
import 'package:dayaa_client/core/widgets/filter_option_chip.dart';
import 'package:dayaa_client/features/tools/models/design_placement.dart';
import 'package:dayaa_client/features/tools/models/ink_mode.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/bag_preview_cubit.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/preview_mockups_cubit.dart';
import 'package:dayaa_client/features/tools/presentation/widgets/bag_canvas.dart';
import 'package:dayaa_client/features/tools/presentation/widgets/design_size_controls.dart';
import 'package:dayaa_client/features/tools/presentation/widgets/ink_picker.dart';
import 'package:dayaa_client/features/tools/usecases/save_bag_preview_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

/// معاينة التصميم على الكيس.
///
/// **ليست وضعَ صورةٍ فوق صورةِ كيس.** الكيس ثلاث مناطق: حدوده، ومنطقةٌ تُطبع، وهامشٌ حولها لا
/// يُطبع؛ والتصميم محبوسٌ في الوسطى منها — لا يدخل الهامش بالتحريك ولا بالتكبير، وما خرج عنها
/// لا يُرسم أصلاً. القاعدة كلها في [DesignPlacement]، والقصّ في `BagPreviewPainter`.
///
/// وذلك هو الغرض: أن يرى الموظف والزبون **ما سيُطبع فعلاً**، لا تصميماً يغطّي الكيس كله بينما
/// الطباعة الحقيقية لا تسمح بذلك.
class BagPreviewPage extends StatelessWidget {
  const BagPreviewPage({super.key, this.initialDesign});

  /// تصميمٌ تفتح عليه الشاشة، حين تُفتح من ملفٍ موجود بدل أن يُرفع واحدٌ من الصفر.
  final PickedFile? initialDesign;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PreviewMockupsCubit>(
      create: (_) => sl<PreviewMockupsCubit>()..load(),
      child: BlocBuilder<PreviewMockupsCubit, PreviewMockupsState>(
        builder: (context, state) => switch (state) {
          PreviewMockupsLoading() => const _PlainScaffold(
            child: Center(child: CircularProgressIndicator()),
          ),
          PreviewMockupsFailed(:final failure) => _PlainScaffold(
            child: _LoadFailed(
              message: failure.message,
              onRetry: () => unawaited(context.read<PreviewMockupsCubit>().load()),
            ),
          ),
          PreviewMockupsEmpty() => const _PlainScaffold(child: _EmptyMockups()),
          PreviewMockupsReady(:final mockups) => _BagPreviewReady(
            mockups: mockups,
            initialDesign: initialDesign,
          ),
        },
      ),
    );
  }
}

/// No active product yet: a line saying so.
class _EmptyMockups extends StatelessWidget {
  const _EmptyMockups();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('لا توجد أصناف للمعاينة بعد'));
  }
}

/// The page's frame while there is no product list to draw on.
class _PlainScaffold extends StatelessWidget {
  const _PlainScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأدوات')),
      body: Column(
        children: [
          Padding(padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0), child: const _ToolChips()),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// The other half of the tools chip row: see `_ToolChips` in `qr_tool_page.dart`.
///
/// Drawn here too rather than lifted into a shared shell: the two tools have no state and no
/// scaffolding in common, and a shell for two screens is a third thing to keep in step with
/// both. Shown in every state of this page, so the way back to the QR tool never disappears.
class _ToolChips extends StatelessWidget {
  const _ToolChips();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: Row(
        children: [
          FilterOptionChip(
            label: 'مولّد QR',
            isSelected: false,
            onTap: () => context.pushReplacement(Routes.qrTool),
          ),
          SizedBox(width: 9.w),
          FilterOptionChip(label: 'معاينة على الكيس', isSelected: true, onTap: () {}),
        ],
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            SizedBox(height: 16.h),
            AppButton(label: 'إعادة المحاولة', expands: false, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

/// The page once the product list is here. Owns the [BagPreviewCubit], so the list changing
/// underneath it (a reload) re-selects instead of rebuilding the whole screen.
class _BagPreviewReady extends StatefulWidget {
  const _BagPreviewReady({required this.mockups, required this.initialDesign});

  final List<PreviewMockup> mockups;
  final PickedFile? initialDesign;

  @override
  State<_BagPreviewReady> createState() => _BagPreviewReadyState();
}

class _BagPreviewReadyState extends State<_BagPreviewReady> {
  late final BagPreviewCubit _cubit;
  StreamSubscription<Failure>? _failures;
  StreamSubscription<Failure>? _reloadFailures;

  @override
  void initState() {
    super.initState();

    _cubit = sl<BagPreviewCubit>(param1: widget.mockups.first);
    unawaited(_cubit.load());
    if (widget.initialDesign case final design?) unawaited(_cubit.loadDesign(design));

    // A product photo that did not arrive: the canvas stays empty, the page keeps working.
    _failures = _cubit.mockupFailures.listen((failure) {
      if (mounted) context.showFailure(failure);
    });

    // A reload that failed behind a list already on screen: the page stays, the failure shows.
    _reloadFailures = context.read<PreviewMockupsCubit>().reloadFailures.listen((failure) {
      if (mounted) context.showFailure(failure);
    });
  }

  @override
  void didUpdateWidget(_BagPreviewReady oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A new list: keep the selection if its item is still there (taking the fresh copy of it),
    // else fall back to the first. Never keep drawing an item that was removed.
    final selectedId = _cubit.state.bag.id;
    final updated = widget.mockups.where((m) => m.id == selectedId).firstOrNull;

    final next = updated ?? widget.mockups.first;

    // Nothing changed for the selected item: re-selecting would blank the canvas for nothing.
    if (next == _cubit.state.bag) return;

    unawaited(_cubit.selectBag(next));
  }

  @override
  void dispose() {
    unawaited(_failures?.cancel());
    unawaited(_reloadFailures?.cancel());
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BagPreviewCubit>.value(
      value: _cubit,
      child: _BagPreviewView(mockups: widget.mockups),
    );
  }
}

class _BagPreviewView extends StatefulWidget {
  const _BagPreviewView({required this.mockups});

  final List<PreviewMockup> mockups;

  @override
  State<_BagPreviewView> createState() => _BagPreviewViewState();
}

class _BagPreviewViewState extends State<_BagPreviewView> {
  /// وضع التصميم — حالة بصرية بحتة تتغيّر مع كل إطار من السحب، انظر [BagPreviewCubit].
  DesignPlacement _placement = const DesignPlacement.initial();

  /// The one ink the design is printed in; `null` shows the design as uploaded.
  ///
  /// Widget state like [_placement], and kept across designs: the customer often tries several
  /// files in the same ink.
  Color? _ink;

  /// How [_ink] is read off the design. Reset to the design's own suggestion when one loads.
  InkMode _inkMode = InkMode.darkParts;

  /// خطوط الإرشاد ظاهرة أثناء العمل.
  ///
  /// **وتُخفى بضغطة واحدة لا في شاشةٍ ثانية.** «كيف ستبدو نظيفة؟» سؤالٌ يُسأل كل عشر ثوانٍ
  /// أثناء الضبط، وجوابه يجب أن يكون بعرض إبهامٍ لا برحلة.
  bool _showGuides = true;

  /// ملفٌ يُرسم ويُكتب على القرص الآن.
  bool _isExporting = false;

  Future<void> _upload() async {
    final cubit = context.read<BagPreviewCubit>();

    final source = await showAttachmentSheet(context: context, title: 'رفع التصميم');
    if (source == null || !mounted) return;

    final files = await sl<AttachmentPicker>().pick(source);
    // الخروج من المنتقي ليس فشلاً ولا يُقال عنه شيء.
    if (files.isEmpty) return;

    // تصميمٌ جديد يبدأ من وضعٍ جديد: إبقاء إزاحة الشعار السابق تضع الجديد في ركنٍ بلا سبب.
    setState(() => _placement = const DesignPlacement.initial());

    await cubit.loadDesign(files.first);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأدوات'),
        actions: [
          BlocBuilder<BagPreviewCubit, BagPreviewState>(
            builder: (context, state) => state.design == null
                ? const SizedBox.shrink()
                : IconButton(
                    onPressed: () => setState(() => _showGuides = !_showGuides),
                    tooltip: _showGuides ? 'إخفاء حدود الطباعة' : 'إظهار حدود الطباعة',
                    icon: Icon(_showGuides ? AppIcons.hideGuides : AppIcons.showGuides),
                  ),
          ),
        ],
      ),
      body: BlocConsumer<BagPreviewCubit, BagPreviewState>(
        // A failure to show, or a design that just arrived (picked here or opened with the page).
        listenWhen: (previous, state) =>
            state is BagPreviewFailure ||
            (state.design != null && !identical(previous.design, state.design)),
        listener: (context, state) {
          if (state case BagPreviewFailure(:final failure)) context.showFailure(failure);
          if (state.design case final design?) setState(() => _inkMode = design.suggestedMode);
        },
        builder: (context, state) => ListView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          children: [
            const _ToolChips(),
            SizedBox(height: 18.h),
            AppDropdown<PreviewMockup>(
              items: widget.mockups,
              value: state.bag,
              labelOf: (bag) => bag.name,
              keyOf: (bag) => '${bag.id}',
              // مساحة الطباعة تحت اسم الكيس: هي الرقم الذي يفرّق بين مقاسين، وهي ما يسأل عنه
              // الموظف حين يختار.
              subtitleOf: (bag) =>
                  'مساحة الطباعة ${_cm(bag.printableWidth)}×${_cm(bag.printableHeight)} سم',
              label: 'نوع الكيس',
              onChanged: (bag) {
                if (bag != null) unawaited(context.read<BagPreviewCubit>().selectBag(bag));
              },
            ),
            SizedBox(height: 20.h),
            // A fixed square: the canvas letterboxes a photo of any ratio, so the screen does not
            // jump when the type is switched or its photo arrives.
            AspectRatio(
              aspectRatio: 1,
              child: BagCanvas(
                bag: state.bag,
                mockup: state.mockup,
                design: state.design?.image,
                placement: _placement,
                showGuides: _showGuides,
                ink: _ink,
                inkMode: _inkMode,
                onPlacementChanged: (placement) => setState(() => _placement = placement),
              ),
            ),
            SizedBox(height: 20.h),
            if (state is BagPreviewLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              AppButton(
                label: state.design == null ? 'رفع التصميم' : 'تبديل التصميم',
                icon: AppIcons.designs,
                variant: state.design == null ? AppButtonVariant.primary : AppButtonVariant.tonal,
                onPressed: _upload,
              ),
              if (state.design case final design?) ...[
                SizedBox(height: 16.h),
                DesignSizeControls(
                  placement: _placement,
                  designSize: Size(design.image.width.toDouble(), design.image.height.toDouble()),
                  bag: state.bag,
                  onChanged: (placement) => setState(() => _placement = placement),
                ),
                SizedBox(height: 16.h),
                InkPicker(
                  selected: _ink,
                  label: 'لون الطباعة',
                  allowOriginal: true,
                  showCodeField: true,
                  onSelected: (ink) => setState(() => _ink = ink),
                ),
                if (_ink != null) ...[
                  SizedBox(height: 12.h),
                  _InkModeRow(mode: _inkMode, onChanged: (mode) => setState(() => _inkMode = mode)),
                ],
                SizedBox(height: 12.h),
                if (state.mockup case final mockup?)
                  _ShareButton(
                    bag: state.bag,
                    mockup: mockup,
                    placement: _placement,
                    design: design.image,
                    ink: _ink,
                    inkMode: _inkMode,
                    isExporting: _isExporting,
                    onExporting: (value) => setState(() => _isExporting = value),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// السنتيمترات بلا كسرٍ لا معنى له: «٣١ سم» لا «٣١.٠ سم».
  static String _cm(double value) =>
      value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);
}

/// «تلوين:» and the two ways of reading «printed» off the design, shown while an ink is chosen.
class _InkModeRow extends StatelessWidget {
  const _InkModeRow({required this.mode, required this.onChanged});

  final InkMode mode;
  final ValueChanged<InkMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'تلوين:',
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        for (final option in InkMode.values)
          FilterOptionChip(
            label: option.label,
            isSelected: option == mode,
            onTap: () => onChanged(option),
          ),
      ],
    );
  }
}

/// ما يُفعل بالمعاينة بعد ضبطها: تُرسَل.
///
/// **ولا تُحفَظ في مكتبة تصاميم العميل، وهذا منعٌ مقصود لا نقص.** المكتبة تحمل **ما يُطبع**،
/// ومنها تأخذ الطلبيةُ نسختها؛ ومعاينةُ الكيس صورةُ كيسٍ لا فنٌّ يُطبع. لو دخلت هناك لأمكن أن
/// تُختار يوماً تصميماً لطلبية فتُرسل إلى المطبعة صورةُ كيسٍ عليه كيس. رمز QR يدخل المكتبة لأنه
/// يُطبع فعلاً؛ وهذه لا.
///
/// وجهتها الصحيحة هي الزبون: «قبل اعتماده أو إرساله للزبون» — وورقة النظام هي ما يوصلها إليه.
class _ShareButton extends StatelessWidget {
  const _ShareButton({
    required this.bag,
    required this.mockup,
    required this.placement,
    required this.design,
    required this.ink,
    required this.inkMode,
    required this.isExporting,
    required this.onExporting,
  });

  final PreviewMockup bag;
  final ui.Image mockup;
  final DesignPlacement placement;
  final ui.Image design;
  final Color? ink;
  final InkMode inkMode;
  final bool isExporting;
  final ValueChanged<bool> onExporting;

  Future<void> _share(BuildContext context) async {
    // تُقاس قبل الـ await: ورقة المشاركة على iPad نافذةٌ تحتاج أن تُربط بشيء على الشاشة.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

    onExporting(true);

    final result = await sl<SaveBagPreviewImage>()(
      bag: bag,
      mockup: mockup,
      placement: placement,
      design: design,
      ink: ink,
      inkMode: inkMode,
    );

    if (!context.mounted) return;
    onExporting(false);

    await result.fold(
      (failure) async => context.showFailure(failure),
      (path) async => SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: 'image/png')],
          fileNameOverrides: const [SaveBagPreviewImage.fileName],
          sharePositionOrigin: origin,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: 'مشاركة المعاينة',
      icon: AppIcons.download,
      isLoading: isExporting,
      onPressed: () => _share(context),
    );
  }
}
