import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/features/orders/models/line_management.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/transition_field.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/manage_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa/features/orders/presentation/widgets/transition_field_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Manage order lines" — each line's quantity and what it draws from the shelf.
///
/// **Drawn from `manage_lines`, and nothing else.** The server sends every box with its label,
/// unit, value and lock; this screen puts them on the page with [TransitionFieldInput], sends
/// the boxes that moved, and shows each refusal under the box the server named. It holds no rule
/// about which line may change: a box the server locks is drawn locked, with its reason.
///
/// Read fresh rather than handed over — the order may have reached a courier since the screen
/// behind drew its button. Pops with `true` when a save went through, so that screen re-reads.
class OrderManagePage extends StatelessWidget {
  const OrderManagePage({required this.orderId, super.key});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderDetailCubit>(
      create: (_) => sl<OrderDetailCubit>(param1: orderId)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('إدارة بنود الطلبية')),
        body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
          builder: (context, state) {
            final order = state.order;

            if (order == null) {
              return switch (state) {
                OrderDetailFailure(:final failure) => _Message(
                  text: failure.message,
                  onRetry: context.read<OrderDetailCubit>().load,
                ),
                _ => const Center(child: CircularProgressIndicator()),
              };
            }

            return BlocProvider<ManageOrderCubit>(
              create: (_) => sl<ManageOrderCubit>(param1: order),
              child: OrderManageForm(order: order),
            );
          },
        ),
      ),
    );
  }
}

/// The form itself, apart from the loading around it so a test can pump it with an order.
class OrderManageForm extends StatelessWidget {
  const OrderManageForm({required this.order, super.key});

  final Order order;

  /// Let tests reach the button without matching on Arabic that may be reworded.
  static const Key saveKey = Key('order-manage-save');

  Future<void> _save(BuildContext context) async {
    final cubit = context.read<ManageOrderCubit>();

    final preview = await cubit.preview();
    if (preview == null || !context.mounted) return;

    final confirmed = await showCustomDialog(
      context: context,
      title: 'حفظ تعديل البنود',
      description: _describe(preview),
      confirmLabel: 'حفظ',
      severity: DialogSeverity.warning,
    );
    if (confirmed != true || !context.mounted) return;

    await cubit.save();
  }

