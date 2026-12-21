/// دفعات الموردين — ما دفعته الشركة لمورد، وما بقي عليها. TREASURY-DESIGN §٨.
///
/// أصنافٌ عادية للسبب نفسه الذي في `treasury_models.dart`.
library;

import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart' show Currency;

/// صفٌّ واحد من دفعات مورد أو أمر شراء.
class VendorPayment {
  const VendorPayment({
    required this.id,
    required this.type,
    required this.typeLabel,
    required this.amount,
    required this.isReversed,
    required this.isReversible,
    this.purchaseOrderId,
    this.reversesPaymentId,
    this.methodLabel,
    this.accountName,
    this.paidAt,
    this.notes,
    this.recorderName,
    this.currency = Currency.lyd,
  });

  /// The debt's and the drawer's — [amount] is in it (USD-ACCOUNTS.md §٦).
  final Currency currency;

  final int id;

  /// `payment` أو `reversal` أو `opening_debt` أو `credit` («خصم من المورد»).
  final String type;
  final String typeLabel;
  final String amount;
  final int? purchaseOrderId;

  /// الدفعة التي يعكسها هذا الصف، إن كان عكساً.
  final int? reversesPaymentId;
  final String? methodLabel;

  /// الدرج الذي خرج منه المال — لا درج لدَينٍ افتتاحي، لم يتحرك فيه مال.
  final String? accountName;
  final DateTime? paidAt;
  final String? notes;
  final String? recorderName;
  final bool isReversed;
  final bool isReversible;

  /// مالٌ عاد إلى الدرج: عكسُ دفعةٍ سُجِّلت خطأً.
  bool get isReversal => type == 'reversal';

  /// دَينٌ يوم الافتتاح: لم يتحرك فيه مال، فلا إشارة له.
  bool get isOpeningDebt => type == 'opening_debt';

  /// «خصم من المورد» — نقصٌ في الشحنة أو تخفيض: يُنقص ما علينا ولا يحرّك مالاً، فلا إشارة له.
  bool get isCredit => type == 'credit';

  /// A return: goods went back to the vendor. It lowers what we owe and moves no money.
  bool get isReturn => type == 'return';

  /// A refund: cash the vendor paid back into a drawer after a return.
  bool get isRefund => type == 'refund';

  /// الدفعة نفسها بعد أن عُكست: مشطوبة، ولا تُعكس مرةً ثانية.
  VendorPayment markedReversed() => VendorPayment(
    id: id,
    type: type,
    typeLabel: typeLabel,
    amount: amount,
    isReversed: true,
    isReversible: false,
    purchaseOrderId: purchaseOrderId,
    reversesPaymentId: reversesPaymentId,
    methodLabel: methodLabel,
    accountName: accountName,
    paidAt: paidAt,
    notes: notes,
    recorderName: recorderName,
    currency: currency,
  );

  factory VendorPayment.fromJson(Map<String, dynamic> json) {
    final account = json['treasury_account'];
    final recorder = json['recorder'];
    final paidAt = json['paid_at'];

    return VendorPayment(
      id: (json['id'] as num).toInt(),
      type: json['type']?.toString() ?? '',
      typeLabel: json['type_label']?.toString() ?? '',
      amount: json['amount']?.toString() ?? '0.00',
      purchaseOrderId: (json['purchase_order_id'] as num?)?.toInt(),
      reversesPaymentId: (json['reverses_payment_id'] as num?)?.toInt(),
      methodLabel: json['method_label']?.toString(),
      accountName: account is Map<String, dynamic> ? account['name']?.toString() : null,
      paidAt: paidAt is String ? DateTime.tryParse(paidAt)?.toLocal() : null,
      notes: json['notes']?.toString(),
      recorderName: recorder is Map<String, dynamic> ? recorder['name']?.toString() : null,
      isReversed: json['is_reversed'] == true,
      isReversible: json['is_reversible'] == true,
      currency: Currency.fromWire(json['currency']),
    );
  }
}

/// المدفوع والمتبقي على أمر شراءٍ واحد.
///
/// [remaining] فارغٌ على أمرٍ سابق للخزينة: دفعاته لم تُسجَّل قط، فاختار المالك ألّا يُظهر عليه
/// متبقياً بدل أن يُظهر إجماليه كله.
class PurchaseOrderPayments {
  const PurchaseOrderPayments({
    required this.paid,
    required this.predatesTreasury,
    required this.payments,
    this.total,
    this.remaining,
    this.credited = '0.00',
    this.returned = '0.00',
    this.refunded = '0.00',
    this.refundDue = '0.00',
    this.payableUpTo,
    this.currency = Currency.lyd,
  });

  /// The order's — every figure here is in it (USD-ACCOUNTS.md §٤).
  final Currency currency;

