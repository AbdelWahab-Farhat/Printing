import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/utils/uuid.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_groups.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_groups.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the receivable sheet sends. Null on success; the refusal otherwise, shown under its
/// field while the sheet stays open.
typedef ReceivableSubmit =
    Future<Failure?> Function({
      required OperationKind kind,
      required String amount,
      required String notes,
      required String clientToken,
      int? fromAccountId,
      int? toAccountId,
      int? categoryId,
      int? correctsMovementId,
    });

/// The four receivable operations and «تصحيح حركة مالية» — TREASURY-DESIGN §٢٦.
///
/// [fixed] is the account the sheet opens from: the party for the four operations, the money
/// account for a correction. [choices] is the other side to pick from — money accounts for
/// «استلام منهم» and «تحويل إليهم», parties for a correction and for the two debts' «ذمة أخرى».
/// [categories] are the debts' other choice: income for «تسجيل دين لنا», expense for «علينا».
///
/// A positive amount, the other side, and a reason are required, and the sheet previews the
/// party's balance before anything is saved. Crossing zero is allowed — «علينا» becomes «لنا».
Future<void> showReceivableOperationSheet({
  required BuildContext context,
  required OperationKind kind,
  required TreasuryAccount fixed,
  required List<TreasuryAccount> choices,
  required ReceivableSubmit onSubmit,
  List<ExpenseCategory> categories = const [],
  String? initialAmount,
  int? correctsMovementId,
}) {
  assert(kind.isReceivable, '$kind is not a receivable operation');

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ReceivableForm(
      kind: kind,
      fixed: fixed,
      choices: choices,
      categories: categories,
      onSubmit: onSubmit,
      initialAmount: initialAmount,
      correctsMovementId: correctsMovementId,
    ),
  );
}

/// What a receivable debt is recorded against when no money moves.
enum _Counter { party, category }

class _ReceivableForm extends StatefulWidget {
  const _ReceivableForm({
    required this.kind,
    required this.fixed,
    required this.choices,
    required this.categories,
    required this.onSubmit,
    this.initialAmount,
    this.correctsMovementId,
  });

  final OperationKind kind;
  final TreasuryAccount fixed;
  final List<TreasuryAccount> choices;
  final List<ExpenseCategory> categories;
  final ReceivableSubmit onSubmit;
  final String? initialAmount;
  final int? correctsMovementId;

  @override
  State<_ReceivableForm> createState() => _ReceivableFormState();
}