  /// The server's own before-and-after, in words: the total first, then each line that moves.
  static String _describe(LineEditPreview preview) {
    final lines = <String>[
      'الإجمالي: من ${preview.grandTotalBefore.grouped} إلى ${preview.grandTotalAfter.grouped}',
      for (final line in preview.lines) ...[
        '',
        line.title,
        if (line.quantityBefore != line.quantityAfter)
          'الكمية: من ${trimDecimals(line.quantityBefore)} إلى ${trimDecimals(line.quantityAfter)}'
              '${line.unit == null ? '' : ' ${line.unit}'}',
        if (line.stockQuantityBefore != line.stockQuantityAfter &&
            line.stockQuantityAfter != null)
          'من المخزن: من ${trimDecimals(line.stockQuantityBefore ?? '0')}'
              ' إلى ${trimDecimals(line.stockQuantityAfter!)}'
              '${line.stockUnit == null ? '' : ' ${line.stockUnit}'}',
        if (line.lineTotalBefore != line.lineTotalAfter && line.lineTotalAfter != null)
          'إجمالي البند: من ${(line.lineTotalBefore ?? '0').grouped}'
              ' إلى ${line.lineTotalAfter!.grouped}',
      ],
    ];

    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ManageOrderCubit>();

    return BlocConsumer<ManageOrderCubit, ManageOrderState>(
      listenWhen: (before, now) => before.saved != now.saved || before.failure != now.failure,
      listener: (context, state) {
        if (state.saved != null) {
          context.showSuccess('تم تحديث بنود الطلبية');
          context.handBack(true);
          return;
        }

        if (state.failure case final failure?) context.showFailure(failure);
      },
      builder: (context, state) {
        final management = state.management;

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                children: [
                  if (!management.available)
                    _Banner(text: management.reason ?? 'لا تُدار بنود هذه الطلبية', isError: true),
                  for (final notice in management.notices)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: TransitionFieldInput(
                        field: notice,
                        value: null,
                        customerId: order.customerId,
                        onChanged: (_) {},
                      ),
                    ),
                  if (state.formError case final error?) _Banner(text: error, isError: true),
                  for (final line in management.lines)
                    _LineCard(
                      key: ValueKey(line.id),
                      line: line,
                      customerId: order.customerId,
                      state: state,
                      valueOf: cubit.valueOf,
                      onChanged: cubit.set,
                    ),
                  if (order.lineEdits case final edits? when edits.isNotEmpty)
                    _RecentEdits(edits: edits),
                ],
              ),
            ),
            if (management.available)
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: AppButton(
                    key: saveKey,
                    label: 'حفظ',
                    isLoading: state.isWorking,
                    onPressed: cubit.canSave ? () => _save(context) : null,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.line,
    required this.customerId,
    required this.state,
    required this.valueOf,
    required this.onChanged,
    super.key,
  });

  final ManagedLine line;
  final int customerId;
  final ManageOrderState state;
  final String? Function(TransitionField field) valueOf;
  final void Function(String key, String value) onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            line.title,
            style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (line.unitPrice != null) ...[
            SizedBox(height: 2.h),
            Text(
              'سعر الوحدة ${trimDecimals(line.unitPrice!)}'
              ' · الإجمالي ${(line.lineTotal ?? '0').grouped}',
              style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          for (final field in line.fields) ...[
            SizedBox(height: 10.h),
            TransitionFieldInput(
              key: ValueKey(field.key),
              field: field,
              value: valueOf(field),
              customerId: customerId,
              errorText: state.errors[field.key],
              marksOptional: false,
              onChanged: (value) => onChanged(field.key, value is String ? value : ''),
            ),
          ],
        ],
      ),
    );
  }
}

/// The latest changes made here, newest first — who, when, and the figures that moved.
class _RecentEdits extends StatelessWidget {
  const _RecentEdits({required this.edits});

  final List<OrderLineEdit> edits;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final small = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8.h),
        Text(
          'آخر التعديلات',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        for (final edit in edits.take(10)) ...[
          SizedBox(height: 6.h),
          Text(_describe(edit), style: context.textTheme.bodySmall),
          Text(
            [
              ?edit.userName,
              ?edit.orderStatusLabel,
              ?edit.createdAt?.split('T').first,
            ].join(' · '),
            style: small,
          ),
        ],
      ],
    );
  }
}

String _describe(OrderLineEdit edit) {
  final parts = <String>[
    if (edit.quantityBefore != edit.quantityAfter)
      'الكمية من ${trimDecimals(edit.quantityBefore)} إلى ${trimDecimals(edit.quantityAfter)}',
    if (edit.stockQuantityAfter != null && edit.stockQuantityBefore != edit.stockQuantityAfter)
      'المخزن من ${trimDecimals(edit.stockQuantityBefore ?? '0')}'
          ' إلى ${trimDecimals(edit.stockQuantityAfter!)}',
    'الإجمالي من ${edit.grandTotalBefore.grouped} إلى ${edit.grandTotalAfter.grouped}',
  ];

  return '${edit.title ?? 'بند'}: ${parts.join('، ')}';
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: isError ? scheme.errorContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? AppIcons.locked : Icons.info_outline,
            size: 18.sp,
            color: isError ? scheme.onErrorContainer : scheme.onSurfaceVariant,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodySmall?.copyWith(
                color: isError ? scheme.onErrorContainer : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.locked, size: 48.sp, color: scheme.onSurfaceVariant),
            SizedBox(height: 16.h),
            Text(
              text,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry case final retry?) ...[
              SizedBox(height: 20.h),
              AppButton.tonal(label: 'إعادة المحاولة', onPressed: retry),
            ],
          ],
        ),
      ),
    );
  }
}
