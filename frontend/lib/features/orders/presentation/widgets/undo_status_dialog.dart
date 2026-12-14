import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/orders/models/status_undo_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How the dialog ended: null when it was dismissed, otherwise the failure the screen still has
/// to say (null on success).
typedef UndoStatusOutcome = ({Failure? failure});

/// Sends the undo with what the dialog collected, and answers with the server's refusal or null.
typedef SendStatusUndo =
    Future<Failure?> Function({required String reason, required Map<String, Object> answers});

/// «تراجع إلى «X»» — what one step back will do, and what it needs answered first.
///
/// **Every sentence is the server's** ([StatusUndoPlan]): the effects, the warnings, the question
/// labels and hints, and the refusal. The dialog only decides how loudly each reads.
///
/// **It sends the request itself and stays open on a refusal it can point at.** An unanswered or
/// unaccepted question comes back as `answers.{key}` and is hung under that question; the reason
/// under the reason. Any other refusal — the order moved meanwhile, a shelf that is short — has no
/// box here, so the dialog closes and hands it back for the screen's toast (RULES §5).
///
/// A refused plan draws only the refusal and a close button: there is nothing to confirm.
Future<UndoStatusOutcome?> showUndoStatusDialog({
  required BuildContext context,
  required StatusUndoPlan plan,
  required SendStatusUndo send,
}) {
  return showDialog<UndoStatusOutcome>(
    context: context,
    builder: (_) => _UndoStatusDialog(plan: plan, send: send),
  );
}

/// Stateful because it owns the reason's and the quantities' controllers — disposed here, never
/// after `showDialog` returns, while the exit animation is still reading them.
class _UndoStatusDialog extends StatefulWidget {
  const _UndoStatusDialog({required this.plan, required this.send});

  final StatusUndoPlan plan;
  final SendStatusUndo send;

  @override
  State<_UndoStatusDialog> createState() => _UndoStatusDialogState();
}

class _UndoStatusDialogState extends State<_UndoStatusDialog> {
  final _reason = TextEditingController();

  /// One controller per number question, keyed by the question's key.
  late final Map<String, TextEditingController> _numbers = {
    for (final question in widget.plan.questions)
      if (question.kind == UndoQuestionKind.number) question.key: TextEditingController(),
  };

  /// The picked value of each choice (`keep`/`reverse`…) and yes/no (`true`/`false`) question.
  /// Absent until somebody picks — nothing is pre-selected (decision ١٩).
  final Map<String, Object> _picked = {};

  bool _isSending = false;

