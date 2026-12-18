import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/manage_preview_mockups_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// أصناف المعاينة — the products the design preview draws on.
///
/// Every item, switched-off ones included, in the order the preview offers them. The active
/// switch saves at once, a drag by the handle saves the new order on drop, and a tap opens the
/// form, where deleting lives.
class PreviewMockupsPage extends StatelessWidget {
  const PreviewMockupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ManagePreviewMockupsCubit>(
      create: (_) => sl<ManagePreviewMockupsCubit>()..load(),
      child: const _PreviewMockupsView(),
    );
  }
}

class _PreviewMockupsView extends StatelessWidget {
  const _PreviewMockupsView();

  /// Opens the form, and reads the list again when it reports a change.
  Future<void> _open(BuildContext context, {PreviewMockup? mockup}) async {
    final cubit = context.read<ManagePreviewMockupsCubit>();

    final changed = await context.push<bool>(
      mockup == null ? Routes.newPreviewMockup : Routes.previewMockup(mockup.id),
      extra: mockup,
    );

    if ((changed ?? false) && context.mounted) unawaited(_report(context, cubit.load()));
  }

  Future<void> _report(BuildContext context, Future<Failure?> result) async {
    final failure = await result;

    if (failure != null && context.mounted) context.showFailure(failure);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ManagePreviewMockupsCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('أصناف المعاينة')),
      floatingActionButton: FloatingActionButton.extended(
        // Unique per screen: the shell keeps tabs alive, and two default-tagged FABs in one
        // subtree is the «multiple heroes» assertion.
        heroTag: 'fab-preview-mockups',
        onPressed: () => unawaited(_open(context)),
        icon: Icon(AppIcons.add),
        label: const Text('إضافة صنف'),
      ),
      body: BlocBuilder<ManagePreviewMockupsCubit, ManagePreviewMockupsState>(
        builder: (context, state) => switch (state) {
          ManagePreviewMockupsLoading() => const Center(child: CircularProgressIndicator()),
          ManagePreviewMockupsFailed(:final failure) => Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(failure.message, textAlign: TextAlign.center),
                  SizedBox(height: 16.h),
                  AppButton(
                    label: 'إعادة المحاولة',
                    expands: false,
                    onPressed: () => unawaited(cubit.load()),
                  ),
                ],
              ),
            ),
          ),
          ManagePreviewMockupsReady(:final mockups) when mockups.isEmpty => const Center(
            child: Text('لا توجد أصناف بعد'),
          ),
          ManagePreviewMockupsReady(:final mockups) => RefreshIndicator(
            onRefresh: () => _report(context, cubit.load()),
            child: ReorderableListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
              itemCount: mockups.length,
              // Off: the whole row is tappable, so only the handle starts a drag.
              buildDefaultDragHandles: false,
              onReorderItem: (from, to) => unawaited(_report(context, cubit.reorder(from, to))),
              itemBuilder: (context, index) {
                final mockup = mockups[index];

                return _MockupRow(
                  // Keyed on the item, not its position, or the wrong row animates.
                  key: ValueKey(mockup.id),
                  index: index,
                  mockup: mockup,
                  onTap: () => unawaited(_open(context, mockup: mockup)),
                  onToggle: (isActive) =>
                      unawaited(_report(context, cubit.setActive(mockup, isActive: isActive))),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}

class _MockupRow extends StatelessWidget {
  const _MockupRow({
    super.key,
    required this.index,
    required this.mockup,
    required this.onTap,
    required this.onToggle,
  });

  final int index;
  final PreviewMockup mockup;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  /// Centimetres without a pointless decimal: «31», not «31.0».
  static String _cm(double value) =>
      value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = !mockup.isActive;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 8.w, 8.h),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: EdgeInsets.all(6.w),
                    child: Icon(AppIcons.reorder, size: 22.sp, color: scheme.outline),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: SizedBox.square(
                    dimension: 56.w,
                    child: Opacity(
                      opacity: muted ? .5 : 1,
                      child: CachedNetworkImage(
                        imageUrl: mockup.imageUrl,
                        fit: BoxFit.cover,
                        memCacheWidth: 200,
                        placeholder: (_, _) => const ColoredBox(color: Colors.transparent),
                        errorWidget: (_, _, _) => Icon(AppIcons.photos, color: scheme.outline),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              mockup.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleSmall?.copyWith(
                                color: muted ? scheme.onSurfaceVariant : null,
                              ),
                            ),
                          ),
                          if (muted) ...[
                            SizedBox(width: 8.w),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                child: Text(
                                  'موقوف',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'مساحة الطباعة ${_cm(mockup.printableWidth)}×${_cm(mockup.printableHeight)} سم',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(value: mockup.isActive, onChanged: onToggle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
