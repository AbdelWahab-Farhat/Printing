import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The bottom bar of the pick page: what is selected and the actions the active schedule allows.
///
/// With no active schedule only "Create print schedule" makes sense; with one, from the ready list
/// the choice is to extend it or roll it over, and from inside the schedule only to extend it.
/// Nothing is offered until the active read has answered, or the wrong button could be.
class PickBar extends StatelessWidget {
  const PickBar({
    required this.source,
    required this.selection,
    required this.onAction,
    required this.onRetry,
    super.key,
  });

  final PickSource source;
  final PickSelection selection;
  final ValueChanged<PickAction> onAction;

  /// Reads the active schedule again after a failed read.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final enabled = selection.count > 0 && !selection.submitting;
    final active = selection.active;

    VoidCallback? press(PickAction action) => enabled ? () => onAction(action) : null;

    final failure = selection.activeFailure;

    final actions = <Widget>[
      if (failure != null && !selection.activeKnown) ...[
        Text(failure.message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        AppButton.outlined(label: 'إعادة المحاولة', onPressed: onRetry),
      ],
      if (selection.activeKnown && active == null)
        AppButton(
          label: 'إنشاء جدول الطباعة',
          isLoading: selection.submitting,
          onPressed: press(PickAction.create),
        ),
      if (active != null && source == PickSource.readyToPrint) ...[
        AppButton(
          label: 'إضافة إلى الجدول الحالي',
          isLoading: selection.submitting,
          onPressed: press(PickAction.add),
        ),
        AppButton.outlined(
          label: 'جدول جديد وترحيل المتبقي',
          onPressed: press(PickAction.rollOver),
        ),
      ],
      if (active != null && source == PickSource.schedule)
        AppButton(
          label: 'إضافة إلى الجدول',
          isLoading: selection.submitting,
          onPressed: press(PickAction.add),
        ),
    ];

    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_summary(selection), style: Theme.of(context).textTheme.titleSmall),
              for (final action in actions) ...[SizedBox(height: 8.h), action],
            ],
          ),
        ),
      ),
    );
  }

  /// `3 selected · 1,200 bags`, with ` · 15 kg` only when the ticked orders have kilograms.
  static String _summary(PickSelection selection) {
    final parts = ['${selection.count} محددة', '${selection.bags.grouped} كيس'];
    if (thousandths(selection.kilos) > BigInt.zero) parts.add('${selection.kilos.grouped} كغ');

    return parts.join(' · ');
  }
}