  /// The last refusal, read for the errors it keyed to a box on this dialog.
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    _reason.addListener(_redraw);
    for (final controller in _numbers.values) {
      controller.addListener(_redraw);
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    for (final controller in _numbers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _redraw() => setState(() {});

  StatusUndoPlan get _plan => widget.plan;

  String get _title => switch (_plan.toLabel) {
    final to? when to.isNotEmpty => 'تراجع إلى «$to»',
    _ => 'تراجع عن «${_plan.fromLabel}»',
  };

  /// The typed quantity in western digits with a decimal point, or null when it is not a number
  /// between 0 and the question's max.
  String? _number(UndoQuestion question) {
    final typed = _numbers[question.key]?.text.trim() ?? '';
    if (typed.isEmpty) return null;

    final normalised = Validators.toWesternDigits(typed).replaceAll(',', '.');
    final value = double.tryParse(normalised);
    if (value == null || value < 0) return null;

    final max = double.tryParse(question.max ?? '');
    if (max != null && value > max) return null;

    return normalised;
  }

  /// The local reason a number box is not yet acceptable, shown before the server is asked.
  String? _numberError(UndoQuestion question) {
    final typed = _numbers[question.key]?.text.trim() ?? '';
    if (typed.isEmpty || _number(question) != null) return null;

    final max = question.max;

    return max == null ? 'أدخل رقماً' : 'أدخل رقماً من ٠ إلى ${max.grouped}';
  }

  /// Every question answered with something it accepts — read off what is on screen, so the
  /// confirm button and the request cannot disagree.
  Map<String, Object>? get _answers {
    final answers = <String, Object>{};

    for (final question in _plan.questions) {
      final Object? answer = switch (question.kind) {
        UndoQuestionKind.number => _number(question),
        UndoQuestionKind.choice || UndoQuestionKind.yesNo => _picked[question.key],
        // A kind this build cannot answer: refuse to send rather than send something it will
        // reject, and say so under the question.
        UndoQuestionKind.unknown => null,
      };
      if (answer == null) return null;

      answers[question.key] = answer;
    }

    return answers;
  }

  bool get _canConfirm => !_isSending && _reason.text.trim().isNotEmpty && _answers != null;

  Set<String> get _renderedKeys => {
    'reason',
    for (final question in _plan.questions) 'answers.${question.key}',
  };

  Future<void> _confirm() async {
    final answers = _answers;
    if (answers == null || _isSending) return;

    setState(() {
      _isSending = true;
      _failure = null;
    });

    final failure = await widget.send(reason: _reason.text.trim(), answers: answers);

    if (!mounted) return;

    if (failure == null || failure.hasErrorsBeyond(_renderedKeys)) {
      Navigator.of(context).pop((failure: failure));

      return;
    }

    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_plan.refusal case final refusal?) return _refused(context, refusal);

    final scheme = context.colorScheme;
    final textTheme = context.textTheme;

    return AlertDialog(
      title: Text(_title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // What is reversed — plain, because it is the undo doing its job.
            if (_plan.effects.isEmpty)
              Text(
                'لا شيء غير الحالة يتغيّر.',
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              )
            else
              for (final effect in _plan.effects)
                Padding(
                  padding: EdgeInsets.only(bottom: 6.h),
                  child: Text(
                    '• $effect',
                    style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),

            // What to know — in the colour that stops it being skimmed.
            if (_plan.warnings.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  _plan.warnings.join('\n'),
                  style: textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
                ),
              ),
            ],

            for (final question in _plan.questions) ...[
              SizedBox(height: 16.h),
              _question(context, question),
            ],

            SizedBox(height: 16.h),
            AppTextField(
              controller: _reason,
              label: 'السبب',
              maxLines: 2,
              enabled: !_isSending,
              helperText: 'مطلوب — يُسجَّل في سجل الطلبية',
              errorText: _failure?.fieldError('reason'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: _canConfirm ? _confirm : null,
          child: _isSending
              ? SizedBox.square(
                  dimension: 18.r,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_title),
        ),
      ],
    );
  }

  Widget _refused(BuildContext context, String refusal) {
    final scheme = context.colorScheme;

    return AlertDialog(
      title: Text('لا يمكن التراجع عن «${_plan.fromLabel}»'),
      content: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          refusal,
          style: context.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('حسناً')),
      ],
    );
  }

  Widget _question(BuildContext context, UndoQuestion question) {
    final scheme = context.colorScheme;
    final textTheme = context.textTheme;
    final serverError = _failure?.fieldError('answers.${question.key}');

    final Widget input = switch (question.kind) {
      UndoQuestionKind.number => AppTextField(
        controller: _numbers[question.key],
        label: question.unit == null ? 'الكمية' : 'الكمية (${question.unit})',
        enabled: !_isSending,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        // Arabic-Indic digits are what the keyboard produces; they are turned western before
        // sending, because the server checks the answer with `is_numeric`.
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,]'))],
        helperText: question.max == null ? null : 'من ٠ إلى ${question.max!.grouped}',
        errorText: _numberError(question) ?? serverError,
      ),
      UndoQuestionKind.choice => _options(
        question,
        [for (final option in question.options) (value: option.value, label: option.label)],
      ),
      UndoQuestionKind.yesNo => _options(question, const [
        (value: true, label: 'نعم'),
        (value: false, label: 'لا'),
      ]),
      UndoQuestionKind.unknown => Text(
        'سؤالٌ لا يعرفه هذا الإصدار — حدّث التطبيق لإكمال التراجع.',
        style: textTheme.bodySmall?.copyWith(color: scheme.error),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question.label, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        if (question.hint case final hint? when hint.isNotEmpty) ...[
          SizedBox(height: 4.h),
          Text(hint, style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
        SizedBox(height: 6.h),
        input,
        // A number box carries its own error; the options have none, so it is drawn here.
        if (question.kind != UndoQuestionKind.number && serverError != null)
          Text(serverError, style: textTheme.bodySmall?.copyWith(color: scheme.error)),
      ],
    );
  }

  Widget _options<T extends Object>(UndoQuestion question, List<({T value, String label})> options) {
    return RadioGroup<T>(
      groupValue: _picked[question.key] as T?,
      onChanged: (value) {
        if (_isSending || value == null) return;
        setState(() => _picked[question.key] = value);
      },
      child: Column(
        children: [
          for (final option in options)
            RadioListTile<T>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: option.value,
              title: Text(option.label),
            ),
        ],
      ),
    );
  }
}
