import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/pagination/changes.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_speed_dial.dart';
import 'package:dayaa/features/audit/models/audit_subject.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/cost_refund_sheet.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/cost_refunds.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/purchase_order_returns.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/receive_arrival_sheet.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/return_to_vendor_sheet.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/reverse_receipt_sheet.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart'
    show Currency;
import 'package:dayaa/features/treasury/presentation/widgets/purchase_order_payments_section.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart'
    show treasuryMoney, withCurrency;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// One purchase order: what was asked for, what has turned up, and what is left.
///
/// Pops with `true` when anything was written, so the list behind re-reads.
class PurchaseOrderDetailPage extends StatelessWidget {
  const PurchaseOrderDetailPage({required this.purchaseOrderId, super.key});

  final int purchaseOrderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PurchaseOrderDetailCubit>(
      create: (_) =>
          sl<PurchaseOrderDetailCubit>(param1: purchaseOrderId)..load(),
      child: const _PurchaseOrderDetailView(),
    );
  }
}

class _PurchaseOrderDetailView extends StatefulWidget {
  const _PurchaseOrderDetailView();

  @override
  State<_PurchaseOrderDetailView> createState() =>
      _PurchaseOrderDetailViewState();
}

/// Stateful for one reason: it remembers the order as it changed — sent, cancelled, a shipment
/// booked in — so the list behind is handed the new row instead of made to re-read the page.
/// That is screen lifecycle, not business state.
class _PurchaseOrderDetailViewState extends State<_PurchaseOrderDetailView> {
  final _changes = Changes<PurchaseOrder>();

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final saved = await context.push<PurchaseOrder>(
      Routes.purchaseOrderForm,
      extra: order,
    );
    if (saved == null || !context.mounted) return;

