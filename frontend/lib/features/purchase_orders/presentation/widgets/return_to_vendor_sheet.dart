import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/uuid.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart'
    show ReturnCashRefund;
import 'package:dayaa/features/treasury/models/treasury_models.dart'
    show Currency;
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_picker.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart'
    show withCurrency;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the sheet hands back to the screen: the whole return, ready to post.
///
/// [quantities] is keyed by the order line's id and holds only lines somebody typed into, in
/// western digits. [amount] is set for the `custom` mode alone. [clientToken] is made once when
/// the sheet opens, so a double tap on the confirm button is one return on the server.
/// [cashRefund] is set when the vendor's cash comes back now («الآن»), and null for «لاحقاً».
/// [lossBorneBy] is `fund` or `company`, and null when none of the fund's goods go back.
class ReturnDraft {
  const ReturnDraft({
    required this.warehouseId,
    required this.quantities,
    required this.refundMode,
    required this.reason,
    required this.clientToken,
    this.amount,
    this.cashRefund,
    this.lossBorneBy,
  });

  final int warehouseId;
  final Map<int, String> quantities;

  /// `item_price`, `with_cost_share` or `custom`.
  final String refundMode;
  final String? amount;
  final String reason;
  final String clientToken;
  final ReturnCashRefund? cashRefund;
  final String? lossBorneBy;
}

/// What the two computed refund modes would pay, worked out with the server's rounding.
///
/// **Per line, then summed** — `round2(qty × unit_price)` and `round2(qty × (unit_price +
/// unit_cost_share))` — never rounded once over the total, or the preview and the server would
/// disagree by a cent on a long order. Done on scaled integers, not doubles: a quantity at three
/// decimals times a share at eight is exactly the case where a float drifts. The server's figure
/// stays authoritative; this only keeps the person from being surprised by it.
class ReturnRefundPreview {
  const ReturnRefundPreview._({
    required this.itemPrice,
    required this.withCostShare,
    required this.capBites,
  });

  /// Both modes are capped at what the vendor's bill can still hand back.
  final String itemPrice;
  final String withCostShare;

  /// Whether the cap lowered either computed figure — said under the options.
  final bool capBites;

  /// [lines] pairs each returnable line with the quantity as typed (any digits, `,` or `.`).
  factory ReturnRefundPreview.of({
    required List<({ReturnableLine line, String quantity})> lines,
    required String refundCap,
  }) {
    var itemCents = BigInt.zero;
    var shareCents = BigInt.zero;

    for (final (:line, :quantity) in lines) {
      final qty = _scaled(quantity, 3);
      if (qty <= BigInt.zero) continue;

      final price = _scaled(line.unitPrice, 8);
      final share = _scaled(line.unitCostShare, 8);

      itemCents += _roundToCents(qty * price);
      shareCents += _roundToCents(qty * (price + share));
    }

    final cap = _scaled(refundCap, 2);
    final cappedItem = itemCents > cap ? cap : itemCents;
    final cappedShare = shareCents > cap ? cap : shareCents;

    return ReturnRefundPreview._(
      itemPrice: _cents(cappedItem),
      withCostShare: _cents(cappedShare),
      capBites: itemCents > cap || shareCents > cap,
    );
  }

  /// The cash a return of [refund] leaves the vendor owing back: `max(0, refund - remaining)`.
  /// [remaining] is the order's figure before the return and may already be negative. Null when
  /// the order does not count, so no cash can be due on it.
  static String? cashDueAfter({
    required String? remaining,
    required String refund,
  }) {
    if (remaining == null) return null;

    final trimmed = remaining.trim();
    final negative = trimmed.startsWith('-');
    final owed = _scaled(negative ? trimmed.substring(1) : trimmed, 2);
    final due = _scaled(refund, 2) - (negative ? -owed : owed);

    return _cents(due > BigInt.zero ? due : BigInt.zero);
  }

  /// `qty (3 dp) × price (8 dp)` is at 11 decimals; two are kept, half up.
  static BigInt _roundToCents(BigInt value) {
    final unit = BigInt.from(10).pow(9);

    return (value + unit ~/ BigInt.two) ~/ unit;
  }

  static String _cents(BigInt cents) {
    final text = cents.toString().padLeft(3, '0');

    return '${text.substring(0, text.length - 2)}.${text.substring(text.length - 2)}';
  }

