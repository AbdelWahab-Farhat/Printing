import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/uuid.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/models/return_draft.dart';
import 'package:dayaa/features/purchase_orders/models/return_refund_preview.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/return_to_vendor_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/return_to_vendor_parts.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart'
    show ReturnCashRefund;
import 'package:dayaa/features/treasury/models/treasury_models.dart' show Currency;
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_picker.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart'
    show withCurrency;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Handing goods back to the vendor: «إرجاع للمورد». Spec §11.
///
/// **It asks only what this return needs.** Goods first; the money once a quantity is typed; the
/// bill's costs, the fund's loss and the vendor's cash each only where there is one. The confirm
/// button stays in reach and names what goes back.
///
/// **A refusal keeps the page, with everything typed**: the server's sentence, such as «only 12
/// left on this arrival», has to land in front of the person who is still deciding.
///
/// Pops with `true` once the return went through, and with null when the person backed out.
class ReturnToVendorPage extends StatelessWidget {
  const ReturnToVendorPage({required this.order, super.key});

  final PurchaseOrder order;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReturnToVendorCubit>(
      create: (_) {
        final cubit = sl<ReturnToVendorCubit>(param1: order.id);
        unawaited(cubit.load());

        return cubit;
      },
      child: _ReturnToVendorView(order: order),
    );
  }
}

class _ReturnToVendorView extends StatelessWidget {
  const _ReturnToVendorView({required this.order});

  final PurchaseOrder order;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReturnToVendorCubit>();

    return BlocConsumer<ReturnToVendorCubit, ReturnToVendorState>(
      listenWhen: (_, state) => state is ReturnToVendorReturned,
      listener: (context, _) => context.pop(true),
      builder: (context, state) {
        Widget form(
          PurchaseOrderReturnables returnables, {
          Failure? refusal,
          bool isBusy = false,
        }) => _ReturnForm(
          order: order,
          returnables: returnables,
          refusal: refusal,
          isBusy: isBusy,
          onConfirm: cubit.submit,
        );

        return PopScope(
          // Held while the request is in flight: leaving now would leave the person with no idea
          // whether the goods went back or not.
          canPop: state is! ReturnToVendorSending,
          child: Scaffold(
            appBar: AppBar(title: const Text('إرجاع للمورد')),
            body: switch (state) {
              ReturnToVendorLoading() => const Center(child: CircularProgressIndicator()),
              ReturnToVendorUnavailable(:final failure) => _Unavailable(
                message: failure.message,
                onRetry: cubit.load,
              ),
              ReturnToVendorReady(:final returnables, :final refusal) => form(
                returnables,
                refusal: refusal,
              ),
              ReturnToVendorSending(:final returnables) ||
              ReturnToVendorReturned(:final returnables) => form(returnables, isBusy: true),
            },
          ),
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 48.sp, color: context.colorScheme.error),
            SizedBox(height: 16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 20.h),
            AppButton.outlined(
              label: 'إعادة المحاولة',
              icon: AppIcons.refresh,
              onPressed: () => unawaited(onRetry()),
            ),
          ],
        ),
      ),
    );
  }
}

/// The questions, and the button under them. It holds what is typed; the cubit sends.
class _ReturnForm extends StatefulWidget {
  const _ReturnForm({
    required this.order,
    required this.returnables,
    required this.refusal,
    required this.isBusy,
    required this.onConfirm,
  });

  final PurchaseOrder order;
  final PurchaseOrderReturnables returnables;

  /// The server's answer to the last try.
  final Failure? refusal;
  final bool isBusy;
  final Future<void> Function(ReturnDraft draft) onConfirm;

  @override
  State<_ReturnForm> createState() => _ReturnFormState();
}

class _ReturnFormState extends State<_ReturnForm> {
  static const _itemPrice = 'item_price';
  static const _sharedCosts = 'with_cost_share';
  static const _custom = 'custom';

  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _amount = TextEditingController();
  final _quantities = <int, TextEditingController>{};

  /// Made once, here: every retry of this page's confirm carries the same token.
  final _clientToken = uuidV4();

  late ReturnableWarehouse _warehouse = widget.returnables.warehouses.isEmpty
      ? const ReturnableWarehouse(id: 0, name: '')
      : widget.returnables.warehouses.firstWhere(
          (warehouse) => warehouse.id == widget.order.warehouseId,
          orElse: () => widget.returnables.warehouses.first,
        );