  /// A dollar order's debt — paid from a dollar account alone, in dollars (USD-ACCOUNTS.md §٦).
  bool get isDollar => currency == Currency.usd;

  final String? total;
  final String paid;

  /// The most one payment may be — what is left, or on an order from before the treasury its
  /// total less what was paid on it since. Null on a cancelled order. TREASURY-DESIGN §٢٠.
  final String? payableUpTo;

  /// «خصم من المورد» — what the vendor knocked off this order: a short delivery, a discount.
  final String credited;

  /// «مرتجع» — what goods handed back took off the debt.
  final String returned;

  /// What the vendor has paid back in cash after a return.
  final String refunded;

  /// What the vendor still owes back: the debt gone negative after a return on a paid order.
  final String refundDue;
  final String? remaining;
  final bool predatesTreasury;
  final List<VendorPayment> payments;

  /// After a row the server recorded (payment, credit, return or refund): the row goes on top
  /// and the figures move by its amount.
  ///
  /// **Mirrors the server's own formula** (`VendorPaymentSummary`):
  /// `remaining = total - paid - credited - returned + refunded`, `refund_due` is the negative
  /// part of it, and `payable_up_to = remaining` floored at zero (on a pre-treasury order: its
  /// total less what was paid and credited since). So the new row needs no re-read of the
  /// whole section. An opening debt never touches an order's figures.
  PurchaseOrderPayments withPayment(VendorPayment payment) =>
      _moved(payment, payment.amount, payments: [payment, ...payments]);

  /// بعد عكس [original]: صفُّ العكس أعلى القائمة، والأصل مشطوب، وأرقامُه ترجع بمبلغه.
  PurchaseOrderPayments withReversal(VendorPayment original, VendorPayment reversal) => _moved(
    original,
    '-${reversal.amount}',
    payments: [
      reversal,
      for (final payment in payments)
        if (payment.id == original.id) payment.markedReversed() else payment,
    ],
  );

  /// [by] على ما يحرّكه نوعُ [row]: الدفعةُ المدفوعَ، والخصمُ الخصمَ، وكلاهما المتبقي وما يُدفع.
  PurchaseOrderPayments _moved(
    VendorPayment row,
    String by, {
    required List<VendorPayment> payments,
  }) {
    final settles = row.type == 'payment' || row.isCredit || row.isReturn;

    // A refund puts back what a return took off, so it moves the remaining the other way.
    String? less(String? value) => value == null
        ? value
        : row.isRefund
        ? _money(addDecimals(value, by))
        : settles
        ? _money(subtractDecimals(value, by))
        : value;

    final nextRemaining = less(remaining);
    final negative = nextRemaining != null && nextRemaining.startsWith('-');

    return PurchaseOrderPayments(
      total: total,
      paid: row.type == 'payment' ? _money(addDecimals(paid, by)) : paid,
      credited: row.isCredit ? _money(addDecimals(credited, by)) : credited,
      returned: row.isReturn ? _money(addDecimals(returned, by)) : returned,
      refunded: row.isRefund ? _money(addDecimals(refunded, by)) : refunded,
      refundDue: nextRemaining == null
          ? refundDue
          : negative
          ? _money(nextRemaining.substring(1))
          : '0.00',
      remaining: nextRemaining,
      // The server floors it at zero once the remaining is negative (a return after payment).
      payableUpTo: payableUpTo == null
          ? null
          : nextRemaining != null
          ? (negative ? '0.00' : nextRemaining)
          : (row.isRefund ? payableUpTo : less(payableUpTo)),
      predatesTreasury: predatesTreasury,
      payments: payments,
      currency: currency,
    );
  }

  /// منزلتان كما يرسل الخادم المال، لا ثلاث كما يجمع `fixed_point`.
  static String _money(String value) => fromThousandths(thousandths(value), scale: 2);

  factory PurchaseOrderPayments.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rows = json['payments'] is List ? json['payments'] as List : const [];

    return PurchaseOrderPayments(
      total: summary['total']?.toString(),
      paid: summary['paid']?.toString() ?? '0.00',
      credited: summary['credited']?.toString() ?? '0.00',
      returned: summary['returned']?.toString() ?? '0.00',
      refunded: summary['refunded']?.toString() ?? '0.00',
      refundDue: summary['refund_due']?.toString() ?? '0.00',
      remaining: summary['remaining']?.toString(),
      payableUpTo: summary['payable_up_to']?.toString(),
      predatesTreasury: summary['predates_treasury'] == true,
      currency: Currency.fromWire(summary['currency']),
      payments: [
        for (final row in rows.whereType<Map<String, dynamic>>()) VendorPayment.fromJson(row),
      ],
    );
  }
}