    // Re-read rather than taking the form's copy: a purchase order's outstanding quantities are
    // the server's arithmetic over every shipment booked against it, and this screen is the one
    // that has to be right about them. The *list* behind is handed the result, which is the
    // request this used to cost twice.
    await cubit.load();
  }

  /// The one status a person moves a purchase order to by hand. See `offeredNext`.
  Future<void> _cancel(BuildContext context) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();

    final confirmed = await showCustomDialog(
      context: context,
      title: 'إلغاء أمر الشراء؟',
      description:
          'لن يمكن استلام شحنات عليه بعد الإلغاء، ولا التراجع عنه. '
          'ما وصل منه قبل الآن يبقى في المخزن كما هو.',
      confirmLabel: 'إلغاء الأمر',
      cancelLabel: 'تراجع',
    );

    if (confirmed != true || !context.mounted) return;

    final failure = await cubit.changeStatus(PurchaseOrderStatus.cancelled);
    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.showSuccess('تم إلغاء أمر الشراء');
  }

  /// Naming the partners who paid for this shipment — and the deal that settles it.
  ///
  /// **Before the lorry arrives, and once.** The cost layer is stamped with its deal at the gate
  /// and can never be stamped afterwards, so the server refuses this the moment a line has been
  /// received. Said here first, because a filled-in form answered with a refusal is a wasted
  /// minute.
  Future<void> _fund(BuildContext context) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    if (order.items.isEmpty) {
      context.showInfo('أضف بنود الأمر أولاً — التمويل يقف على ما تشتريه');

      return;
    }

    // **بابُ الصندوق لا بابُ الصفقة.** الصفقةُ صارت دفعةَ شراءٍ داخلية لا شراكةً تُبنى لكل
    // لوري؛ والصندوقُ يدفع الثمن كلَّه من خزينته، فالشاشةُ الجديدة تسأل سؤالين بدل خمسة.
    // مسارُ الشاشة القديمة ما زال قائماً لأمرٍ يُموَّل بشراكةٍ مستقلّة، ولا شيء يقود إليه.
    final deal = await context.push<Object?>(Routes.fundPurchase, extra: order);

    if (deal == null || !context.mounted) return;

    // Re-read: the order itself did not change, but the screen now has a deal to name, and the
    // server is the one that knows its code.
    await cubit.load();
  }

  Future<void> _receive(BuildContext context) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    if (order.warehouseId == null) {
      // The server refuses this too. Said here first, because «تعذّر استلام الشحنة» after a
      // sheet has been filled in is a wasted minute.
      context.showInfo('هذا الأمر بلا مخزن وجهة — عدّله واختر مخزناً أولاً');

      return;
    }

    final shipment = await showReceiveArrivalSheet(
      context: context,
      order: order,
    );
    if (shipment == null || !context.mounted) return;

    final failure = await cubit.receive(
      quantities: shipment.quantities,
      additionalCosts: shipment.additionalCosts,
      invoiceNumber: shipment.invoiceNumber,
      notes: shipment.notes,
      arrivalRate: shipment.arrivalRate,
    );

    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.showSuccess('تم تسجيل الشحنة ودخلت المخزن');
  }

  /// Undoing a receipt entered in error — the one act that reopens a completed order.
  ///
  /// **The sheet does the sending, not this.** Every other write on this screen posts here and
  /// reports the outcome with a snackbar; this one cannot, because the five refusals the
  /// endpoint sends are instructions to do something else — usually a stocktake adjustment —
  /// and they have to reach somebody who is still holding the decision. See
  /// [showReverseReceiptSheet].
  Future<void> _reverseReceipt(BuildContext context) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final reversed = await showReverseReceiptSheet(
      context: context,
      order: order,
      onConfirm: (reason) => cubit.reverseReceipt(reason: reason),
    );

    if (reversed != true || !context.mounted) return;

    context.showSuccess('تم التراجع عن الاستلام وخرجت الكميات من المخزن');
  }

  /// Handing goods back to the vendor. The sheet sends, so a refusal lands in front of the person
  /// still deciding — see [showReturnToVendorSheet].
  Future<void> _returnToVendor(BuildContext context) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final answer = await cubit.returnables();
    if (!context.mounted) return;

    final returnables = answer.fold<PurchaseOrderReturnables?>((failure) {
      context.showFailure(failure);

      return null;
    }, (found) => found);
    if (returnables == null) return;

    final returned = await showReturnToVendorSheet(
      context: context,
      order: order,
      returnables: returnables,
      onConfirm: (draft) => cubit.returnToVendor(
        warehouseId: draft.warehouseId,
        quantities: draft.quantities,
        refundMode: draft.refundMode,
        amount: draft.amount,
        reason: draft.reason,
        clientToken: draft.clientToken,
        cashRefund: draft.cashRefund,
        lossBorneBy: draft.lossBorneBy,
      ),
    );

    if (returned != true || !context.mounted) return;

    context.showSuccess('تم تسجيل المرتجع');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PurchaseOrderDetailCubit>();

    return Scaffold(
      floatingActionButtonLocation: AppSpeedDial.location,
      appBar: AppBar(
        title: BlocBuilder<PurchaseOrderDetailCubit, PurchaseOrderDetailState>(
          builder: (context, state) => Text(
            state.order == null ? 'أمر شراء' : 'أمر شراء #${state.order!.id}',
          ),
        ),
      ),
      floatingActionButton:
          BlocBuilder<PurchaseOrderDetailCubit, PurchaseOrderDetailState>(
            builder: (context, state) {
              final order = state.order;
              if (order == null) return const SizedBox.shrink();

              return _Actions(
                order: order,
                onEdit: _edit,
                onCancel: _cancel,
                onReceive: _receive,
                onReverseReceipt: _reverseReceipt,
                onReturn: _returnToVendor,
                onFund: _fund,
              );
            },
          ),
      body: BlocConsumer<PurchaseOrderDetailCubit, PurchaseOrderDetailState>(
        // Every reading goes past here, whatever produced it — the form, a cancellation, a
        // shipment booked in. What differs from the first one is what the list behind is
        // handed on the way out.
        listener: (context, state) =>
            context.handBack(_changes.saw(state.order)),
        builder: (context, state) {
          final order = state.order;

          if (order == null) {
            return switch (state) {
              PurchaseOrderDetailFailure(:final failure) => Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Text(failure.message, textAlign: TextAlign.center),
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            };
          }

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: _Body(order: order),
          );
        },
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.order,
    required this.onEdit,
    required this.onCancel,
    required this.onReceive,
    required this.onReverseReceipt,
    required this.onReturn,
    required this.onFund,
  });

  final PurchaseOrder order;
  final Future<void> Function(BuildContext context) onEdit;
  final Future<void> Function(BuildContext context) onCancel;
  final Future<void> Function(BuildContext context) onReceive;
  final Future<void> Function(BuildContext context) onReverseReceipt;
  final Future<void> Function(BuildContext context) onReturn;
  final Future<void> Function(BuildContext context) onFund;

  @override
  Widget build(BuildContext context) {
    return AppSpeedDial(
      actions: [
        // **First, because it is the one that happens most.** Receiving is guarded by
        // `inventory.manage` rather than by `purchase_orders.manage` — it writes to the stock
        // ledger, and that is the storekeeper's grant, not the buyer's.
        if (order.status.isReceivable)
          AppAction(
            label: 'تسجيل شحنة',
            icon: AppIcons.receiveShipment,
            tone: AppActionTone.primary,
            permission: AppPermission.manageInventory,
            onTap: onReceive,
          ),
        // **Gated on the server's answer, not on a status test.** Whether a receipt may still be
        // undone depends on the clock and on who is asking, and only the server knows both — so
        // `can_reverse_receipt` is read, never re-derived. `order.status == completed` is
        // deliberately not added beside it: the server already folds that into the flag, and two
        // conditions over one fact are two things to keep in step.
        //
        // `manageInventory` is the grant that opens the endpoint — undoing a receipt takes stock
        // off the shelf, so whoever may put it there by mistake must be able to take it back.
        // `reverseReceiptAnyTime` is **not** tested here: it does not open the door, it only
        // waives the window, which the server has already accounted for in the flag.
        //
        // The button is offered on receipts that turn out to be un-reversible — stock already
        // drawn on, a layer repriced by hand — because the API deliberately does not publish
        // either. That is the intended failure: a clear refusal naming the reason. Hiding the
        // button on a receipt that *is* reversible would be the worse bug.
        if (order.canReverseReceipt)
          AppAction(
            label: 'التراجع عن الاستلام',
            hint: 'الاستلام سُجّل بالخطأ',
            icon: AppIcons.undo,
            tone: AppActionTone.warning,
            permission: AppPermission.manageInventory,
            onTap: onReverseReceipt,
          ),
        // `can_return` is the server's answer — a completed order with something still on this
        // order's own layers — read, never re-derived.
        if (order.canReturn)
          AppAction(
            label: 'إرجاع للمورد',
            hint: 'البضاعة وصلت ثم أُعيدت',
            icon: AppIcons.returnToVendor,
            tone: AppActionTone.warning,
            permission: AppPermission.returnPurchaseOrders,
            onTap: onReturn,
          ),
        // Only while nothing has arrived: who paid for goods is declared before they land. A
        // dollar order is funded at a rate the funding screen asks (USD-ACCOUNTS.md §٥).
        if (order.status.isEditable)
          AppAction(
            label: 'تمويل مستثمرين',
            icon: AppIcons.investors,
            tone: AppActionTone.primary,
            permission: AppPermission.manageInvestors,
            onTap: onFund,
          ),
        if (order.status.isEditable)
          AppAction(
            label: 'تعديل الأمر',
            icon: AppIcons.edit,
            tone: AppActionTone.primary,
            permission: AppPermission.managePurchaseOrders,
            onTap: onEdit,
          ),
        // The only status a person moves an order to by hand — the machine's other two moves are
        // on no button, each for its own reason. See `offeredNext`.
        if (order.status.offeredNext.contains(PurchaseOrderStatus.cancelled))
          AppAction(
            label: 'إلغاء الأمر',
            icon: AppIcons.deactivate,
            tone: AppActionTone.warning,
            permission: AppPermission.managePurchaseOrders,
            onTap: onCancel,
          ),
        AppAction(
          label: 'سجل التعديلات',
          icon: AppIcons.history,
          permission: AppPermission.viewActivityLogs,
          onTap: (context) => context.push(
            Routes.activityLog(AuditSubject.purchaseOrder, order.id),
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.order});

  final PurchaseOrder order;

  Future<void> _refund(
    BuildContext context,
    PurchaseOrderAdditionalCost cost,
  ) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();

    final refunded = await showCostRefundSheet(
      context: context,
      cost: cost,
      onConfirm: (amount, reason) =>
          cubit.refundCost(cost.id, amount: amount, reason: reason),
    );

    if (refunded != true || !context.mounted) return;

    context.showSuccess('تم استرداد المبلغ');
  }

  Future<void> _reverseRefund(
    BuildContext context,
    PurchaseOrderAdditionalCost cost,
    PurchaseOrderCostRefund refund,
  ) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();

    final reversed = await showReverseCostRefundSheet(
      context: context,
      cost: cost,
      refund: refund,
      onConfirm: (reason) =>
          cubit.reverseCostRefund(cost.id, refund.id, reason: reason),
    );

    if (reversed != true || !context.mounted) return;

    context.showSuccess('تم التراجع عن الاسترداد');
  }

  Future<void> _reverseReturn(
    BuildContext context,
    PurchaseOrderReturn entry,
  ) async {
    final cubit = context.read<PurchaseOrderDetailCubit>();

    final reversed = await showReverseReturnSheet(
      context: context,
      entry: entry,
      onConfirm: (reason) => cubit.reverseReturn(entry.id, reason: reason),
    );

    if (reversed != true || !context.mounted) return;

    context.showSuccess('تم إلغاء المرتجع');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.vendorName,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      order.warehouseName,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    order.statusLabel,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  if (order.isFullyReturned || order.isPartlyReturned)
                    Text(
                      order.isFullyReturned ? 'مرتجع بالكامل' : 'مرتجع جزئي',
                      key: const ValueKey('return-badge'),
                      style: context.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.warn,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        // Under «مكتمل», and only while there is a receipt to undo. Nobody expects a finished
        // order to be reopenable, so the deadline is stated rather than left to be discovered
        // on the speed dial.
        if (order.canReverseReceipt) ...[
          SizedBox(height: 8.h),
          _ReversalWindow(order: order),
        ],
        if (order.isDollar) ...[
          SizedBox(height: 8.h),
          const _DollarOrderNote(),
        ],
        // Funded at one rate, received at another — said every time the order is opened, and
        // nothing else is written for it (the owner's decision, 2026-11-10).
        if (order.rateDifference case final difference?) ...[
          SizedBox(height: 8.h),
          _RateDifferenceNote(difference: difference),
        ],
        SizedBox(height: 14.h),
        _Section(
          title: 'التواريخ',
          child: Column(
            children: [
              if (order.isDollar) ...[
                _Row(label: 'العملة', value: order.currency.label),
                Divider(height: 18.h),
                // What its funded goods were bought at, and what its stock was priced at once it
                // was received (USD-ACCOUNTS.md §٥).
                if (order.fundingRate case final rate?) ...[
                  _Row(label: 'سعر الصرف عند التمويل', value: rate.grouped),
                  Divider(height: 18.h),
                ],
                if (order.arrivalRate case final rate?) ...[
                  _Row(label: 'سعر الصرف عند الاستلام', value: rate.grouped),
                  Divider(height: 18.h),
                ],
              ],
              _Row(label: 'تاريخ الطلب', value: order.orderDate),
              if (order.expectedDate case final expected?) ...[
                Divider(height: 18.h),
                _Row(label: 'الوصول المتوقع', value: expected),
              ],
              // Summed by the server from the lines, never added up here. Absent on paperwork
              // raised before cost tracking, and left off entirely rather than shown as zero.
              if (order.totalAmount case final total?) ...[
                Divider(height: 18.h),
                _Row(
                  label: 'إجمالي التكلفة',
                  value: treasuryMoney(total, currency: order.currency),
                ),
              ],
              // **Part of the total above, not on top of it.** Every line's cost already carries
              // its share, so the two must never be added together — this row says how much of
              // the total was not goods.
              if (order.hasAdditionalCosts)
                if (order.totalAdditionalCost case final additional?) ...[
                  Divider(height: 18.h),
                  _Row(
                    label: 'منها تكاليف إضافية',
                    value: treasuryMoney(additional, currency: order.currency),
                  ),
                ],
              // What the vendor is owed differs from the total once a cost was paid to somebody
              // else — the drawer, or a «التزام». Only then is it a second figure worth reading.
              if (order.hasCostsPaidElsewhere)
                if (order.vendorAmount case final owed?) ...[
                  Divider(height: 18.h),
                  _Row(
                    label: 'المستحق للمورد',
                    value: treasuryMoney(owed, currency: order.currency),
                  ),
                ],
            ],
          ),
        ),
        // المدفوع والمتبقي للمورد — TREASURY-DESIGN §٨. لا يُرسم لمن لا يحمل
        // `vendors.payments.view`، ويُحمَّل وحده فلا ينتظره الأمر.
        PurchaseOrderPaymentsSection(
          // Reloads after a return: the figures it shows move with every one.
          key: ValueKey(
            order.returns.map((r) => '${r.id}:${r.isReversed}').join(','),
          ),
          purchaseOrderId: order.id,
          vendorId: order.vendorId,
        ),
        if (order.returns.isNotEmpty) ...[
          SizedBox(height: 14.h),
          PurchaseOrderReturnsSection(
            order: order,
            onReverse: (entry) => _reverseReturn(context, entry),
          ),
        ],
        // Itemised, and only when there is something to itemise. This is what answers «why is
        // this line dearer than the invoice said» — without it the allocated shares on the lines
        // below are a number with no source.
        // Planned and paid-at-the-door apart: the first was spread over what was ordered, the
        // second over what arrived — two answers to «why is this line dearer».
        for (final (title, costs) in [
          ('التكاليف الإضافية', order.plannedCosts),
          ('تكاليف الوصول', order.arrivalCosts),
        ])
          if (costs.isNotEmpty) ...[
            SizedBox(height: 14.h),
            _Section(
              title: title,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, cost) in costs.indexed) ...[
                    if (index > 0) Divider(height: 18.h),
                    // Each in its own: shipping on the bill in dollars, customs from a dinar drawer.
                    _Row(
                      label: cost.name,
                      value: withCurrency(cost.amountLabel, cost.currency),
                    ),
                    // Who was paid — said only when it was not the vendor, which is what every
                    // cost was before the question existed.
                    if (!cost.isOnVendorBill) ...[
                      SizedBox(height: 2.h),
                      Text(
                        cost.paidByLabel,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.outline,
                        ),
                      ),
                    ],
                    // A `new` order is edited instead: removing the cost returns its money.
                    CostRefunds(
                      cost: cost,
                      canRefund:
                          !order.status.isEditable &&
                          sl<Session>().can(
                            AppPermission.reverseTreasuryOperations,
                          ),
                      onRefund: () => _refund(context, cost),
                      onReverse: (refund) =>
                          _reverseRefund(context, cost, refund),
                    ),
                  ],
                ],
              ),
            ),
          ],
        if (order.notes case final notes?) ...[
          SizedBox(height: 14.h),
          _Section(title: 'ملاحظات', child: Text(notes)),
        ],
        // Whose money is on this lorry. Placed above the lines because it is the thing a person
        // opening a funded order wants first — and absent entirely on the ordinary order the
        // company bought for itself, rather than drawn as an empty box.
        for (final funding in order.investorFunding) ...[
          SizedBox(height: 14.h),
          _FundingSection(funding: funding, order: order),
        ],
        SizedBox(height: 14.h),
        _Section(
          title: 'البنود',
          child: Column(
            children: [
              for (final (index, item) in order.items.indexed) ...[
                if (index > 0) Divider(height: 18.h),
                _LineRow(item: item, currency: order.currency),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The funding rate and the arrival rate disagree — USD-ACCOUNTS.md §٥. Both rates, the gap per
/// dollar, which way it went, and what it comes to on the funded goods. **Said, not booked**: the
/// funded goods keep the funding rate and nothing is written for the gap (2026-11-10).
class _RateDifferenceNote extends StatelessWidget {
  const _RateDifferenceNote({required this.difference});

  final PurchaseOrderRateDifference difference;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = difference.isHigher ? scheme.error : scheme.primary;
    final way = difference.isHigher ? 'أعلى' : 'أقل';

    return Container(
      key: const ValueKey('rate-difference'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.exchange, size: 18.sp, color: tone),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فرق في سعر الصرف — سعر الاستلام $way من سعر التمويل',
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tone,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'التمويل ${difference.fundingRate.grouped} · الاستلام '
                  '${difference.arrivalRate.grouped} · الفرق ${difference.perDollar.grouped} '
                  'دينار لكل دولار',
                  style: context.textTheme.bodySmall,
                ),
                SizedBox(height: 2.h),
                Text(
                  'على بضاعة ممولة بـ ${withCurrency(difference.fundedDollars.grouped, Currency.usd)}: '
                  '${withCurrency(difference.dinars.grouped, Currency.lyd)} $way. '
                  'بقيت البضاعة الممولة بسعر التمويل، ولم يُسجَّل للفرق شيء.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How a dollar order differs, said once at the top — USD-ACCOUNTS.md §١١: its stock is priced at
/// a rate asked on receipt, and what the fund bought keeps the rate it was funded at.
class _DollarOrderNote extends StatelessWidget {
  const _DollarOrderNote();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      key: const ValueKey('dollar-order-note'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(AppIcons.exchange, size: 18.sp, color: scheme.tertiary),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'أمر بالدولار — مبالغه ودينه بالدولار، ويُدفع من حساب دولار. يُسعَّر المخزون '
              'بالدينار بسعر الصرف عند الاستلام، وما موّله الصندوق بسعر التمويل.',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How long «التراجع عن الاستلام» stays on offer, said in words rather than counted down.
///
/// **Drawn only when the server already said the button is there** — this explains the action,
/// it never decides it. Two sentences, because there are two reasons a person can be looking at
/// that button:
///
///   * inside the ordinary window → the deadline, coarsely. This is a decision somebody makes
///     within a day, not a stopwatch, so «حتى ٧ سبتمبر · ١٠:٠٠ ص» is the whole of it,
///   * past it, with the button still there → the caller holds
///     `purchase_orders.reverse_receipt_any_time`. Said out loud so nobody is surprised by a
///     button their colleague does not have.
///
/// A null deadline with the flag still true is not drawn at all: the server sends both together
/// and inventing a sentence for a shape it does not produce would be guessing.
class _ReversalWindow extends StatelessWidget {
  const _ReversalWindow({required this.order});

  final PurchaseOrder order;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final deadline = order.receiptReversibleUntil;
    if (deadline == null) return const SizedBox.shrink();

    final isOpen = deadline.isAfter(DateTime.now());

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(AppIcons.undo, size: 15.sp, color: scheme.onSurfaceVariant),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            isOpen
                ? 'يمكن التراجع عن الاستلام حتى '
                      '${deadline.shortDayLabel} · ${deadline.timeLabel}'
                : 'انتهت مهلة التراجع — لديك صلاحية التراجع بعدها',
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// One deal on this order: its partners, what each put in, and the share it bought him.
///
/// **The two numbers stand together.** «30,000 · 60%» is one fact stated twice — the percentage
/// was computed from the money when the deal was struck — and showing only the percentage would
/// hide what a partner can check against his own receipt.
class _FundingSection extends StatelessWidget {
  const _FundingSection({required this.funding, required this.order});

  final PurchaseOrderFunding funding;
  final PurchaseOrder order;

  /// The lines this deal paid for, named as the order names them.
  String get _lines => order.items
      .where((item) => funding.stockItemIds.contains(item.stockItemId))
      .map((item) => item.stockItem?.displayName ?? 'مادة #${item.stockItemId}')
      .join(' · ');

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    if (funding.isFund)
      return _FundPurchaseSection(lines: _lines, funding: funding);

    return _Section(
      title: 'تمويل ${funding.code}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push(Routes.investorDeal(funding.dealId)),
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _lines.isEmpty ? funding.code : _lines,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    funding.statusLabel,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Icon(
                    AppIcons.forward,
                    size: 18.r,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 18.h),
          for (final (index, funder) in funding.investors.indexed) ...[
            if (index > 0) SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: Text(funder.name, style: context.textTheme.bodyLarge),
                ),
                Text(
                  '${groupedDecimal(funder.committedAmount)} د.ل',
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 10.w),
                Text(
                  '${trimDecimals(funder.sharePercent)}%',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
          Divider(height: 18.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'حصة المستثمرين من الربح',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                '${trimDecimals(funding.investorProfitSharePercent)}%',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ما اشتراه الصندوقُ من هذا اللوري — لا شراكةٌ عُقدت عليه.
///
/// **نصفُ أسئلة «تمويل الصفقة» لم يعد لها معنى.** تلك تسأل: من الممولون، وكم وضع كلٌّ منهم،
/// وبأيّ نسبٍ يُقسَّم. وفي الصندوق الجوابُ واحدٌ لكلّها — **دفع الثمنَ كلَّه من خزينته**، والنسبُ
/// وحداتٌ تُقرأ لكل فترة، ولا صفقةَ وُلدت أصلاً.
///
/// **والبابُ يقود إلى لوحة الصندوق لا إلى صفحة صفقة.** كانت البطاقةُ تفتح تلك الصفحة، وعليها
/// زرُّ «إغلاق وتسوية الحسابات» — وهو البابُ الذي أُغلق منه صندوقُ سيرفر التجربة فعلاً في ٢٢
/// سبتمبر ٢٠٢٦. وقائمةُ الصفقات وصفحةُ المستثمر لم تعودا تعرضانه، فكان هذا آخرَ ما بقي.
class _FundPurchaseSection extends StatelessWidget {
  const _FundPurchaseSection({required this.lines, required this.funding});

  final String lines;
  final PurchaseOrderFunding funding;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return _Section(
      title: 'شراء بمال الصندوق',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push(Routes.investmentFund),
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lines.isEmpty ? 'بضاعة هذا الأمر' : lines,
                          style: context.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      // السهمُ يقول إنها تُفتح — ولا حالةَ صفقةٍ بجانبه: الصندوقُ مفتوحٌ أبداً،
                      // و«مفتوحة» بجانب اسمه تَعِد بأنه يُغلَق.
                      Icon(
                        AppIcons.forward,
                        size: 18.r,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'اشتراه الصندوق بماله كلِّه',
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 18.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'حصة المستثمرين من الربح',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                '${trimDecimals(funding.investorProfitSharePercent)}%',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line: what was ordered, what has arrived, and what is still owing.
class _LineRow extends StatelessWidget {
  const _LineRow({required this.item, required this.currency});

  final PurchaseOrderItem item;

  /// The order's — every cost on the line is in it.
  final Currency currency;

  String _money(String figure) => withCurrency(figure, currency);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isDone = !item.isOutstanding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // «كيس شحن 25*35» — the shelf's own name, composed by the server. **No
                    // product name here, deliberately**: two products draw on this line's pile,
                    // so naming either of them would be picking one arbitrarily.
                    item.title,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // `S7`, quieter and underneath. It is what a buyer quotes to the supplier, and
                  // what stands where the product's name and photograph used to.
                  if (item.itemCode case final code?) ...[
                    SizedBox(height: 2.h),
                    Text(
                      code,
                      textDirection: TextDirection.ltr,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.isOverReceived)
              Text(
                // More turned up than was ordered — booked in whole, and said in the
                // informational blue rather than the red owed-quantity tone: nothing is wrong
                // with the order, there is simply more of it on the shelf.
                'زائد ${item.overReceivedWithUnit}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.tertiary,
                ),
              )
            else if (isDone)
              Icon(AppIcons.activate, size: 18.sp, color: scheme.primary)
            else
              Text(
                // What is still owed on this line, printed once and computed by the server.
                'متبقٍ ${item.remainingWithUnit}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          // The unit on the *ordered* figure and not repeated on the received one: they are the
          // same unit by construction, and saying it twice in one line is read as two facts.
          'مطلوب ${item.orderedWithUnit} · وصل ${item.receivedLabel}',
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (item.hasReturns) ...[
          SizedBox(height: 2.h),
          Text(
            'أُرجع ${item.returnedWithUnit}',
            style: context.textTheme.bodySmall?.copyWith(color: scheme.warn),
          ),
        ],
        // The money on its own line, and only when there is any. A line raised before cost
        // tracking says nothing rather than «0 د.ل», which would read as a free delivery.
        if (item.hasCost) ...[
          SizedBox(height: 4.h),
          Text(
            // **The landed cost, not the invoiced one.** «١٫٥ د.ل للكجم» is a price a buyer
            // can check against the quote they were given — and once delivery has been spread
            // over the lines, the landed figure is the one a job's margin is worked out against.
            // «للوحدة» named nothing, and named it identically for both units.
            '${_money(item.unitCostLabel)} ${item.perUnitSuffix} · '
            'الإجمالي ${_money(item.totalCostLabel)}',
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          // The split, and only when something was actually spread onto this line. Faint,
          // because it explains the figure above rather than competing with it — and absent on
          // the ordinary order that carried no delivery at all.
          if (item.hasAllocatedCost) ...[
            SizedBox(height: 2.h),
            Text(
              'الأساسي ${_money(item.baseTotalCostLabel)} '
              '+ حصة من التكاليف الإضافية ${_money(item.allocatedCostLabel)}',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.outline,
              ),
            ),
          ],
          // What the stock actually entered at — over what arrived, with the costs paid at the
          // door on top. Only when it differs from the planned price above.
          if (item.landedDiffersFromPlanned) ...[
            SizedBox(height: 2.h),
            Text(
              // The layer's cost, which is dinars always — a dollar order's at its arrival rate.
              'دخل المخزن بـ ${withCurrency(item.landedCostLabel, Currency.lyd)} ${item.perUnitSuffix}'
              '${item.hasArrivalCost ? ' · منها حصة تكاليف الوصول ${_money(item.arrivalCostLabel)}' : ''}',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.outline,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.primary,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