  /// «مبلغ آخر»: the vendor gives back a figure somebody typed.
  bool _isCustom = false;

  /// The switch under the figure. It outlives a visit to «مبلغ آخر».
  bool _withCostShare = false;

  /// Who takes the loss on the fund's goods if the vendor gives back less than they cost.
  static const _onFund = 'fund';
  static const _onCompany = 'company';
  String _lossBorneBy = _onFund;

  /// «استلمته الآن»: the vendor's cash is taken in with the return. Off is «ليس بعد».
  bool _cashNow = false;

  /// Cash: the vendor is usually standing there handing it back with the goods.
  PaymentMethod _cashMethod = PaymentMethod.cash;
  int? _cashAccountId;
  String? _cashAccountMissing;
  final _cashAmount = TextEditingController();
  final _cashReference = TextEditingController();

  /// Once the person types an amount it is theirs; until then it follows the cash due.
  bool _cashAmountTyped = false;

  bool _noQuantity = false;

  /// Where a press on the button scrolls to when an answer is missing.
  final _goods = GlobalKey();
  final _drawer = GlobalKey();

  @override
  void dispose() {
    _reason.dispose();
    _amount.dispose();
    _cashAmount.dispose();
    _cashReference.dispose();
    for (final controller in _quantities.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controller(int itemId) =>
      _quantities.putIfAbsent(itemId, TextEditingController.new);

  static String _normal(String input) =>
      Validators.toWesternDigits(input.trim()).replaceAll(',', '.');

  static double _number(String input) => double.tryParse(_normal(input)) ?? 0;

  List<ReturnableLine> get _open => [
    for (final line in _warehouse.lines)
      if (!line.isFunded) line,
  ];

  /// What was typed, line by line, capped at what can go back — for the preview only.
  List<({ReturnableLine line, String quantity})> get _typed {
    return [
      for (final line in _open)
        if (_number(_controller(line.purchaseOrderItemId).text) > 0)
          (
            line: line,
            quantity:
                _number(_controller(line.purchaseOrderItemId).text) >
                    _number(line.returnableQuantity)
                ? line.returnableQuantity
                : _controller(line.purchaseOrderItemId).text,
          ),
    ];
  }

  /// Whether any of the fund's goods are going back — what makes the loss worth asking about.
  bool get _returnsFundGoods => _typed.any((typed) => typed.line.isFundLine);

  bool get _inDollars => widget.order.currency == Currency.usd;

  /// Dollars sit in a cash box or a bank alone, so those are the two ways to take them.
  List<PaymentMethod> get _cashMethods => _inDollars
      ? const [PaymentMethod.bankTransfer, PaymentMethod.cash]
      : PaymentMethod.selectable;

  /// Cash has no reference to write down; a transfer does.
  bool get _asksReference => _cashMethod == PaymentMethod.bankTransfer;

  bool get _canTakeCash =>
      sl.isRegistered<Session>() && sl<Session>().can(AppPermission.recordVendorPayments);

  ReturnRefundPreview get _preview => ReturnRefundPreview.of(
    lines: _typed,
    refundCap: widget.returnables.refundCap,
    unbilledValue: widget.returnables.unbilledValue,
  );

  /// The switch is offered only where it moves the figure, and counts only while it is offered.
  String get _mode {
    if (_isCustom) return _custom;

    return _withCostShare && _number(_preview.costShare) > 0 ? _sharedCosts : _itemPrice;
  }

  /// The refund this return comes to, as the server will reckon it.
  String get _refund => switch (_mode) {
    _custom => _number(_amount.text) > 0 ? _normal(_amount.text) : '0',
    _sharedCosts => _preview.withCostShare,
    _ => _preview.itemPrice,
  };

  bool get _hasBadQuantity => _open.any(
    (line) => returnQuantityError(line, _controller(line.purchaseOrderItemId).text) != null,
  );

  /// «إرجاع ٢٠ كجم للمورد». Kilos and pieces do not add up, so a mix names no figure.
  String get _confirmLabel {
    final units = {for (final typed in _typed) _itemOf(typed.line.purchaseOrderItemId)?.unitLabel};
    final unit = units.length == 1 ? units.single : null;
    if (unit == null || _hasBadQuantity) return 'إرجاع للمورد';

    final total = ReturnRefundPreview.totalQuantity(_typed.map((typed) => typed.quantity));

    return 'إرجاع ${PurchaseLineUnit(unit).amount(groupedDecimal(total))} للمورد';
  }

  /// The cash this return leaves the vendor owing back, or null when none can be taken now:
  /// nothing due, an order that does not count, or a person who may not record vendor payments.
  String? get _cashDue {
    if (!_canTakeCash) return null;

    final due = ReturnRefundPreview.cashDueAfter(
      remaining: widget.returnables.remaining,
      refund: _refund,
    );

    return due == null || _number(due) <= 0 ? null : due;
  }

  /// After anything that moves the refund: the amount box follows the due until typed in.
  void _followDue() {
    if (_cashAmountTyped) return;

    _cashAmount.text = _cashDue ?? '';
  }

  void _changed(VoidCallback change) => setState(() {
    change();
    _followDue();
  });

  /// Brings the first missing answer on screen: the button is always in reach, so it is often
  /// pressed with the empty box scrolled away. After the frame, once the message has its line.
  void _reveal(BuildContext? Function() target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final found = mounted ? target() : null;
      if (found == null || !found.mounted) return;

      unawaited(
        Scrollable.ensureVisible(
          found,
          alignment: 0.5,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
        ),
      );
    });
  }