class _ReceivableFormState extends State<_ReceivableForm> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(text: widget.initialAmount ?? '');
  final _notes = TextEditingController();

  /// One per sheet, sent again with every retry: a request that arrived but whose answer was lost
  /// is not written twice (`client_token`).
  final _clientToken = uuidV4();

  TreasuryAccount? _other;
  ExpenseCategory? _category;
  late _Counter _counter = widget.categories.isEmpty ? _Counter.party : _Counter.category;
  bool _saving = false;
  Failure? _refusal;

  static const _rendered = {
    'amount',
    'from_account_id',
    'to_account_id',
    'category_id',
    'notes',
    'corrects_movement_id',
  };

  OperationKind get _kind => widget.kind;

  bool get _isCorrection => _kind == OperationKind.reclassification;

  bool get _isDebt => !_kind.movesMoney;

  /// The party whose balance the preview is about — the fixed one, or the one chosen for a
  /// correction.
  TreasuryAccount? get _party => _isCorrection ? _other : widget.fixed;

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// `1,250.5` typed with Arabic digits or «٫» becomes `1250.5`; null when it is not a positive
  /// amount with at most two decimals.
  String? get _figure {
    final text = Validators.toWesternDigits(_amount.text.trim()).replaceAll('٫', '.').replaceAll(',', '');

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) return null;
    if (isZeroAmount(text)) return null;

    return text;
  }

  String? _validateAmount(String? _) {
    if (_amount.text.trim().isEmpty) return 'المبلغ مطلوب';

    return _figure == null ? 'المبلغ رقمٌ موجب بخانتين عشريتين على الأكثر' : null;
  }

  /// The party's balance after this operation, signed like a balance — or null until there is
  /// an amount and a party to say it of.
  String? get _partyAfter {
    final figure = _figure;
    final party = _party;
    final sign = _kind.receivableSign;

    if (figure == null || party == null || sign == null) return null;

    final before = party.balance ?? '0.00';

    return sign > 0 ? addDecimals(before, figure) : subtractDecimals(before, figure);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final other = _other;
    final usesCategory = _isDebt && _counter == _Counter.category;
    final fixedId = widget.fixed.id;
    final otherId = usesCategory ? null : other?.id;

    // Which side is which, per operation — the server's table in StoreTreasuryOperationRequest.
    final (fromId, toId) = switch (_kind) {
      OperationKind.receivableReceipt || OperationKind.receivableCredit => (fixedId, otherId),
      OperationKind.receivablePayment || OperationKind.receivableCharge => (otherId, fixedId),
      _ => (fixedId, otherId),
    };

    setState(() {
      _saving = true;
      _refusal = null;
    });

    final failure = await widget.onSubmit(
      kind: _kind,
      amount: _figure!,
      notes: _notes.text.trim(),
      clientToken: _clientToken,
      fromAccountId: fromId,
      toAccountId: toId,
      categoryId: usesCategory ? _category?.id : null,
      correctsMovementId: widget.correctsMovementId,
    );

    if (!mounted) return;

    setState(() {
      _saving = false;
      _refusal = failure;
    });

    if (failure != null) {
      if (failure.hasErrorsBeyond(_rendered)) context.showFailure(failure);

      return;
    }

    Navigator.of(context).pop();
    context.showSuccess('تم تسجيل «${_kind.label}»');
  }

  /// The field the server names the other side by — so its refusal lands under it.
  String get _otherKey => switch (_kind) {
    OperationKind.receivablePayment || OperationKind.receivableCharge => 'from_account_id',
    _ => 'to_account_id',
  };

  String get _otherLabel => switch (_kind) {
    OperationKind.receivableReceipt => 'استُلم في حساب',
    OperationKind.receivablePayment => 'حُوِّل من حساب',
    OperationKind.reclassification => 'إلى ذمة',
    _ => 'الذمة المقابلة',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final quiet = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final party = _party;
    final after = _partyAfter;
    final canUseParty = widget.choices.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 8.h,
        bottom: context.keyboardInset + 16.h,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                _isCorrection ? _kind.label : '${_kind.label} — ${widget.fixed.name}',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4.h),
              Text(
                switch (_kind) {
                  OperationKind.receivableReceipt => 'اقتراض منهم أو استرداد ما لنا عندهم',
                  OperationKind.receivablePayment => 'إقراضهم أو تسديد ما علينا لهم',
                  OperationKind.receivableCharge => 'استحقاق لنا بلا حركة نقدية',
                  OperationKind.receivableCredit => 'استحقاق علينا بلا حركة نقدية',
                  _ =>
                    'المال وصل إلى طرف آخر وسُجّل في «${widget.fixed.name}». لا يُعدَّل الطلب ولا العربون.',
                },
                style: quiet,
              ),
              SizedBox(height: 20.h),

              if (_isDebt && widget.categories.isNotEmpty && canUseParty) ...[
                SegmentedButton<_Counter>(
                  key: const ValueKey('receivable-counter'),
                  segments: [
                    ButtonSegment(
                      value: _Counter.category,
                      label: Text(
                        _kind == OperationKind.receivableCharge ? 'تصنيف إيراد' : 'تصنيف مصروف',
                      ),
                    ),
                    const ButtonSegment(value: _Counter.party, label: Text('ذمة أخرى')),
                  ],
                  selected: {_counter},
                  onSelectionChanged: (selection) => setState(() => _counter = selection.first),
                ),
                SizedBox(height: 16.h),
              ],

              if (_isDebt && _counter == _Counter.category && widget.categories.isNotEmpty) ...[
                AppDropdown<ExpenseCategory>(
                  key: const ValueKey('receivable-category'),
                  value: _category,
                  items: widget.categories,
                  keyOf: (category) => category.id,
                  labelOf: (category) => category.name,
                  label: _kind == OperationKind.receivableCharge ? 'تصنيف الإيراد' : 'تصنيف المصروف',
                  prefixIcon: AppIcons.expense,
                  errorText: _refusal?.fieldError('category_id'),
                  onChanged: (category) => setState(() => _category = category),
                  validator: (category) => category == null ? 'التصنيف مطلوب' : null,
                ),
                SizedBox(height: 16.h),
              ] else
                ...[
                  AppDropdown<TreasuryAccount>(
                    key: const ValueKey('receivable-other-account'),
                    value: _other,
                    items: widget.choices,
                    keyOf: (account) => account.id,
                    labelOf: (account) => account.kind == AccountKind.payable
                        ? '${account.name} — ${receivableLabel(account.balance ?? '0', currency: account.currency)}'
                        : '${account.name} — ${treasuryMoney(account.balance ?? '0', currency: account.currency)}',
                    label: _otherLabel,
                    prefixIcon: AppIcons.treasury,
                    errorText: _refusal?.fieldError(_otherKey),
                    onChanged: (account) => setState(() => _other = account),
                    validator: (account) => account == null ? '$_otherLabel مطلوب' : null,
                  ),
                  SizedBox(height: 16.h),
                ],

              AppTextField(
                key: const ValueKey('receivable-amount'),
                controller: _amount,
                label: 'المبلغ',
                prefixIcon: AppIcons.payment,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.٫]'))],
                errorText: _refusal?.fieldError('amount'),
                validator: _validateAmount,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 16.h),

              AppTextField(
                key: const ValueKey('receivable-reason'),
                controller: _notes,
                label: 'سبب الحركة',
                prefixIcon: AppIcons.notes,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                errorText: _refusal?.fieldError('notes'),
                validator: (value) => (value ?? '').trim().isEmpty ? 'سبب الحركة مطلوب' : null,
              ),
              if (_refusal?.fieldError('corrects_movement_id') case final error?)
                TreasuryFieldError(error),
              SizedBox(height: 16.h),

              if (party != null)
                Container(
                  key: const ValueKey('receivable-preview'),
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('رصيد ذمة ${party.name}', style: quiet),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Text(
                            receivableLabel(party.balance ?? '0', currency: party.currency),
                            style: context.textTheme.bodyLarge?.copyWith(
                              color: receivableTone(context, party.balance ?? '0'),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: const Text('←'),
                          ),
                          Expanded(
                            child: Text(
                              after == null
                                  ? '—'
                                  : receivableLabel(after, currency: party.currency),
                              key: const ValueKey('receivable-preview-after'),
                              style: context.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: after == null ? null : receivableTone(context, after),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 24.h),

              AppButton(
                key: const ValueKey('receivable-submit'),
                label: 'حفظ',
                isLoading: _saving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