  /// [input] as an integer at [scale] decimals; extra decimals are cut and junk reads as zero.
  static BigInt _scaled(String input, int scale) {
    final clean = Validators.toWesternDigits(input.trim()).replaceAll(',', '.');
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(clean) ||
        clean.isEmpty ||
        clean == '.') {
      return BigInt.zero;
    }

    final parts = clean.split('.');
    final whole = parts.first.isEmpty ? '0' : parts.first;
    final fraction = parts.length > 1 ? parts[1] : '';
    final padded = fraction.padRight(scale, '0').substring(0, scale);

    return BigInt.parse('$whole$padded');
  }
}

/// Handing goods back to the vendor — «إرجاع للمورد». Spec §11.
///
/// **It sends through [onConfirm] and stays open on a refusal**, like the reverse-receipt sheet:
/// the server's sentence — «only 12 left on this arrival» — has to land in front of the person who
/// is still deciding, not on a snackbar behind a closed sheet.
///
/// Returns `true` once the return went through, and null when the person backed out.
Future<bool?> showReturnToVendorSheet({
  required BuildContext context,
  required PurchaseOrder order,
  required PurchaseOrderReturnables returnables,
  required Future<Failure?> Function(ReturnDraft draft) onConfirm,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Off: a tap outside would throw away typed quantities and, after a refusal, the only copy
    // of the server's explanation.
    isDismissible: false,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => _ReturnToVendorSheet(
      order: order,
      returnables: returnables,
      onConfirm: onConfirm,
    ),
  );
}

class _ReturnToVendorSheet extends StatefulWidget {
  const _ReturnToVendorSheet({
    required this.order,
    required this.returnables,
    required this.onConfirm,
  });

  final PurchaseOrder order;
  final PurchaseOrderReturnables returnables;
  final Future<Failure?> Function(ReturnDraft draft) onConfirm;

  @override
  State<_ReturnToVendorSheet> createState() => _ReturnToVendorSheetState();
}

class _ReturnToVendorSheetState extends State<_ReturnToVendorSheet> {
  static const _itemPrice = 'item_price';
  static const _withCostShare = 'with_cost_share';
  static const _custom = 'custom';

  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _amount = TextEditingController();
  final _quantities = <int, TextEditingController>{};

  /// Made once, here: every retry of this sheet's confirm carries the same token.
  final _clientToken = uuidV4();

  late ReturnableWarehouse _warehouse = widget.returnables.warehouses.isEmpty
      ? const ReturnableWarehouse(id: 0, name: '')
      : widget.returnables.warehouses.firstWhere(
          (warehouse) => warehouse.id == widget.order.warehouseId,
          orElse: () => widget.returnables.warehouses.first,
        );

  String _mode = _itemPrice;

  /// Who takes the loss on the fund's goods if the vendor gives back less than they cost.
  static const _onFund = 'fund';
  static const _onCompany = 'company';
  String _lossBorneBy = _onFund;

  /// «الآن»: the vendor's cash is taken in with the return. Off is «لاحقاً», today's flow.
  bool _cashNow = false;

  /// Cash: the vendor is usually standing there handing it back with the goods.
  PaymentMethod _cashMethod = PaymentMethod.cash;
  int? _cashAccountId;
  String? _cashAccountMissing;
  final _cashAmount = TextEditingController();
  final _cashReference = TextEditingController();

  /// Once the person types an amount it is theirs; until then it follows the cash due.
  bool _cashAmountTyped = false;

  bool _isSending = false;
  bool _noQuantity = false;
  Failure? _failure;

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

  bool get _canTakeCash =>
      sl.isRegistered<Session>() &&
      sl<Session>().can(AppPermission.recordVendorPayments);

  /// The refund this return comes to, as the server will reckon it.
  String get _refund {
    if (_mode == _custom) {
      return _number(_amount.text) > 0 ? _normal(_amount.text) : '0';
    }

    final preview = ReturnRefundPreview.of(
      lines: _typed,
      refundCap: widget.returnables.refundCap,
    );

    return _mode == _withCostShare ? preview.withCostShare : preview.itemPrice;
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

  Future<void> _submit() async {
    if (_isSending) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    final quantities = <int, String>{
      for (final line in _open)
        if (_number(_controller(line.purchaseOrderItemId).text) > 0)
          line.purchaseOrderItemId: _normal(
            _controller(line.purchaseOrderItemId).text,
          ),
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
    if (!formValid || quantities.isEmpty || accountMissing != null) return;

    final reference = _cashReference.text.trim();

    setState(() {
      _isSending = true;
      _failure = null;
    });

    final failure = await widget.onConfirm(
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
                reference: reference.isEmpty ? null : reference,
              )
            : null,
        lossBorneBy: _returnsFundGoods ? _lossBorneBy : null,
      ),
    );

    if (!mounted) return;

    if (failure != null) {
      setState(() {
        _isSending = false;
        _failure = failure;
      });

      return;
    }

    Navigator.of(context).pop(true);
  }