  void _submit() {
    final invalid = _formKey.currentState?.validateGranularly() ?? const {};
    final quantities = <int, String>{
      for (final line in _open)
        if (_number(_controller(line.purchaseOrderItemId).text) > 0)
          line.purchaseOrderItemId: _normal(_controller(line.purchaseOrderItemId).text),
    };

    final cashDue = _cashDue;
    final takesCash = _cashNow && cashDue != null;
    final accountMissing = takesCash && _cashAccountId == null
        ? 'اختر الدرج الذي دخل إليه المبلغ'
        : null;

    setState(() {
      _noQuantity = quantities.isEmpty;
      _cashAccountMissing = accountMissing;
    });

    if (quantities.isEmpty || _hasBadQuantity) return _reveal(() => _goods.currentContext);
    if (accountMissing != null) return _reveal(() => _drawer.currentContext);
    if (invalid.isNotEmpty) return _reveal(() => invalid.first.context);

    final reference = _cashReference.text.trim();

    unawaited(
      widget.onConfirm(
        ReturnDraft(
          warehouseId: _warehouse.id,
          quantities: quantities,
          refundMode: _mode,
          amount: _mode == _custom ? _normal(_amount.text) : null,
          reason: _reason.text.trim(),
          clientToken: _clientToken,
          cashRefund: takesCash
              ? ReturnCashRefund(
                  method: _cashMethod.wire,
                  accountId: _cashAccountId!,
                  amount: _normal(_cashAmount.text),
                  reference: _asksReference && reference.isNotEmpty ? reference : null,
                )
              : null,
          lossBorneBy: _returnsFundGoods ? _lossBorneBy : null,
        ),
      ),
    );
  }

  /// `'1100.00'` → `'1,100.00'`: the cents stay, which `groupedDecimal` would trim.
  static String _money(String figure) {
    final parts = figure.split('.');

    return '${groupedDecimal(parts.first)}.${parts.last}';
  }

  /// A figure of two decimals with the order's currency.
  String _priced(String figure) => withCurrency(_money(figure), widget.order.currency);

  PurchaseOrderItem? _itemOf(int id) {
    for (final item in widget.order.items) {
      if (item.id == id) return item;
    }

    return null;
  }

  Widget _note(String text, {Key? key}) => Text(
    text,
    key: key,
    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
  );

  void _pickWarehouse(ReturnableWarehouse? picked) {
    if (picked == null) return;
    // Boxes belong to one warehouse's layers: carrying a typed 20 over would return 20 from a
    // shelf nobody looked at.
    for (final controller in _quantities.values) {
      controller.clear();
    }
    // Cleared boxes move the refund, so the cash amount follows it.
    _changed(() => _warehouse = picked);
  }

  void _returnEverything() => _changed(() {
    for (final line in _open) {
      _controller(line.purchaseOrderItemId).text = trimDecimals(line.returnableQuantity);
    }
    _noQuantity = false;
  });