/// «الحساب مع المورد» — what the company owes one vendor across all their orders. TREASURY-DESIGN
/// §٢٠: owed from the moment an order is raised, at its full total.
class VendorAccount {
  const VendorAccount({
    required this.ordered,
    required this.openingDebt,
    required this.paid,
    required this.credited,
    required this.owed,
    required this.payments,
    this.returned = '0.00',
    this.refunded = '0.00',
    this.treasuryAccountId,
    this.paidOnOldOrders = '0.00',
    this.dollars = const VendorDollarFigures(),
    this.dollarTreasuryAccountId,
    this.refundsDue = const [],
    this.usdRefundsDue = const [],
  });

  /// Orders on which the vendor still owes cash back after a return, in dinars.
  final List<RefundDue> refundsDue;

  /// The same in dollars.
  final List<RefundDue> usdRefundsDue;

  /// The vendor's dollar «علينا» — dollar orders, and what paid or credited them
  /// (USD-ACCOUNTS.md §٤, §٦). Everything else here is dinars.
  final VendorDollarFigures dollars;

  /// What is still owed in dollars.
  String get dollarsOwed => dollars.owed;

  /// The vendor's dollar «علينا» account. Null until a dollar order was raised with them.
  final int? dollarTreasuryAccountId;

  /// Whether the vendor has a dollar side to show at all.
  bool get hasDollars => dollarTreasuryAccountId != null;

  /// Paid on orders from before the treasury — apart from [owed], whose debt never held them.
  final String paidOnOldOrders;

  /// Every live order's total, from the treasury on.
  final String ordered;
  final String openingDebt;
  final String paid;
  final String credited;

  /// What goods handed back took off the debt, net of reversed returns.
  final String returned;

  /// Cash the vendor paid back into a drawer, which puts the debt up again.
  final String refunded;
  final String owed;
  final List<VendorPayment> payments;

  /// The vendor's «علينا» account — its page is the statement. Null until anything was owed.
  final int? treasuryAccountId;

  factory VendorAccount.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rows = json['payments'] is List ? json['payments'] as List : const [];
    final dollars = json['usd_summary'] is Map<String, dynamic>
        ? json['usd_summary'] as Map<String, dynamic>
        : const <String, dynamic>{};
    String figure(String key) => dollars[key]?.toString() ?? '0.00';

    List<RefundDue> refunds(String key) => json[key] is List
        ? (json[key] as List)
              .whereType<Map<String, dynamic>>()
              .map(RefundDue.tryFromJson)
              .nonNulls
              .toList(growable: false)
        : const [];

    return VendorAccount(
      refundsDue: refunds('refunds_due'),
      usdRefundsDue: refunds('usd_refunds_due'),
      dollars: VendorDollarFigures(
        ordered: figure('ordered'),
        openingDebt: figure('opening_debt'),
        paid: figure('paid'),
        credited: figure('credited'),
        returned: figure('returned'),
        refunded: figure('refunded'),
        owed: figure('owed'),
      ),
      dollarTreasuryAccountId: (json['usd_treasury_account_id'] as num?)?.toInt(),
      ordered: summary['ordered']?.toString() ?? '0.00',
      openingDebt: summary['opening_debt']?.toString() ?? '0.00',
      paid: summary['paid']?.toString() ?? '0.00',
      credited: summary['credited']?.toString() ?? '0.00',
      returned: summary['returned']?.toString() ?? '0.00',
      refunded: summary['refunded']?.toString() ?? '0.00',
      owed: summary['owed']?.toString() ?? '0.00',
      paidOnOldOrders: summary['paid_on_old_orders']?.toString() ?? '0.00',
      treasuryAccountId: (json['treasury_account_id'] as num?)?.toInt(),
      payments: rows
          .whereType<Map<String, dynamic>>()
          .map(VendorPayment.fromJson)
          .toList(growable: false),
    );
  }
}

/// One order on which the vendor owes cash back after a return.
class RefundDue {
  const RefundDue({required this.purchaseOrderId, required this.amount});

  final int purchaseOrderId;
  final String amount;

  /// Null for an entry that names no order.
  static RefundDue? tryFromJson(Map<String, dynamic> json) {
    final id = (json['purchase_order_id'] as num?)?.toInt();

    return id == null
        ? null
        : RefundDue(purchaseOrderId: id, amount: json['amount']?.toString() ?? '0.00');
  }
}

/// The vendor's dollar «علينا» in figures, all in dollars — the server's `usd_summary`.
class VendorDollarFigures {
  const VendorDollarFigures({
    this.ordered = '0.00',
    this.openingDebt = '0.00',
    this.paid = '0.00',
    this.credited = '0.00',
    this.returned = '0.00',
    this.refunded = '0.00',
    this.owed = '0.00',
  });

  final String ordered;
  final String openingDebt;
  final String paid;
  final String credited;
  final String returned;
  final String refunded;
  final String owed;
}