  /// «الصندوق / الشركة». Asked without a figure: the goods' cost is known only once the server
  /// has drawn them, so the loss itself shows in the returns list afterwards.
  Widget _lossSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'إن قلّ المبلغ عن تكلفة بضاعة الصندوق، فالخسارة على:',
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          children: [
            for (final (bearer, label) in const [
              (_onFund, 'الصندوق'),
              (_onCompany, 'الشركة'),
            ])
              ChoiceChip(
                key: Key('return-loss-$bearer'),
                label: Text(label),
                selected: _lossBorneBy == bearer,
                onSelected: (_) => setState(() => _lossBorneBy = bearer),
              ),
          ],
        ),
      ],
    );
  }

  /// «لاحقاً / الآن» for the vendor's cash, and with «الآن» how and where it came in.
  Widget _cashSection(BuildContext context, String due) {
    final currency = widget.order.currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'المستحق نقداً من المورد: ${withCurrency(_money(due), currency)}',
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          children: [
            ChoiceChip(
              key: const Key('return-cash-later'),
              label: const Text('لاحقاً'),
              selected: !_cashNow,
              onSelected: (_) => setState(() => _cashNow = false),
            ),
            ChoiceChip(
              key: const Key('return-cash-now'),
              label: const Text('الآن'),
              selected: _cashNow,
              onSelected: (_) => _changed(() => _cashNow = true),
            ),
          ],
        ),
        if (_cashNow) ...[
          SizedBox(height: 12.h),
          AppDropdown<PaymentMethod>(
            key: const Key('return-cash-method'),
            value: _cashMethod,
            items: _cashMethods,
            labelOf: (method) => method.label,
            label: 'طريقة الاسترداد',
            prefixIcon: AppIcons.payment,
            errorText: _failure?.fieldError('cash_refund.method'),
            onChanged: (method) {
              if (method == null) return;

              setState(() {
                _cashMethod = method;
                // A drawer picked for cash does not take a transfer.
                _cashAccountId = null;
              });
            },
          ),
          SizedBox(height: 12.h),
          TreasuryAccountPicker(
            key: const Key('return-cash-account'),
            method: _cashMethod.wire,
            incoming: true,
            value: _cashAccountId,
            currency: _inDollars ? Currency.usd : null,
            unsetLabel: _inDollars ? 'اختر حساب الدولار' : 'اختر الدرج',
            errorText:
                _cashAccountMissing ??
                _failure?.fieldError('cash_refund.treasury_account_id'),
            onChanged: (id) => setState(() {
              _cashAccountId = id;
              _cashAccountMissing = null;
            }),
          ),
          SizedBox(height: 12.h),
          AppTextField(
            key: const Key('return-cash-amount'),
            controller: _cashAmount,
            label: 'المبلغ المستلم الآن (${currency.label})',
            prefixIcon: AppIcons.payment,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]')),
            ],
            errorText: _failure?.fieldError('cash_refund.amount'),
            onChanged: (_) => _cashAmountTyped = true,
            validator: (value) {
              final typed = _number(value ?? '');
              if (typed <= 0) return 'المبلغ يجب أن يكون أكبر من صفر';
              if (typed > _number(due)) return 'أكثر من المستحق من المورد';

              return null;
            },
          ),
          SizedBox(height: 4.h),
          Text(
            'ما يبقى يُسترد لاحقاً من قسم دفعات المورد',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.outline,
            ),
          ),
          SizedBox(height: 12.h),
          AppTextField(
            key: const Key('return-cash-reference'),
            controller: _cashReference,
            label: 'رقم المرجع (اختياري)',
            prefixIcon: AppIcons.tag,
            errorText: _failure?.fieldError('cash_refund.reference'),
          ),
        ],
      ],
    );
  }

  /// `'1100.00'` → `'1,100.00'`: the cents stay, which `groupedDecimal` would trim.
  static String _money(String figure) {
    final parts = figure.split('.');

    return '${groupedDecimal(parts.first)}.${parts.last}';
  }

  PurchaseOrderItem? _itemOf(int id) {
    for (final item in widget.order.items) {
      if (item.id == id) return item;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final warehouses = widget.returnables.warehouses;
    final preview = ReturnRefundPreview.of(
      lines: _typed,
      refundCap: widget.returnables.refundCap,
    );
    final currency = widget.order.currency;

    return Padding(
      padding: EdgeInsets.only(bottom: context.keyboardInset),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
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
                  'إرجاع للمورد — أمر الشراء ${widget.order.id}',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  widget.order.vendorName,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 16.h),
                if (warehouses.length > 1) ...[
                  AppDropdown<ReturnableWarehouse>(
                    key: const Key('return-warehouse'),
                    value: _warehouse,
                    items: warehouses,
                    keyOf: (warehouse) => warehouse.id,
                    labelOf: (warehouse) => warehouse.name,
                    label: 'المخزن',
                    prefixIcon: AppIcons.warehouse,
                    onChanged: (picked) {
                      if (picked == null) return;
                      // Boxes belong to one warehouse's layers: carrying a typed 20 over would
                      // return 20 from a shelf nobody looked at.
                      for (final controller in _quantities.values) {
                        controller.clear();
                      }
                      // Cleared boxes move the refund, so the cash amount follows it.
                      _changed(() => _warehouse = picked);
                    },
                  ),
                  SizedBox(height: 12.h),
                ] else if (warehouses.length == 1) ...[
                  Text(
                    'المخزن: ${_warehouse.name}',
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],
                if (_warehouse.lines.isEmpty)
                  Text(
                    'لا شيء من هذا الأمر متاح للإرجاع',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                for (final line in _warehouse.lines) ...[
                  _LineBox(
                    key: ValueKey(
                      '${_warehouse.id}-${line.purchaseOrderItemId}',
                    ),
                    line: line,
                    item: _itemOf(line.purchaseOrderItemId),
                    controller: _controller(line.purchaseOrderItemId),
                    onChanged: () => _changed(() => _noQuantity = false),
                  ),
                  SizedBox(height: 8.h),
                ],
                if (_noQuantity)
                  Text(
                    'اكتب كمية لصنف واحد على الأقل',
                    key: const Key('return-no-quantity'),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                Divider(height: 28.h),
                Text(
                  'المبلغ المسترد',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8.h),
                _ModeRow(
                  mode: _itemPrice,
                  label: 'سعر الصنف',
                  amount: withCurrency(_money(preview.itemPrice), currency),
                  selected: _mode == _itemPrice,
                  onTap: () => _changed(() => _mode = _itemPrice),
                ),
                _ModeRow(
                  mode: _withCostShare,
                  label: 'سعر الصنف + حصته من تكاليف الفاتورة',
                  amount: withCurrency(_money(preview.withCostShare), currency),
                  selected: _mode == _withCostShare,
                  onTap: () => _changed(() => _mode = _withCostShare),
                ),
                _ModeRow(
                  mode: _custom,
                  label: 'مبلغ آخر',
                  selected: _mode == _custom,
                  onTap: () => _changed(() => _mode = _custom),
                ),
                if (_mode == _custom) ...[
                  SizedBox(height: 8.h),
                  AppTextField(
                    key: const Key('return-amount'),
                    controller: _amount,
                    label: 'المبلغ المسترد (${currency.label})',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9٠-٩۰-۹.,٫]'),
                      ),
                    ],
                    onChanged: (_) => _changed(() {}),
                    validator: (value) => _number(value ?? '') > 0
                        ? null
                        : 'اكتب المبلغ الذي أعاده المورد',
                  ),
                ],
                if (_mode != _custom && preview.capBites) ...[
                  SizedBox(height: 4.h),
                  Text(
                    key: const Key('return-cap-note'),
                    'المتبقي من فاتورة المورد ${withCurrency(groupedDecimal(widget.returnables.refundCap), currency)} '
                    '— لا يُسترد أكثر منه',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.warn,
                    ),
                  ),
                ],
                SizedBox(height: 4.h),
                Text(
                  'قيمة البضاعة في المخزون والخسارة تظهران في سجل المرتجعات بعد التأكيد',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.outline,
                  ),
                ),
                if (_returnsFundGoods) ...[
                  SizedBox(height: 16.h),
                  _lossSection(context),
                ],
                if (_cashDue case final due?) ...[
                  SizedBox(height: 16.h),
                  _cashSection(context, due),
                ],
                SizedBox(height: 16.h),
                AppTextField(
                  key: const Key('return-reason'),
                  controller: _reason,
                  label: 'سبب الإرجاع',
                  hint: 'لون الطباعة خطأ',
                  prefixIcon: AppIcons.edit,
                  maxLines: 2,
                  textInputAction: TextInputAction.newline,
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return 'سبب الإرجاع مطلوب';
                    if (text.length < 3) return 'سبب الإرجاع قصير جداً';
                    if (text.length > 500) return 'سبب الإرجاع طويل جداً';

                    return null;
                  },
                ),
                if (_failure case final failure?) ...[
                  SizedBox(height: 16.h),
                  _Refusal(failure: failure),
                ],
                SizedBox(height: 24.h),
                AppButton(
                  key: const Key('return-confirm'),
                  label: 'تأكيد الإرجاع',
                  icon: AppIcons.undo,
                  isLoading: _isSending,
                  onPressed: _submit,
                ),
                SizedBox(height: 8.h),
                AppButton.outlined(
                  label: 'تراجع',
                  onPressed: _isSending
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One line: what can go back, and the box. An older deal's line is greyed with the reason; the
/// fund's says where its money goes.
class _LineBox extends StatelessWidget {
  const _LineBox({
    required this.line,
    required this.item,
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final ReturnableLine line;
  final PurchaseOrderItem? item;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final title = item?.title ?? 'مادة #${line.stockItemId}';
    final available = trimDecimals(line.returnableQuantity);
    final unit = item?.lineUnit;

    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: line.isFunded
            ? scheme.surfaceContainerHighest
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: line.isFunded ? scheme.outline : null,
            ),
          ),
          SizedBox(height: 4.h),
          if (line.isFunded)
            Text(
              'ممول — لا يُرجَع',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.outline,
              ),
            )
          else ...[
            Text(
              'متاح للإرجاع ${unit == null ? groupedDecimal(available) : unit.amount(groupedDecimal(available))}',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (line.isFundLine) ...[
              SizedBox(height: 2.h),
              Text(
                'بضاعة الصندوق — المبلغ المسترد يدخل نقد الصندوق',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    key: Key('return-line-${line.purchaseOrderItemId}'),
                    controller: controller,
                    label: unit?.label == null
                        ? 'الكمية المرجعة'
                        : 'الكمية المرجعة (${unit?.label})',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9٠-٩۰-۹.,٫]'),
                      ),
                    ],
                    onChanged: (_) => onChanged(),
                    validator: (value) {
                      final text = Validators.toWesternDigits(
                        (value ?? '').trim(),
                      ).replaceAll(',', '.');
                      if (text.isEmpty) return null;
                      final typed = double.tryParse(text);
                      if (typed == null) return 'الكمية غير صحيحة';
                      if (typed >
                          (double.tryParse(line.returnableQuantity) ?? 0)) {
                        return 'أكثر من المتاح للإرجاع ($available)';
                      }

                      return null;
                    },
                  ),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  key: Key('return-all-${line.purchaseOrderItemId}'),
                  onPressed: () {
                    controller.text = available;
                    onChanged();
                  },
                  child: const Text('الكل'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One of the three ways to say what the vendor pays back.
class _ModeRow extends StatelessWidget {
  const _ModeRow({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
    this.amount,
  });

  final String mode;
  final String label;
  final String? amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return InkWell(
      key: Key('return-mode-$mode'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20.sp,
              color: selected ? scheme.primary : scheme.outline,
            ),
            SizedBox(width: 8.w),
            Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
            if (amount case final figure?)
              Text(
                figure,
                key: Key('return-mode-amount-$mode'),
                textDirection: TextDirection.ltr,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Why the server said no, as it said it.
class _Refusal extends StatelessWidget {
  const _Refusal({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      key: const Key('return-refusal'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.error, size: 16.sp, color: scheme.onErrorContainer),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  failure.message,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (failure.details case final details?) ...[
                  SizedBox(height: 4.h),
                  Text(
                    details,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