  /// Which shelf, and its lines.
  Widget _goodsSection() {
    final scheme = context.colorScheme;
    final warehouses = widget.returnables.warehouses;

    return Column(
      key: _goods,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warehouses.length > 1)
          AppDropdown<ReturnableWarehouse>(
            key: const Key('return-warehouse'),
            value: _warehouse,
            items: warehouses,
            keyOf: (warehouse) => warehouse.id,
            labelOf: (warehouse) => warehouse.name,
            label: 'المخزن',
            prefixIcon: AppIcons.warehouse,
            onChanged: _pickWarehouse,
          ),
        if (_warehouse.lines.isEmpty)
          Text(
            'لا شيء من هذا الأمر متاح للإرجاع',
            style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        if (_open.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: warehouses.length == 1
                    ? Text(
                        'من ${_warehouse.name}',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              TextButton(
                key: const Key('return-all'),
                onPressed: _returnEverything,
                child: const Text('إرجاع الكل'),
              ),
            ],
          ),
        for (final line in _warehouse.lines)
          ReturnLineRow(
            key: ValueKey('${_warehouse.id}-${line.purchaseOrderItemId}'),
            line: line,
            item: _itemOf(line.purchaseOrderItemId),
            controller: _controller(line.purchaseOrderItemId),
            onChanged: () => _changed(() => _noQuantity = false),
          ),
        if (_noQuantity)
          Text(
            'اكتب كمية لصنف واحد على الأقل',
            key: const Key('return-no-quantity'),
            style: context.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
      ],
    );
  }

  Widget _refundSection() {
    final preview = _preview;
    final capped = _mode == _sharedCosts ? preview.withCostShareCapped : preview.itemPriceCapped;

    return ReturnRefundCard(
      amount: _isCustom ? '' : _priced(_refund),
      isCustom: _isCustom,
      onCustomToggled: () => _changed(() => _isCustom = !_isCustom),
      costShare: _number(preview.costShare) > 0 ? _priced(preview.costShare) : null,
      withCostShare: _withCostShare,
      onCostShareChanged: (value) => _changed(() => _withCostShare = value),
      capNote: capped
          ? 'المتبقي من فاتورة المورد ${_priced(widget.returnables.refundCap)}، ولا يُسترد أكثر منه'
          : null,
      unbilledNote: _number(preview.unbilled) > 0
          ? 'بضاعة زائدة بقيمة ${_priced(preview.unbilled)} لم يحسبها المورد عليك، فلا يردّ ثمنها'
          : null,
      customField: AppTextField(
        key: const Key('return-amount'),
        controller: _amount,
        label: 'المبلغ (${widget.order.currency.label})',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [returnFigureInput],
        onChanged: (_) => _changed(() {}),
        validator: (value) => _number(value ?? '') > 0 ? null : 'اكتب المبلغ الذي يردّه المورد',
      ),
    );
  }

  /// Asked without a figure: the goods' cost is known only once the server has drawn them, so the
  /// loss itself shows in the returns list afterwards.
  Widget _lossSection() => ReturnChoice<String>(
    question: 'إن خسرت بضاعة الصندوق، من يتحمّل؟',
    options: const [
      (_onFund, 'الصندوق', 'return-loss-fund'),
      (_onCompany, 'الشركة', 'return-loss-company'),
    ],
    selected: _lossBorneBy,
    onChanged: (bearer) => setState(() => _lossBorneBy = bearer),
  );

  /// Where the refund goes: off what is still owed, and the rest in cash, now or later.
  List<Widget> _settlement() {
    final remaining = widget.returnables.remaining;
    final offDebt = ReturnRefundPreview.offDebtOf(remaining: remaining, refund: _refund);
    final due = _cashDue;

    return [
      if (offDebt != null && _number(offDebt) > 0)
        _note('يُخصم ${_priced(offDebt)} من المستحق للمورد', key: const Key('return-off-debt')),
      if (due != null) _cashSection(due),
    ];
  }

  Widget _cashSection(String due) {
    final owedBefore = widget.returnables.remaining ?? '';
    // The whole refund needs no figure of its own: it is on the card above.
    final question = _number(due) == _number(_refund)
        ? 'هل استلمت المبلغ؟'
        : 'هل استلمت ${_priced(due)}؟';
    final typed = _number(_cashAmount.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReturnChoice<bool>(
          question: question,
          options: const [
            (false, 'ليس بعد', 'return-cash-later'),
            (true, 'استلمته الآن', 'return-cash-now'),
          ],
          selected: _cashNow,
          onChanged: (now) => _changed(() => _cashNow = now),
        ),
        if (owedBefore.startsWith('-')) ...[
          SizedBox(height: 8.h),
          _note('منها ${_priced(unsigned(owedBefore))} باقية على المورد من قبل'),
        ],
        SizedBox(height: _cashNow ? 12.h : 8.h),
        if (!_cashNow)
          _note('يبقى على المورد، وتسجّله لاحقًا من دفعات المورد')
        else ...[
          _howAndWhere(),
          SizedBox(height: 12.h),
          _cashAmountRow(due),
          if (typed > 0 && typed < _number(due)) ...[
            SizedBox(height: 4.h),
            _note('الباقي على المورد، وتسجّله لاحقًا من دفعات المورد'),
          ],
          if (_asksReference) ...[
            SizedBox(height: 12.h),
            AppTextField(
              key: const Key('return-cash-reference'),
              controller: _cashReference,
              label: 'رقم المرجع (اختياري)',
              prefixIcon: AppIcons.tag,
              errorText: widget.refusal?.fieldError('cash_refund.reference'),
            ),
          ],
        ],
      ],
    );
  }

  Widget _howAndWhere() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 9,
          child: AppDropdown<PaymentMethod>(
            key: const Key('return-cash-method'),
            value: _cashMethod,
            items: _cashMethods,
            labelOf: (method) => method.label,
            label: 'الطريقة',
            errorText: widget.refusal?.fieldError('cash_refund.method'),
            onChanged: (method) {
              if (method == null) return;

              setState(() {
                _cashMethod = method;
                // A drawer picked for cash does not take a transfer.
                _cashAccountId = null;
              });
            },
          ),
        ),
        SizedBox(width: 10.w),
        // Wider: drawers carry people's names, and an icon.
        Expanded(
          key: _drawer,
          flex: 11,
          child: TreasuryAccountPicker(
            key: const Key('return-cash-account'),
            method: _cashMethod.wire,
            incoming: true,
            value: _cashAccountId,
            currency: _inDollars ? Currency.usd : null,
            unsetLabel: _inDollars ? 'اختر حساب الدولار' : 'اختر الدرج',
            errorText:
                _cashAccountMissing ??
                widget.refusal?.fieldError('cash_refund.treasury_account_id'),
            onChanged: (id) => setState(() {
              _cashAccountId = id;
              _cashAccountMissing = null;
            }),
          ),
        ),
      ],
    );
  }

  Widget _cashAmountRow(String due) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'المبلغ المستلم (${widget.order.currency.label})',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        SizedBox(
          width: 180.w,
          child: Semantics(
            label: 'المبلغ المستلم',
            child: AppTextField(
              key: const Key('return-cash-amount'),
              controller: _cashAmount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [returnFigureInput],
              errorText: widget.refusal?.fieldError('cash_refund.amount'),
              onChanged: (_) => setState(() => _cashAmountTyped = true),
              validator: (value) {
                final typed = _number(value ?? '');
                if (typed <= 0) return 'المبلغ يجب أن يكون أكبر من صفر';
                if (typed > _number(due)) return 'أكثر من المستحق من المورد';

                return null;
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _reasonSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ReturnSectionTitle('سبب الإرجاع'),
        SizedBox(height: 8.h),
        Semantics(
          label: 'سبب الإرجاع',
          child: AppTextField(
            key: const Key('return-reason'),
            controller: _reason,
            hint: 'مثل: لون الطباعة خطأ',
            minLines: 1,
            maxLines: 3,
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) return 'سبب الإرجاع مطلوب';
              if (text.length < 3) return 'سبب الإرجاع قصير جداً';
              if (text.length > 500) return 'سبب الإرجاع طويل جداً';

              return null;
            },
          ),
        ),
      ],
    );
  }

  /// Always in sight, with the server's refusal right above it.
  Widget _footer() {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: 16.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.refusal case final failure?) ...[
                ReturnRefusal(failure: failure),
                SizedBox(height: 12.h),
              ],
              AppButton(
                key: const Key('return-confirm'),
                label: _confirmLabel,
                isLoading: widget.isBusy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
      Text(
        '${widget.order.vendorName}، أمر الشراء ${widget.order.id}',
        style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
      _goodsSection(),
      if (_typed.isNotEmpty) ...[
        _refundSection(),
        if (_returnsFundGoods) _lossSection(),
        ..._settlement(),
      ],
      _reasonSection(),
    ];

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, section) in sections.indexed) ...[
                    // The order's line belongs to the goods under it.
                    if (index > 0) SizedBox(height: index == 1 ? 8.h : 24.h),
                    section,
                  ],
                ],
              ),
            ),
          ),
          _footer(),
        ],
      ),
    );
  }
}
